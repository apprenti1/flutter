# SpotShare API (FastAPI)

Remplace les services Firebase payants (Cloud Functions, Cloud Storage) par une API hébergée sur notre serveur.

| Fichier | Rôle |
|---|---|
| `main.py` | Crée l'application, branche les routes, CORS (dev local) et format des erreurs |
| `config.py` | Lit le fichier `.env` (et détecte le mode émulateur) |
| `firebase.py` | Connexion Firebase Admin (forfait gratuit Spark) ; identifiants anonymes en mode émulateur |
| `auth.py` | Vérifie le jeton JWT Firebase, puis le rôle et le statut lus dans `users/{uid}` (`User`, `Member`, `ActiveUser`, `Moderator`, `Admin`) |
| `errors.py` | Erreurs `{"detail", "code"}` (`suspended`, `forbidden_role`, `not_owner`, `not_participant`) |
| `storage.py` | Stocke les photos et vidéos sur le disque (durée vidéo par ffprobe s'il est installé) |
| `entities/` | Données acceptées et leurs contraintes (Pydantic), une entité par fichier |
| `repositories/` | Lectures/écritures Firestore, un fichier par collection |
| `routes/` | Contrôleurs, un fichier par groupe de routes |
| `scripts/` | `seed.py` et `seed_data.py` : données de démo (copie de `maquettes/assets/data.js`) |
| `tests/` | Tests pytest contre les émulateurs Firebase |

Le contrat complet (routes, corps, réponses, erreurs, documents Firestore) est dans **[API_V2.md](API_V2.md)**.
Documentation interactive de toutes les routes : `https://hainu.fr/spotshare/api/docs`.

## Développer en local, sans toucher la vraie base

Depuis la racine du dépôt :

```bash
tool/dev.sh          # émulateurs Auth + Firestore, données de démo, API sur http://127.0.0.1:8000
tool/dev.sh test     # tests pytest (puis remet les données de démo)
tool/dev.sh stop
```

En mode émulateur (`FIRESTORE_EMULATOR_HOST` et `FIREBASE_AUTH_EMULATOR_HOST` définis), l'API n'utilise **pas**
`service-account.json` : `firebase.py` passe des identifiants anonymes et oublie `GOOGLE_APPLICATION_CREDENTIALS`.
Voir `tool/README.md` pour les comptes de démo et le lancement de l'app web.

Lancer les tests à la main (émulateurs déjà démarrés) :

```bash
cd server
.venv/Scripts/python -m pytest -q        # Linux : .venv/bin/python -m pytest -q
```

## Lancer en local contre la vraie base (déconseillé)

```bash
cd server
python3 -m venv .venv
source .venv/bin/activate        # Windows : .venv\Scripts\activate
pip install -r requirements-dev.txt
cp .env.example .env             # puis remplir les valeurs
uvicorn main:app --reload        # http://localhost:8000/docs
```

Le fichier `service-account.json` se génère dans la console Firebase : Paramètres du projet > Comptes de service > Générer une nouvelle clé privée. Ne jamais le commiter.

## Données de démo

`scripts/seed.py` vide puis remplit les **émulateurs** (il refuse de tourner sans les variables d'émulateur).
`scripts/seed.py --prod` écrit dans la vraie base, après avoir demandé de taper une phrase de confirmation.

- Mêmes identifiants que les maquettes : uids `me, lea, yanis, sarah, tom, nina, spam`, spots `s1`…`s12`, posts `p1`…`p17`, commentaires `c1`…`c18`.
- Les dates sont décalées pour que la plus récente soit « maintenant ».
- `likeCount`, `ratingCount` et `ratingSum` gardent les valeurs de la maquette : seuls les J'aime et notes connus
  (ceux de `me` et des notifications) existent en documents. `ratingHistogram` est une répartition plausible qui
  retombe exactement sur `ratingCount` et `ratingSum`. `commentCount`, `postCount`, la couverture et les compteurs
  des profils sont recalculés à partir des données.
- Écarts d'identifiants avec `data.js` : conversations à deux `dm_<uidMin>_<uidMax>` (m1 → `dm_lea_me`,
  m2 → `dm_me_yanis`, m4 → `dm_me_nina`, le groupe garde `m3`) ; signalements `<type>_<cible>_<signaleur>` ;
  notifications n1 → `like_lea_p6`, n3 → `follow_sarah`, n7 → `like_yanis_p7`.

## Vidéos : ffmpeg (facultatif)

Si `ffprobe` et `ffmpeg` sont installés (`apt install ffmpeg` sur Debian), `POST /media` mesure lui-même la durée
d'une vidéo, renvoie sa taille et génère son image `posterUrl`. Sinon il fait confiance à la durée `durationSec`
envoyée par l'app (toujours bornée à 60 s) et l'app envoie le poster comme une image.
Pour les vidéos, nginx doit accepter des corps de 51 Mo sur `/spotshare/api/media` (MEDIA-13).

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

Les règles v2 sont dans `../firestore.rules` et les index composites dans `../firestore.indexes.json`. Les déployer avec la CLI Firebase (gratuit) : `firebase deploy --only firestore` (règles et index), ou coller les règles dans la console Firebase > Firestore > Règles.
Le rôle est lu par les règles dans `users/{uid}.role` avec `get()` (décision 23).

## Déploiement actuel (hainu.fr)

- Code : `/opt/spotshare-api` (venv `.venv`, propriétaire `www-data`)
- Service : `systemctl status spotshare-api` — logs : `journalctl -u spotshare-api -f`
- Nginx : `/etc/nginx/snippets/spotshare.conf` (copie de `../deploy/nginx-spotshare.conf`), inclus dans `/etc/nginx/sites-available/default` (certificat de hainu.fr)
- Mettre à jour le code depuis un poste de dev :
  ```bash
  cd server && tar --exclude=.venv --exclude=__pycache__ --exclude=uploads -czf - . \
    | ssh root@hainu.fr 'tar -xzf - -C /opt/spotshare-api && chown -R www-data: /opt/spotshare-api && systemctl restart spotshare-api'
  ```
