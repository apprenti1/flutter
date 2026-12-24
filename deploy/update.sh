#!/bin/sh
# Met à jour SpotShare sur hainu.fr à partir du clone Git /opt/spotshare.
# Usage (en root sur le serveur) : sh /opt/spotshare/deploy/update.sh
set -e
REPO=/opt/spotshare
WWW=/var/www/spotshare
API=/opt/spotshare-api

cd "$REPO"
git pull --ff-only

# Pages statiques (accueil, téléchargements). versions.json et la web app sont publiés à part.
rsync -a --exclude app/versions.json --exclude webapp/ site/ "$WWW/"

# Maquettes HTML
mkdir -p "$WWW/maquette"
rsync -a --delete "$REPO/maquettes/index.html" "$REPO/maquettes/mobile.html" \
  "$REPO/maquettes/desktop.html" "$REPO/maquettes/admin.html" "$REPO/maquettes/assets" "$WWW/maquette/"

# API : le code seulement ; .env, service-account.json, .venv et uploads restent en place
rsync -a --exclude .env --exclude service-account.json --exclude .venv \
  --exclude uploads --exclude __pycache__ server/ "$API/"
"$API/.venv/bin/pip" install -q -r "$API/requirements.txt"

chown -R www-data: "$WWW" "$API"
systemctl restart spotshare-api
# L'API met quelques secondes à démarrer (Firebase Admin) : on attend jusqu'à 30 s.
for i in $(seq 30); do
  curl -fsS http://127.0.0.1:8010/health 2>/dev/null && echo " API OK" && exit 0
  sleep 1
done
echo "API injoignable : journalctl -u spotshare-api -n 50" >&2; exit 1
