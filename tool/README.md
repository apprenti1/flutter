# Outils de développement

## `dev.sh` : pile locale sur les émulateurs Firebase

Lance tout ce qu'il faut pour développer l'app sans toucher la vraie base :

1. les émulateurs Firebase Auth (port 9099) et Firestore (port 8080), avec `firestore.rules` ;
2. les données de démo de `server/scripts/seed_data.py` (copie de `maquettes/assets/data.js`) et un compte par utilisateur ;
3. l'API FastAPI sur `http://127.0.0.1:8000`, branchée sur les émulateurs (`/docs` pour la tester).

```bash
tool/dev.sh          # démarre tout en arrière-plan
tool/dev.sh status   # ce qui tourne
tool/dev.sh seed     # remet les données de démo
tool/dev.sh test     # tests pytest de l'API, puis remet les données de démo
tool/dev.sh stop     # arrête tout
```

Prérequis (déjà installés sur le poste de dev) : Java 17 dans `~/dev/jdk-17`, firebase-tools dans `~/dev/firebase-tools`,
Python 3.11 ou plus. Le venv `server/.venv` est créé au premier lancement.

Comptes de test : `me@spotshare.test` (Elias, admin), `lea@` (modératrice), `yanis@`, `sarah@`, `tom@`, `nina@` et `spam@` (suspendu),
tous avec le mot de passe `TEST_PASSWORD` de `server/scripts/seed_data.py`.

Lancer l'app web sur les émulateurs :

```bash
cd flutteria
flutter run -d web-server --web-port 5000 --dart-define=USE_EMULATORS=true --dart-define=API_URL=http://127.0.0.1:8000
```

Les journaux sont dans `tool/.dev/` (`emulators.log`, `api.log`), et les fichiers envoyés en local dans `tool/.dev/uploads/`.
