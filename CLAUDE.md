# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

**SpotShare**: an end-of-module school project (team of up to 3, deadline **2027-01-01**). It is a social Flutter app for sharing points of interest ("spots"). The full brief is in `Consignes détaillées.pdf` (Sujet 1). The defence is a live demo on a **physical device**, and students must explain and **modify code live**. So keep code simple, explicit and easy to explain, and favour few readable files over abstractions.

Repo layout:
- `server/`: Python **FastAPI** API, self-hosted on the user's Debian server behind HTTPS at `https://hainu.fr/spotshare/api/` (path-based reverse proxy, no subdomain)
- `firestore.rules`: Firestore security rules
- `app/`: the Flutter app (blank `flutter create` project, package `spotshare`, org `fr.hainu`), which **the user writes by hand to learn Flutter**. Do not write or generate Flutter code unless explicitly asked, and then one small part at a time, explained so they can redo and defend it. One project for Android, iOS, tablet and desktop, back-office included (role-gated `/admin` routes). Flutter 3.50: Material is imported from `package:material_ui/material_ui.dart`.
- `_archive/app-genere/`: an earlier AI-generated Flutter scaffold, archived on purpose. Not to be reused or restored.
- `maquettes/`: HTML mockups (`mobile.html`, `desktop.html`, `admin.html`, spec in `BRIEF.md`), served with `python -m http.server 8765 --bind 127.0.0.1` from that folder.
- `docs/README.md`: business rules (rule IDs, test vectors, decisions).

Toolchain on this PC: Flutter at `~/dev/flutter`, JDK 17 at `~/dev/jdk-17` and Android SDK at `~/dev/android-sdk`. The PC sits behind the corporate proxy `proxy-web.cnamts.fr:3128`, and Gradle is configured for it in `~/.gradle/gradle.properties`.

Deployed on `hainu.fr` under `/spotshare/` (nginx snippet `deploy/nginx-spotshare.conf` → `/etc/nginx/snippets/spotshare.conf`, included in the `default` site): `/spotshare/api/` (API, code in `/opt/spotshare-api`), `/spotshare/maquette/`, `/spotshare/app/` (downloads), `/spotshare/webapp/` (Flutter web build, `--base-href /spotshare/webapp/`). Static files live in `/var/www/spotshare/` (sources: `site/` and `maquettes/`).
- The repo is cloned on the server in `/opt/spotshare`. After a push, `ssh root@hainu.fr 'sh /opt/spotshare/deploy/update.sh'` pulls and copies `site/`, `maquettes/` and `server/` into place, then restarts the API (it never touches `.env`, `service-account.json`, `.venv`, `uploads/`, `versions.json` or the web app)
- systemd unit `spotshare-api`, uvicorn on `127.0.0.1:8010` (port 8000 is taken by another app)
- uvicorn runs with `--root-path /spotshare/api`; certificate is the main `hainu.fr` one
- SSH: `ssh -i ~/.ssh/spotshare_ed25519 root@hainu.fr`. The server runs fail2ban, so never retry failed logins in a loop.

Firebase project: `spotshare-dc95e` on the Spark plan. Firestore is in europe-west9.

## Backend architecture (free tier only: no credit card)

Firebase is used on the free **Spark** plan only. Paid Firebase services are replaced by the self-hosted API:
- **Firebase Auth**: sign-in in the app. The API verifies the Firebase ID token (`Authorization: Bearer`) in `server/auth.py`.
- **Firestore reads**: done **directly by the app** (realtime + SDK offline cache).
- **Firestore writes** of spots, comments and ratings go **only through the API** (Admin SDK, which bypasses the rules). `firestore.rules` denies client writes to `spots/**`. The client writes only its own `users/{uid}` profile and `users/{uid}/favorites`.
- **Photos** (replaces Cloud Storage): `POST /photos` stores the file on the server and returns a URL under `PUBLIC_URL/uploads/`. `SpotCreate` rejects photo URLs that are not hosted there.
- **Geocoding** (replaces Cloud Functions key hiding): `/geocode/search` and `/geocode/reverse` proxy to Geoapify with a server-side key.
- **Map tiles**: `flutter_map` + OpenStreetMap (no key).
- **Offline creation**: the app generates the spot UUID, so a spot re-sent after reconnection is not duplicated (`POST /spots` returns 200 instead of 201 when it already exists).

Firestore data model:
- `spots/{id}`: title, description, category, address, location{lat,lng}, tags, photoUrls, authorId, authorName, ratingCount, ratingSum, ratingAverage, commentCount, createdAt
- `spots/{id}/comments/{id}` and `spots/{id}/ratings/{uid}`
- `users/{uid}` and `users/{uid}/favorites/{spotId}`

Fields are in camelCase in JSON and Firestore. The Pydantic entities map them to snake_case with `alias_generator=to_camel`.

Server code layout: one file per entity (`entities/`, Pydantic models carrying validation constraints), one per repository (`repositories/`, Firestore access), and one per route group (`routes/`, the controllers). The rating average is recomputed in a Firestore transaction. Comment count changes use a batch.

## Commands

API (from `server/`):
- `python -m venv .venv && .venv/Scripts/activate` (Windows) or `source .venv/bin/activate` (Linux), then `pip install -r requirements.txt`
- `cp .env.example .env` and fill it in (needs a `service-account.json` from the Firebase console)
- `uvicorn main:app --reload`: runs on http://localhost:8000, with interactive docs at `/docs`
- Deployment on Debian (systemd + nginx): see `server/README.md`

Flutter (from `app/`):
- `flutter pub get`, `flutter run`, `flutter analyze`
- `flutter test`, `flutter test test/path/to_test.dart`, or add `--plain-name "name"` to run a single test
- `flutter gen-l10n`; `dart run build_runner build --delete-conflicting-outputs` if codegen is used

## Brief requirements (graded)

- **Git**: Conventional Commits, atomic commits, history balanced across members; feature branches + reviewed PRs recommended.
- **Clean Architecture** in the app: Presentation (widgets, notifiers) / Domain (entities, value objects, use cases) / Data (DTOs, mappers, remote + local data sources), with repositories abstracting the data sources from the domain.
- **Riverpod or BLoC**. Async state is always explicit (`AsyncValue` or sealed classes: Initial/Loading/Data/Error).
- **No global `setState`**, and no full-page rebuild for local changes (e.g. favourite toggle).
- Any `build()` over **80 lines** must be split into separate `StatelessWidget`s. Use `const` everywhere possible.
- Hero transitions list/map → detail, `AnimatedSwitcher`, `CachedNetworkImage`, 60/120 fps with no jank.
- Responsive phone/tablet, Material 3, light + dark themes, `SafeArea`. FR + EN with the chosen language persisted. Must run on Android **and** iOS.
- Features:
  - immersive vertical feed (photos/videos) with inline rating, comments and favourites
  - secondary map view with proximity filter and **clustering**
  - spot detail with gallery and fullscreen zoom
  - creation form with real-time validation, camera/gallery photo with **drawing annotation**, GPS or address search
  - likes, comments, deep links / native share sheet
  - offline mode: local DB cache, offline photo capture with automatic sync on reconnect
  - profile and dashboard (own spots, favourites)
- Tests: unit tests on repositories, use cases and providers/blocs; widget tests on the map, spot detail and forms.
- README.md must include:
  - screenshots in light and dark mode
  - architecture diagram and data model
  - per-member task table
  - install/build steps
  - environment variable handling
  - justification of technical choices and packages
