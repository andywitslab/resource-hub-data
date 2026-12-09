#!/bin/bash
# One-time setup on the Resource Hub server (run as root):
#   curl -fsSL https://raw.githubusercontent.com/andywitslab/resource-hub-data/main/fast-refresh.sh | sudo bash
# After this the server checks GitHub every minute and shows a new tested version within about a minute.
# Pages-only changes go live with no restart; the database reloads only when the data itself changed.
set -euo pipefail
cat > /usr/local/bin/rh-refresh <<'RF'
#!/bin/bash
set -euo pipefail
exec 9>/var/lock/rh-refresh.lock; flock -n 9 || exit 0
cd /opt/resource-hub
V="https://raw.githubusercontent.com/andywitslab/resource-hub-data/main/version.json"
curl -fsSL -H 'Cache-Control: no-cache' "$V?t=$(date +%s)" -o version.new || exit 0
if [ -f version.json ] && cmp -s version.new version.json; then rm -f version.new; exit 0; fi
curl -fsSL "$(cat SOURCE)?t=$(date +%s)" -o new.zip
if [ -f pkg.zip ] && cmp -s new.zip pkg.zip; then mv version.new version.json; rm -f new.zip; exit 0; fi
rm -rf staging && mkdir staging && unzip -q new.zip -d staging
N=staging/cancer-resource-db; C=cancer-resource-db
dbsum(){ (cd "$1" && find db -type f -print0 | sort -z | xargs -0 sha256sum | sha256sum | cut -c1-16); }
OLD=$(dbsum $C 2>/dev/null || echo none); NEW=$(dbsum $N)
rm -rf $C/finder.new && cp -r $N/finder $C/finder.new && rm -rf $C/finder.old && mv $C/finder $C/finder.old && mv $C/finder.new $C/finder && rm -rf $C/finder.old
CADDY_CHANGED=0; if ! cmp -s $N/Caddyfile $C/Caddyfile; then cp $C/Caddyfile $C/Caddyfile.bak; cp $N/Caddyfile $C/Caddyfile; CADDY_CHANGED=1; fi
cd $C
docker compose restart web >/dev/null
if [ $CADDY_CHANGED = 1 ]; then
  if docker compose exec -T caddy caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile >/dev/null 2>&1; then docker compose exec -T caddy caddy reload --config /etc/caddy/Caddyfile --adapter caddyfile >/dev/null 2>&1 || true; echo "$(date -u) web settings updated"
  else cp Caddyfile.bak Caddyfile; echo "$(date -u) new web settings failed the check; kept the old ones"; fi
fi
if [ "$OLD" != "$NEW" ]; then rm -rf db && cp -r ../$N/db db && docker compose down && docker volume rm -f cancer-resource-db_pgdata && docker compose up -d; echo "$(date -u) refreshed pages + database"
else echo "$(date -u) refreshed pages"; fi
cd .. && mv new.zip pkg.zip && mv version.new version.json && rm -rf staging
RF
chmod +x /usr/local/bin/rh-refresh
echo '* * * * * root /usr/local/bin/rh-refresh >> /var/log/rh-refresh.log 2>&1' > /etc/cron.d/rh-refresh
/usr/local/bin/rh-refresh || true
echo "Fast refresh is on. Check https://$(grep ^DOMAIN= /opt/resource-hub/cancer-resource-db/.env | cut -d= -f2)/status.html"
