# Déploiement sur hainu.fr

Tout est servi par le nginx du site principal `hainu.fr`, sous `/spotshare/`, sans sous-domaine :

| URL | Contenu | Sur le serveur |
|---|---|---|
| https://hainu.fr/spotshare/ | page d'accueil du projet | `/var/www/spotshare/index.html` (source : `site/`) |
| https://hainu.fr/spotshare/api/ | API FastAPI (reverse proxy vers `127.0.0.1:8010`) | `/opt/spotshare-api` (source : `server/`) |
| https://hainu.fr/spotshare/maquette/ | maquettes HTML | `/var/www/spotshare/maquette/` (source : `maquettes/`) |
| https://hainu.fr/spotshare/app/ | téléchargements Android et Windows | `/var/www/spotshare/app/` (source : `site/app/`) |
| https://hainu.fr/spotshare/webapp/ | version web Flutter | `/var/www/spotshare/webapp/` |

## Configuration nginx

`nginx-spotshare.conf` est copié dans `/etc/nginx/snippets/spotshare.conf`, puis inclus dans le bloc `server` de `/etc/nginx/sites-available/default` avec `include snippets/spotshare.conf;`.

Un nom de domaine n'a pas besoin d'un port à lui. nginx écoute une seule fois les ports 80 et 443, puis choisit le bloc `server` selon le nom demandé par le navigateur (en-tête `Host`, et SNI en HTTPS). Ici, on reste dans le bloc de `hainu.fr` et on aiguille selon le chemin (`location`).

## Mettre à jour

Le dépôt GitHub est cloné sur le serveur dans `/opt/spotshare`. Après un `git push`, une seule commande sur le serveur met tout à jour : elle fait `git pull`, puis copie les pages statiques, les maquettes et le code de l'API, et redémarre l'API.

```bash
ssh root@hainu.fr 'sh /opt/spotshare/deploy/update.sh'
```

Le script ne touche pas à `.env`, `service-account.json`, `.venv`, aux photos envoyées (`uploads/`), à `versions.json` ni à la web app.

Publier une version de l'app :

1. Copier le fichier dans `/var/www/spotshare/app/` (par exemple `spotshare-1.0.0.apk`).
2. Remplir `versions.json` dans le même dossier : `{ "version": "1.0.0", "date": "2026-12-20", "files": { "android": "spotshare-1.0.0.apk", "windows": "spotshare-1.0.0-windows.zip" } }`.

La web app Flutter :

```bash
flutter build web --base-href /spotshare/webapp/
tar -czf - -C build/web . | ssh root@hainu.fr 'rm -rf /var/www/spotshare/webapp/* && tar -xzf - -C /var/www/spotshare/webapp && chown -R www-data: /var/www/spotshare'
```
