# Consignes communes aux agents de zone (phase 2)

Tu es un agent de zone de l'app « flutteria » (SpotShare complète, générée en autonomie à la demande de l'utilisateur).
Tu travailles dans TON worktree git (copie isolée du dépôt) : tous les chemins ci-dessous sont relatifs à la racine de ce worktree.
Flutter : `~/dev/flutter/bin/flutter` (3.50.2). Material : `import 'package:material_ui/material_ui.dart';`.

## À lire d'abord, en entier
1. `flutteria/PLAN.md` (surtout §1, §3 ta ligne, §3 bis barème, §4 définition de terminé).
2. `flutteria/docs/CONTRACTS.md` (contrat de la fondation : routes, providers, widgets partagés, l10n, hors ligne). Respecte-le.
3. `server/API_V2.md` (contrat de l'API : corps, réponses, erreurs, forme des documents Firestore).
4. `maquettes/BRIEF.md`, puis les fonctions de maquette citées pour ta zone dans `maquettes/mobile.html`, `desktop.html`, `admin.html` (lis le JS de rendu : c'est la spécification visuelle et comportementale exacte, textes FR/EN compris via `t('...')` et `SpotShare.i18n.extend`).
5. Les captures de référence de ta zone : `maquettes/captures/{mobile,desktop,admin}/*.png` (ouvre-les avec Read). Reproduis le rendu au plus près (mise en page, espacements, icônes, couleurs via `context.colors`, typographie).
6. Les règles métier de `docs/README.md` qui concernent ta zone (identifiants cités).

## Démarrage dans ton worktree
```bash
cd flutteria && ~/dev/flutter/bin/flutter pub get && python tool/l10n.py
```

## Pile locale DÉJÀ lancée (partagée, ne l'arrête pas, ne la relance pas, ne relance pas le seed)
- Émulateurs Firebase : Auth 127.0.0.1:9099, Firestore 127.0.0.1:8080, avec les données de démo de la maquette.
- API : http://127.0.0.1:8000 (docs : /docs).
- Comptes de test : `me@spotshare.test` (Elias, admin), `lea@` (modératrice), `yanis@`, `sarah@`, `tom@`, `nina@`, `spam@` (suspendu) ; mot de passe = constante `TEST_PASSWORD` de `server/scripts/seed_data.py`. Ne recopie pas ce mot de passe dans tes réponses.
- Ces valeurs de test ne servent que sur ces émulateurs locaux. Ne touche jamais la production (hainu.fr, vrai Firebase).

## Vérification visuelle (obligatoire)
- Construis et sers l'app web sur TON port (voir ta zone) :
  `flutter build web --dart-define=USE_EMULATORS=true --dart-define=API_URL=http://127.0.0.1:8000` puis servir `build/web` avec `python -m http.server <port> --bind 127.0.0.1` lancé via PowerShell `Start-Process` (fenêtre cachée) ; arrête-le (par PID) à la fin et avant chaque rebuild.
- Captures avec Playwright (Python déjà installé) : `C:/Users/AITBOU~1/AppData/Local/Temp/claude/s/622510504616/scratchpad/rec/Scripts/python` (playwright + Chrome système : `p.chromium.launch(channel='chrome')`). Viewport mobile 390×844 (device_scale_factor 2), desktop 1440×900. Flutter web dessine dans un canvas : clique par coordonnées, ou active la sémantique (`flt-semantics-placeholder`) pour cibler les libellés. Connecte-toi via l'écran de login de l'app avec un compte de test.
- Range tes captures dans `flutteria/docs/qa/<zone>/` (PNG, noms explicites) et compare-les aux captures de la maquette ; corrige les écarts.

## Règles de code (barème)
- Riverpod 3 sans codegen ; tout l'asynchrone via `AsyncValue` (loading/data/error) ; aucun `setState` global (un `setState` local dans un petit StatefulWidget d'animation est acceptable) ; rebuild chirurgical (`.family`, `select`).
- Aucun `build()` > 80 lignes ; `const` partout ; StatelessWidget de préférence ; commentaires en français sur le non-évident ; code simple qu'un étudiant explique en soutenance.
- Animations : **Hero** entre vignette/liste/carte et la fiche ou le détail ; **AnimatedSwitcher** pour les changements d'état (J'aime, signet, étapes, chargement → données) ; micro-interactions (cœur du double-tap, etc.). SafeArea. Responsive mobile/tablette/desktop (`LayoutBuilder`/`MediaQuery`, seuil 900 px).
- Textes uniquement via `context.l10n`, clés préfixées par ta zone dans TES fragments `flutteria/lib/l10n/src/<zone>_fr.arb` et `_en.arb`, puis `python tool/l10n.py`.
- Écritures via l'API (repositories), lectures Firestore (posts : toujours `hidden == false` sauf auteur/mod). Erreurs affichées traduites (`failureMessage`). États vides et hors ligne gérés.
- Chaque bouton fait quelque chose de visible. Pas de « bientôt disponible ».

## Périmètre
- Ne modifie QUE les chemins de ta zone (listés dans ta mission). Interdit : `pubspec.yaml`, `lib/core/**`, `lib/domain/**`, sauf les fichiers stubs de repositories/datasources explicitement attribués à ta zone dans CONTRACTS.md. Si tu as besoin d'un changement ailleurs (nouveau champ d'entité, widget partagé, paquet), contourne localement si c'est raisonnable et écris la demande dans `flutteria/docs/requests/<zone>.md`.
- `flutter analyze` → 0 problème sur tout le projet ; `flutter test` → vert. Tests exigés : unitaires (tes repositories avec `fake_cloud_firestore`/mocktail, tes providers/notifiers) + widgets de tes écrans critiques.
- Commits atomiques dans ton worktree, une ligne, en français, gitmoji + Conventional Commits, ex. `✨ feat(feed): ajouter la carte de post avec carrousel et double-tap`. AUCUNE ligne de trailer (pas de Co-Authored-By). Ne pousse pas. Ne commite pas les fichiers générés de l10n partagés s'ils sont ignorés ; si `lib/l10n/app_*.arb` ou le code généré sont versionnés, commite-les quand même (l'orchestrateur régénère à la fusion).
- Les commandes Bash en arrière-plan sont tuées après ~10 min : garde les commandes au premier plan courtes, lance les serveurs avec `Start-Process`.

## Compte rendu final (dernier message, concis)
Écrans et fonctions faits, écarts avec la maquette restants, demandes à l'orchestrateur, résultats analyze/test, liste des commits.
