#!/bin/bash
# Resource Hub server: installs Docker, downloads the package, makes random passwords on the server, starts everything.
set -euxo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y docker.io docker-compose-v2 unzip curl openssl ufw
systemctl enable --now docker
SRC="${SRC:-https://resource-hub.pages.dev}"
mkdir -p /opt/resource-hub && cd /opt/resource-hub
curl -fsSL "${PKG_URL:-https://raw.githubusercontent.com/andywitslab/resource-hub-data/main/server-package.zip}" -o pkg.zip
unzip -o -q pkg.zip
cd cancer-resource-db
IP=$(curl -s http://169.254.169.254/metadata/v1/interfaces/public/0/ipv4/address)
if [ ! -f .env ]; then
  umask 077
  cat > .env <<ENV
POSTGRES_PASSWORD=$(openssl rand -hex 24)
AUTHENTICATOR_PASSWORD=$(openssl rand -hex 24)
DOMAIN=${DOMAIN:-${IP//./-}.sslip.io}
ENV
fi
ufw allow OpenSSH && ufw allow 80/tcp && ufw allow 443/tcp && ufw --force enable
docker compose up -d
# Hourly refresh: pulls the latest tested package and reloads the database only if it changed.
echo "${PKG_URL:-https://raw.githubusercontent.com/andywitslab/resource-hub-data/main/server-package.zip}" > /opt/resource-hub/SOURCE
cat > /usr/local/bin/rh-refresh <<'RF'
#!/bin/bash
set -euo pipefail
cd /opt/resource-hub
curl -fsSL "$(cat SOURCE)" -o new.zip
if cmp -s new.zip pkg.zip; then echo "$(date -u) no change"; rm -f new.zip; exit 0; fi
rm -rf staging && mkdir staging && unzip -q new.zip -d staging
cp -r staging/cancer-resource-db/db staging/cancer-resource-db/finder cancer-resource-db/
cd cancer-resource-db && docker compose down && docker volume rm -f cancer-resource-db_pgdata && docker compose up -d
cd .. && mv new.zip pkg.zip && rm -rf staging && echo "$(date -u) refreshed"
RF
chmod +x /usr/local/bin/rh-refresh
echo '23 * * * * root /usr/local/bin/rh-refresh >> /var/log/rh-refresh.log 2>&1' > /etc/cron.d/rh-refresh
curl -fsSL https://raw.githubusercontent.com/andywitslab/resource-hub-data/main/fast-refresh.sh | bash || true
echo "Resource Hub is starting at https://$(grep ^DOMAIN= .env | cut -d= -f2)" > /opt/resource-hub/READY.txt
