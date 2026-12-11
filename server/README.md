# SpotShare API (FastAPI)

Remplace les services Firebase payants (Cloud Functions, Cloud Storage) par une API hébergée sur notre serveur.

| Fichier | Rôle |
|---|---|
| `main.py` | Crée l'application et branche les routes |
| `config.py` | Lit le fichier `.env` |
| `firebase.py` | Connexion Firebase Admin (forfait gratuit Spark) |
| `auth.py` | Vérifie le jeton JWT Firebase envoyé par l'app |
| `storage.py` | Stocke les photos sur le disque |
| `entities/` | Données acceptées et leurs contraintes (Pydantic) |
| `repositories/` | Lectures/écritures Firestore |
| `routes/` | Une route = un fichier (contrôleurs) |

Documentation interactive de toutes les routes : `https://hainu.fr/spotshare/api/docs`.

## Lancer en local

```bash
cd server
python3 -m venv .venv
source .venv/bin/activate        # Windows : .venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env             # puis remplir les valeurs
uvicorn main:app --reload        # http://localhost:8000/docs
```

Le fichier `service-account.json` se génère dans la console Firebase : Paramètres du projet > Comptes de service > Générer une nouvelle clé privée. Ne jamais le commiter.

## Déployer sur le serveur Debian

1. Copier le dossier `server/` dans `/opt/spotshare-api`, puis créer le venv, installer les dépendances et remplir `.env` comme ci-dessus.
2. Service systemd `/etc/systemd/system/spotshare-api.service` :

   ```ini
   [Unit]
   Description=SpotShare API
   After=network.target

   [Service]
   User=www-data
   WorkingDirectory=/opt/spotshare-api
   ExecStart=/opt/spotshare-api/.venv/bin/uvicorn main:app --host 127.0.0.1 --port 8010 --proxy-headers --root-path /spotshare/api
   Restart=always

   [Install]
   WantedBy=multi-user.target
   ```

   ```bash
   sudo chown -R www-data: /opt/spotshare-api
   sudo systemctl enable --now spotshare-api
   ```

3. Reverse proxy HTTPS vers `127.0.0.1:8010` (le port 8000 est déjà pris sur hainu.fr), sans sous-domaine : l'API est servie sous `https://hainu.fr/spotshare/api/`.
   La configuration nginx est dans `../deploy/nginx-spotshare.conf`. Elle se copie dans `/etc/nginx/snippets/spotshare.conf` et s'inclut dans le bloc `server` du site `hainu.fr` avec `include snippets/spotshare.conf;`, puis `nginx -t && systemctl reload nginx`.
   Le préfixe `/spotshare/api` est retiré par nginx ; `--root-path /spotshare/api` le redonne à FastAPI pour que `/docs` fonctionne.

## Règles Firestore

Les règles sont dans `../firestore.rules`. Les déployer avec la CLI Firebase (gratuit) : `firebase deploy --only firestore:rules`, ou les coller dans la console Firebase > Firestore > Règles.

## Déploiement actuel (hainu.fr)

- Code : `/opt/spotshare-api` (venv `.venv`, propriétaire `www-data`)
- Service : `systemctl status spotshare-api` — logs : `journalctl -u spotshare-api -f`
- Nginx : `/etc/nginx/snippets/spotshare.conf` (copie de `../deploy/nginx-spotshare.conf`), inclus dans `/etc/nginx/sites-available/default` (certificat de hainu.fr)
- Mettre à jour le code depuis un poste de dev :
  ```bash
  cd server && tar --exclude=.venv --exclude=__pycache__ --exclude=uploads -czf - . \
    | ssh root@hainu.fr 'tar -xzf - -C /opt/spotshare-api && chown -R www-data: /opt/spotshare-api && systemctl restart spotshare-api'
  ```
