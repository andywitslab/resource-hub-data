# Resource Hub data

Public, checked resource listings for the Cancer Resource Finder, packaged for the Resource Hub server.

- `server-package.zip`: database schema, seed data, read-only API and finder page. Updated automatically after each fully tested build.
- `install.sh`: sets up a fresh Ubuntu server (Docker, random passwords made on the server, HTTPS, nightly refresh from this repository).

The server pulls `server-package.zip` nightly and reloads its database only when the file changed. No passwords or keys are stored here.

- `fast-refresh.sh`: one-time server setup so the server checks this repo every minute (`curl -fsSL https://raw.githubusercontent.com/andywitslab/resource-hub-data/main/fast-refresh.sh | sudo bash`).
- `version.json`: the latest tested version; the server's `/status.html` compares itself to it.

## Usage tracking and dashboard

The finder counts usage anonymously (pages opened, searches with phone numbers/emails/dates/amounts/names removed, ZIP and answers, results, taps on listings). The server keeps raw IP addresses 7 days at most and stores only scrambled codes. Dashboard with filters: `https://<your domain>/usage/` (password protected).

Turn it on once, as root in the server console:

    curl -fsSL https://raw.githubusercontent.com/andywitslab/resource-hub-data/main/usage-setup.sh -o /tmp/usage-setup.sh && sudo bash /tmp/usage-setup.sh

Public, totals-only impact page for each county or partner: `https://<your domain>/impact/` (e.g. `?county=WI:La%20Crosse`, `?partner=gundersen`). Search demand for the agents (county + need pairs with no or few matches): `/impact/demand.json`.

Details: `cancer-resource-db/docs/USAGE.md` in the package. Change the password: `sudo rh-usage-password`.

## Health-system links

`https://<your domain>/gundersen` opens the finder on La Crosse with Emplify Health by Gundersen's own programs first (`/?home=gundersen`). `/emplify` does the same for all of Emplify Health. Short links work after usage-setup.sh has installed the current web settings.

## For programs and health systems

`https://<your domain>/partner.html`: a program finds its listings and sends an update with a link to its own official page (opens their email; nothing stored). `?org=gundersen` pre-selects a health system.
