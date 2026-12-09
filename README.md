# Resource Hub data

Public, checked resource listings for the Cancer Resource Finder, packaged for the Resource Hub server.

- `server-package.zip`: database schema, seed data, read-only API and finder page. Updated automatically after each fully tested build.
- `install.sh`: sets up a fresh Ubuntu server (Docker, random passwords made on the server, HTTPS, nightly refresh from this repository).

The server pulls `server-package.zip` nightly and reloads its database only when the file changed. No passwords or keys are stored here.

- `fast-refresh.sh`: one-time server setup so the server checks this repo every minute (`curl -fsSL https://raw.githubusercontent.com/andywitslab/resource-hub-data/main/fast-refresh.sh | sudo bash`).
- `version.json`: the latest tested version; the server's `/status.html` compares itself to it.
