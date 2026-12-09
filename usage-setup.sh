#!/bin/bash
# Resource Hub: turn on usage tracking and the password-protected usage dashboard. Run once, as root, in the
# server's console (DigitalOcean > Droplet > Access > Launch Droplet Console):
#   curl -fsSL https://raw.githubusercontent.com/andywitslab/resource-hub-data/main/usage-setup.sh -o /tmp/usage-setup.sh && sudo bash /tmp/usage-setup.sh
# It asks you to choose the dashboard password (typed only into your server; it is never stored in GitHub).
# Safe to run again. Change the password later with: sudo rh-usage-password
set -euo pipefail
cd /opt/resource-hub/cancer-resource-db
echo "== 1/6 Tools"
command -v python3 >/dev/null || { apt-get update -y && apt-get install -y python3; }
command -v unzip >/dev/null || apt-get install -y unzip

echo "== 2/6 Every-minute refresh from GitHub"
curl -fsSL https://raw.githubusercontent.com/andywitslab/resource-hub-data/main/fast-refresh.sh | bash || true
cd /opt/resource-hub/cancer-resource-db
# make sure this server has the newest package files (finder, usage tools, web settings)
rm -rf /tmp/rh-pkg && mkdir /tmp/rh-pkg
curl -fsSL "https://raw.githubusercontent.com/andywitslab/resource-hub-data/main/server-package.zip?t=$(date +%s)" -o /tmp/rh-pkg/p.zip
unzip -q /tmp/rh-pkg/p.zip -d /tmp/rh-pkg
mkdir -p finder/usage && cp /tmp/rh-pkg/cancer-resource-db/finder/usage/* finder/usage/

VOL=$(docker volume inspect cancer-resource-db_caddy_data -f '{{.Mountpoint}}')
mkdir -p "$VOL/usage" "$VOL/usage-site"

echo "== 3/6 Dashboard password"
cat > /usr/local/bin/rh-usage-password <<'PW'
#!/bin/bash
# Sets the usage dashboard password (user name: andy). Usage: sudo rh-usage-password
set -euo pipefail
cd /opt/resource-hub/cancer-resource-db
VOL=$(docker volume inspect cancer-resource-db_caddy_data -f '{{.Mountpoint}}')
if ( exec </dev/tty ) 2>/dev/null; then
  exec 3</dev/tty
  while true; do
    read -r -s -p "Choose a password for the usage dashboard (at least 10 characters): " P1 <&3; echo
    read -r -s -p "Type it again: " P2 <&3; echo
    if [ "$P1" != "$P2" ]; then echo "They don't match. Try again."; continue; fi
    if [ ${#P1} -lt 10 ]; then echo "Please use at least 10 characters."; continue; fi
    break
  done
else
  P1=$(openssl rand -base64 18 | tr -d '/+=' | cut -c1-16)
  umask 077; echo "$P1" > /root/resource-hub-usage-password.txt
  echo "No keyboard here, so a random password was made and saved (root only) in /root/resource-hub-usage-password.txt"
fi
HASH=$(printf '%s\n' "$P1" | docker compose exec -T caddy caddy hash-password 2>/dev/null | tail -1 || true)
case "$HASH" in \$2*) ;; *) HASH=$(docker compose exec -T caddy caddy hash-password --plaintext "$P1" 2>/dev/null | tail -1 || true);; esac
case "$HASH" in \$2*) ;; *) echo "Could not make the password hash; is the web server running?"; exit 1;; esac
printf 'basic_auth {\n\tandy %s\n}\n' "$HASH" > "$VOL/usage-auth.caddy"; chmod 600 "$VOL/usage-auth.caddy"
docker compose exec -T caddy caddy reload --config /etc/caddy/Caddyfile --adapter caddyfile >/dev/null 2>&1 || true
echo "Dashboard password set. User name: andy"
PW
chmod +x /usr/local/bin/rh-usage-password
if [ ! -s "$VOL/usage-auth.caddy" ] || [ "${RESET:-}" = 1 ]; then /usr/local/bin/rh-usage-password; else echo "Password already set (change it with: sudo rh-usage-password)"; fi

echo "== 4/6 Web settings (usage log + /usage/ dashboard)"
if ! cmp -s /tmp/rh-pkg/cancer-resource-db/Caddyfile Caddyfile; then
  cp Caddyfile Caddyfile.bak; cp /tmp/rh-pkg/cancer-resource-db/Caddyfile Caddyfile
fi
if docker compose exec -T caddy caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile >/tmp/rh-validate.txt 2>&1; then
  docker compose exec -T caddy caddy reload --config /etc/caddy/Caddyfile --adapter caddyfile
  echo "Web settings are live."
else
  echo "The new web settings failed the check; the old ones are kept. Details:"; tail -5 /tmp/rh-validate.txt
  [ -f Caddyfile.bak ] && cp Caddyfile.bak Caddyfile; exit 1
fi

echo "== 5/6 Usage processor (every 2 minutes)"
cat > /usr/local/bin/rh-usage <<RU
#!/bin/bash
exec 9>/var/lock/rh-usage.lock; flock -n 9 || exit 0
L=/var/log/rh-usage.log; [ -f \$L ] && [ \$(stat -c%s \$L) -gt 5000000 ] && tail -2000 \$L > \$L.tmp && mv \$L.tmp \$L
RH_CADDY_DATA="$VOL" python3 /opt/resource-hub/cancer-resource-db/finder/usage/rh_usage.py
RU
chmod +x /usr/local/bin/rh-usage
echo '*/2 * * * * root /usr/local/bin/rh-usage >> /var/log/rh-usage.log 2>&1' > /etc/cron.d/rh-usage
/usr/local/bin/rh-usage

echo "== 6/6 Done"
D=$(grep ^DOMAIN= .env | cut -d= -f2)
echo "Usage dashboard: https://$D/usage/  (user name: andy, the password you chose)"
echo "Tip: open https://$D/?me=1 once on each of your own phones and computers so your own testing is left out of the numbers."
