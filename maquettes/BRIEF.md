# Brief produit SpotShare v2 (référence commune des maquettes)

> Les maquettes doivent être **complètes** : aucun écran « bientôt disponible », aucun bouton mort.
> Chaque bouton fait quelque chose de visible (navigation, état, toast explicite, feuille, modale).

## Modèle (voir `assets/data.js`)

- **Spot** : un lieu (nom, catégorie, adresse, position, tags, description, note moyenne = ratingSum / ratingCount).
- **Post** : une publication (1 à 10 médias : photos **et/ou vidéos courtes ≤ 60 s**, plus une légende) **rattachée à un spot**.
  Un spot regroupe tous les posts publiés à cet endroit, et sa couverture est le média du post le plus aimé.
- **J'aime** sur un post. **Favori** (signet) sur un spot. **Note 1–5** sur un spot, une par utilisateur, modifiable.
  **Commentaires** sur un post.
- **Messagerie** : conversations à 2 ou en groupe. Un message contient du texte, un spot partagé ou un post partagé.
- **Notifications** : like, commentaire, abonnement, note, mention, proposition de modification acceptée ou refusée, signalement traité.
- **Rôles** : `user`, `moderator`, `admin`.
  - L'auteur d'un spot ou un modérateur **modifie** le spot directement.
  - Les autres **proposent une modification** (diff champ par champ + raison), validée ou refusée dans le back-office.
  - Tout le monde peut **signaler** un post, un commentaire, un spot ou un utilisateur.

## Navigation (mobile)

- **Barre du haut** : logo « SpotShare » à gauche ; à droite **+ (créer un post)**, ♥ notifications (pastille du nombre non lu)
  et **avatar → profil**.
- **Barre du bas** (5 onglets) : Accueil · Rechercher · **Immersif** (au centre, icône dans le même style que les autres onglets) · Carte · **Messages**
  (pastille du nombre non lu).
- Les Paramètres s'ouvrent depuis le profil (roue dentée) ; le back-office depuis les paramètres, visible seulement pour un modérateur ou un admin.

### Règles de navigation (mobile et desktop)

- La barre de navigation (onglets en bas sur mobile, barre latérale sur desktop) est **visible sur tous les écrans, y compris en mode Immersif** (elle passe en sombre sur mobile).
- Changer d'onglet **remet l'écran quitté à son état de base** :
  - toutes ses modales, feuilles et sous-pages se ferment ;
  - ses vidéos se mettent en pause ;
  - sa navigation interne revient à la racine (par exemple, Messages rouvre sur la liste des conversations).
- Toucher l'onglet déjà actif le ramène aussi à sa racine et remonte en haut de la page.

## Navigation (desktop)

Barre latérale : Accueil · Rechercher · Immersif · Carte · Messages · Notifications · Créer · Profil.
En bas : Paramètres et, pour un modérateur ou un admin, un lien Back-office (`admin.html`).

## Parcours clés

1. **Feed** : posts des spots (header = auteur + **nom du spot cliquable** + distance).
   - Carrousel de photos et vidéos : la vidéo se lance seule quand elle est visible, sans le son, avec un bouton son, une barre de progression et une durée.
   - Actions : J'aime (double-tap), commenter, partager (vers une conversation ou en externe), **signet du spot**.
   - **Note rapide** : 5 étoiles sous chaque post, qui notent le spot du post (exigence du sujet).
2. **Immersif** : plein écran vertical, un post par écran, vidéos en lecture automatique.
   - Actions à droite : J'aime, commentaires, partage, signet du spot, avatar de l'auteur.
   - En bas : le nom du spot, cliquable, et la légende.
3. **Page Spot** :
   - En-tête : couverture, nom, catégorie, adresse, distance, note moyenne et répartition, votre note, signet, partager, itinéraire, mini-carte.
   - Bouton **« Modifier »** si l'utilisateur a le droit, sinon **« Proposer une modification »** ; plus « Signaler ».
   - Puis la **grille de tous les posts du spot**, avec un badge ▶ sur les vidéos, et un bouton « Publier ici ».
4. **Créer un post** :
   1. Choisir les médias : photo, vidéo ou galerie ; aperçu, ordre réglable ; vidéo ≤ 60 s, sinon erreur.
   2. Annoter : dessiner sur les photos ; les vidéos ne s'annotent pas, elles affichent seulement un aperçu.
   3. **Choisir le spot** :
      - suggestions des spots proches de la position GPS, triés par distance, plus une recherche par nom ;
      - ou **« Créer un nouveau spot »** : nom (3–80), catégorie, position (GPS ou adresse), tags, description.
      - **Anti-doublon** : si un spot existe à moins de 50 m, afficher « Ce spot existe peut-être déjà » avec le bouton « Utiliser ce spot ».
   4. Légende (≤ 2200), puis Publier, avec validation en temps réel.
   - Hors ligne : le post est mis en file d'attente avec un badge « En attente de synchro » et se synchronise au retour du réseau.
5. **Carte** :
   - Marqueurs regroupés en bulles (vignette = couverture du spot) ; un clic ouvre l'aperçu, puis la page Spot.
   - **Signet** : un appui long sur mobile (ou clic droit, ou un bouton « Poser un signet ») pose un repère.
   - Un curseur de rayon (100 m → 10 km) affiche le cercle, puis la liste des **spots et posts dans le rayon autour du signet**, triés par distance.
   - Filtres par catégorie ; bouton « Autour de moi » qui ramène le signet sur la position de l'utilisateur.
6. **Recherche** :
   - Onglets Spots / Posts / Utilisateurs / Tags.
   - Les résultats de spots montrent **les photos de leurs posts** (bandeau de 3 vignettes).
   - Grille « Explorer » quand le champ est vide ; historique des recherches récentes.
7. **Messages** :
   - Liste des conversations : avatar, dernier message, heure, non lu en gras, recherche.
   - Conversation : bulles, heure, « Vu », indicateur « en train d'écrire… » simulé, puis une réponse automatique 2 s plus tard.
   - Partage d'un spot ou d'un post sous forme de carte cliquable ; emoji rapides ; nouvelle conversation (choix d'utilisateurs) ; groupe nommé.
8. **Notifications** : groupées par « Aujourd'hui / Cette semaine / Plus tôt » ; un clic ouvre la cible ; « Tout marquer comme lu ».
9. **Profil** (ouvert depuis l'avatar en haut) :
   - Avatar, stats (posts / spots créés / abonnés / abonnements), bio, « Modifier le profil », Paramètres.
   - Onglets **Posts** (grille), **Spots créés**, **Signets** (spots enregistrés).
   - Profil d'un autre utilisateur : bouton S'abonner / Message.
10. **Paramètres** :
    - Mode Système / Clair / Sombre et **5 palettes** avec aperçu en direct (voir `assets/core.js` : `SpotShare.THEMES`).
    - Langue FR / EN.
    - Compte : modifier le profil et se déconnecter (avec confirmation).
    - Simulation hors ligne.
    - Lien Back-office pour les modérateurs et admins.

## Back-office (`admin.html`, desktop, modérateurs et admins)

- **Tableau de bord** : indicateurs (utilisateurs, spots, posts, posts vidéo, signalements ouverts, propositions en attente), graphique d'activité des 14 derniers jours (SVG ou canvas, sans librairie lourde) et top des spots.
- **Propositions de modification** : liste filtrable par statut ; diff champ par champ (avant → après, carte pour la position) ; Approuver ou Refuser (avec motif) ; une notification simulée est envoyée à l'auteur.
- **Signalements** : regroupés par cible avec le nombre de signalements ; aperçu de la cible ; actions Masquer le post, Supprimer le commentaire, Suspendre l'utilisateur, Classer sans suite, **Fusionner les doublons** (pour un spot).
- **Spots** : table triable et recherchable, édition directe (formulaire et carte pour déplacer le pin), fusion de deux spots (les posts sont déplacés vers le spot conservé).
- **Posts** : table avec vignette ; masquer ou afficher ; voir le spot.
- **Utilisateurs** : table avec rôle et statut ; changer le rôle (admin seulement) ; suspendre ou réactiver.
- **Journal d'audit** : qui a fait quoi et quand (`AUDIT_LOG`), avec une nouvelle ligne à chaque action faite dans la maquette.
- Mêmes thèmes, mode clair/sombre et langue que l'app (préférences partagées via `localStorage`).
