// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get coreAppName => 'SpotShare';

  @override
  String coreDistanceKm(String distance) {
    return 'à $distance km';
  }

  @override
  String coreDistanceM(int distance) {
    return 'à $distance m';
  }

  @override
  String coreLikeCount(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted J\'aime',
      zero: '0 J\'aime',
    );
    return '$_temp0';
  }

  @override
  String coreRatingCount(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted avis',
      one: '1 avis',
      zero: 'Aucun avis',
    );
    return '$_temp0';
  }

  @override
  String get coreVideoBadge => 'Vidéo';

  @override
  String get coreMute => 'Couper le son';

  @override
  String get coreUnmute => 'Activer le son';

  @override
  String get corePendingSync => 'En attente de synchro';

  @override
  String get coreHiddenByModeration => 'Masqué par la modération';

  @override
  String get coreSuspendedBanner =>
      'Votre compte est suspendu : vous pouvez lire mais plus publier.';

  @override
  String get coreContentUnavailable => 'Contenu indisponible';

  @override
  String get coreReportReasonSpam => 'Spam';

  @override
  String get coreReportReasonInappropriate => 'Contenu inapproprié';

  @override
  String get coreReportReasonWrongInfo => 'Informations erronées';

  @override
  String get coreReportReasonDuplicate => 'Doublon';

  @override
  String get coreReportReasonOther => 'Autre';

  @override
  String get coreRoleUser => 'Utilisateur';

  @override
  String get coreRoleModerator => 'Modérateur';

  @override
  String get coreRoleAdmin => 'Admin';

  @override
  String get navHome => 'Accueil';

  @override
  String get navSearch => 'Rechercher';

  @override
  String get navImmersive => 'Immersif';

  @override
  String get navMap => 'Carte';

  @override
  String get navMessages => 'Messages';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navCreate => 'Créer';

  @override
  String get navProfile => 'Profil';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get navAdmin => 'Back-office';

  @override
  String get navBackToApp => 'Retour à l\'app';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonConfirm => 'Confirmer';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonSend => 'Envoyer';

  @override
  String get commonNext => 'Suivant';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonPublish => 'Publier';

  @override
  String get commonShare => 'Partager';

  @override
  String get commonLike => 'J\'aime';

  @override
  String get commonComment => 'Commenter';

  @override
  String get commonBookmark => 'Signet';

  @override
  String get commonRate => 'Noter';

  @override
  String get commonSeeAll => 'Voir tout';

  @override
  String get commonSee => 'Voir';

  @override
  String get commonLoading => 'Chargement…';

  @override
  String get commonEmpty => 'Rien à afficher pour le moment.';

  @override
  String get commonOk => 'OK';

  @override
  String get commonYes => 'Oui';

  @override
  String get commonNo => 'Non';

  @override
  String get commonAll => 'Tout';

  @override
  String get commonReport => 'Signaler';

  @override
  String get commonFollow => 'S\'abonner';

  @override
  String get commonFollowing => 'Abonné';

  @override
  String get commonMessage => 'Message';

  @override
  String get commonDirections => 'Itinéraire';

  @override
  String get commonSearchHint => 'Rechercher';

  @override
  String commonTodoZone(String zone) {
    return 'Écran provisoire : zone $zone à venir';
  }

  @override
  String get authLoginTitle => 'Connexion';

  @override
  String get authRegisterTitle => 'Créer un compte';

  @override
  String get authTagline => 'Partagez vos meilleurs spots.';

  @override
  String get authEmail => 'E-mail';

  @override
  String get authPassword => 'Mot de passe';

  @override
  String get authConfirmPassword => 'Confirmer le mot de passe';

  @override
  String get authDisplayName => 'Nom affiché';

  @override
  String get authLoginButton => 'Se connecter';

  @override
  String get authRegisterButton => 'S\'inscrire';

  @override
  String get authNoAccount => 'Pas encore de compte ?';

  @override
  String get authHaveAccount => 'Déjà un compte ?';

  @override
  String get authGoRegister => 'Créer un compte';

  @override
  String get authGoLogin => 'Se connecter';

  @override
  String get authLogout => 'Se déconnecter';

  @override
  String get authLogoutConfirmTitle => 'Se déconnecter ?';

  @override
  String get authLogoutConfirmBody =>
      'Vous devrez saisir à nouveau votre e-mail et votre mot de passe.';

  @override
  String get authErrorRequired => 'Ce champ est obligatoire';

  @override
  String get authErrorInvalidEmail => 'Adresse e-mail invalide';

  @override
  String get authErrorPasswordTooShort => '6 caractères minimum';

  @override
  String get authErrorPasswordsDoNotMatch =>
      'Les mots de passe ne correspondent pas';

  @override
  String get authErrorDisplayNameTooLong => '50 caractères maximum';

  @override
  String get authErrorInvalidCredentials => 'E-mail ou mot de passe incorrect';

  @override
  String get authErrorEmailAlreadyInUse =>
      'Cette adresse e-mail est déjà utilisée';

  @override
  String get authErrorWeakPassword => 'Mot de passe trop faible';

  @override
  String get authErrorTooManyRequests =>
      'Trop de tentatives, réessayez plus tard';

  @override
  String get errorNetwork => 'Pas de connexion. Vérifiez votre réseau.';

  @override
  String get errorUnauthorized => 'Session expirée, reconnectez-vous.';

  @override
  String get errorForbidden => 'Action non autorisée.';

  @override
  String get errorSuspended => 'Votre compte est suspendu';

  @override
  String get errorNotFound => 'Introuvable.';

  @override
  String errorValidation(String message) {
    return 'Données invalides : $message';
  }

  @override
  String errorConflict(String message) {
    return 'Conflit : $message';
  }

  @override
  String errorServer(int code) {
    return 'Erreur du serveur ($code).';
  }

  @override
  String get errorFileTooLarge => 'Fichier trop lourd';

  @override
  String get errorUnsupportedFormat => 'Format non supporté';

  @override
  String get errorVideoTooLong => 'Vidéo trop longue (60 s maximum)';

  @override
  String get errorTooManyMedia => '10 médias maximum';

  @override
  String get errorUnknown => 'Une erreur inattendue est survenue.';

  @override
  String get timeNow => 'à l\'instant';

  @override
  String timeMinutes(int n) {
    return 'il y a $n min';
  }

  @override
  String timeHours(int n) {
    return 'il y a $n h';
  }

  @override
  String timeDays(int n) {
    return 'il y a $n j';
  }

  @override
  String timeWeeks(int n) {
    return 'il y a $n sem.';
  }

  @override
  String get categoryCafe => 'Café';

  @override
  String get categoryViewpoint => 'Point de vue';

  @override
  String get categoryStreetArt => 'Street art';

  @override
  String get categoryRestaurant => 'Restaurant';

  @override
  String get categoryPark => 'Parc';

  @override
  String get categoryOther => 'Autre';

  @override
  String get offlineBanner =>
      'Hors ligne — vos publications seront envoyées au retour du réseau';

  @override
  String offlinePending(int n) {
    return '$n en attente';
  }

  @override
  String errorFieldTooShort(int min) {
    return '$min caractères minimum';
  }

  @override
  String errorFieldTooLong(int max) {
    return '$max caractères maximum';
  }

  @override
  String get errorInvalidHandle =>
      '3 à 30 caractères : lettres minuscules, chiffres, . et _';

  @override
  String errorTooManyTags(int max) {
    return '$max tags maximum';
  }

  @override
  String errorTagTooLong(int max) {
    return '$max caractères maximum par tag';
  }

  @override
  String get errorInvalidLocation => 'Position invalide';

  @override
  String get authGoogle => 'Continuer avec Google';

  @override
  String get authOr => 'ou';

  @override
  String get authErrorCancelled => 'Connexion annulée';

  @override
  String get feedYourPost => 'Publier';

  @override
  String get feedCategories => 'Catégories';

  @override
  String feedFilterLabel(String category) {
    return 'Filtrer : $category';
  }

  @override
  String get feedCaughtUp => 'Vous êtes à jour';

  @override
  String get feedCaughtUpHint => 'Vous avez vu tous les posts récents.';

  @override
  String get feedEmpty => 'Aucun post ici';

  @override
  String get feedEmptyHint => 'Essayez une autre catégorie.';

  @override
  String get feedClearFilter => 'Voir tous les posts';

  @override
  String get feedMore => 'plus';

  @override
  String get feedMoreOptions => 'Plus d\'options';

  @override
  String get feedViewOneComment => 'Voir le commentaire';

  @override
  String feedViewAllComments(String count) {
    return 'Voir les $count commentaires';
  }

  @override
  String get feedTapToRate => 'Touchez une étoile pour noter ce spot';

  @override
  String feedYouRated(int value) {
    return 'Vous avez donné $value/5 · touchez pour modifier';
  }

  @override
  String feedRated(int value) {
    return 'Merci ! Vous avez donné $value/5';
  }

  @override
  String feedRateStars(int value) {
    return '$value étoile(s)';
  }

  @override
  String get feedYourRating => 'Votre note';

  @override
  String get feedUnlike => 'Je n\'aime plus';

  @override
  String get feedSaveSpot => 'Mettre un signet sur le spot';

  @override
  String get feedUnsaveSpot => 'Retirer le signet du spot';

  @override
  String feedSaved(String spot) {
    return 'Signet ajouté : $spot';
  }

  @override
  String feedUnsaved(String spot) {
    return 'Signet retiré : $spot';
  }

  @override
  String get feedLinkCopied => 'Lien copié';

  @override
  String get feedSuggestedSpots => 'Spots populaires près de vous';

  @override
  String get feedSuggestedPeople => 'Suggestions pour vous';

  @override
  String get feedViewProfile => 'Profil';

  @override
  String get feedLanguageLine => 'Langue · Français';

  @override
  String get feedCopyright => '© 2026 SPOTSHARE · PROJET ÉTUDIANT';

  @override
  String feedFollowed(String user) {
    return 'Vous suivez maintenant $user';
  }

  @override
  String feedUnfollowed(String user) {
    return 'Vous ne suivez plus $user';
  }

  @override
  String get feedReportTitlePost => 'Signaler ce post';

  @override
  String get feedReportTitleComment => 'Signaler ce commentaire';

  @override
  String get feedReportTitleSpot => 'Signaler ce spot';

  @override
  String get feedReportTitleUser => 'Signaler cet utilisateur';

  @override
  String get feedReportHint =>
      'Votre signalement est anonyme. Un modérateur l\'examinera.';

  @override
  String get feedReportReasonSpam => 'Spam ou publicité';

  @override
  String get feedReportReasonInappropriate => 'Contenu inapproprié';

  @override
  String get feedReportReasonWrongInfo => 'Informations erronées';

  @override
  String get feedReportReasonDuplicate => 'Doublon d\'un autre spot';

  @override
  String get feedReportReasonOther => 'Autre';

  @override
  String get feedReportDetails => 'Détails (facultatif)';

  @override
  String get feedReportDetailsHint => 'Ajoutez des précisions…';

  @override
  String get feedReportSend => 'Envoyer le signalement';

  @override
  String get feedReportSent =>
      'Merci, votre signalement a été envoyé aux modérateurs';

  @override
  String get feedReportAutoHidden =>
      'Merci : ce post est masqué en attendant les modérateurs';

  @override
  String get postTitle => 'Publication';

  @override
  String get postUnavailable => 'Publication indisponible';

  @override
  String get postUnavailableHint =>
      'Elle a été supprimée ou masquée par la modération.';

  @override
  String postCommentsTitle(String count) {
    return 'Commentaires ($count)';
  }

  @override
  String get postSeeSpot => 'Voir le spot';

  @override
  String postPostsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
      one: '1 post',
    );
    return '$_temp0';
  }

  @override
  String postMediaOf(int index, int count) {
    return 'Média $index sur $count';
  }

  @override
  String get postPrevious => 'Post précédent';

  @override
  String get postNext => 'Post suivant';

  @override
  String get postLightboxHint =>
      'Pincez ou touchez deux fois pour zoomer · balayez pour changer de média';

  @override
  String get postMenuSeeSpot => 'Voir le spot';

  @override
  String get postMenuOpenPost => 'Ouvrir le post';

  @override
  String postMenuProfile(String user) {
    return 'Voir le profil de $user';
  }

  @override
  String get postMenuShare => 'Partager…';

  @override
  String get postMenuShowOnMap => 'Voir sur la carte';

  @override
  String get postMenuReport => 'Signaler le post';

  @override
  String get postMenuDelete => 'Supprimer le post';

  @override
  String get postMenuEditCaption => 'Modifier la légende';

  @override
  String get postCaptionHint => 'Écrivez une légende…';

  @override
  String get postCaptionUpdated => 'Légende mise à jour';

  @override
  String get postDeleteTitle => 'Supprimer ce post ?';

  @override
  String get postDeleteBody => 'Il disparaîtra du spot et de votre profil.';

  @override
  String get postDeleted => 'Post supprimé';

  @override
  String get commentTitle => 'Commentaires';

  @override
  String get commentAdd => 'Ajouter un commentaire…';

  @override
  String get commentNone =>
      'Aucun commentaire pour l\'instant. Lancez la conversation !';

  @override
  String get commentReply => 'Répondre';

  @override
  String get commentDelete => 'Supprimer';

  @override
  String get commentDeleteTitle => 'Supprimer ce commentaire ?';

  @override
  String get commentDeleted => 'Commentaire supprimé';

  @override
  String get commentLike => 'Aimer le commentaire';

  @override
  String get shareTitle => 'Partager';

  @override
  String get shareSendTo => 'Envoyer dans une conversation';

  @override
  String get shareCopyLink => 'Copier le lien';

  @override
  String get shareWhatsapp => 'WhatsApp';

  @override
  String get shareEmail => 'E-mail';

  @override
  String get shareMore => 'Plus…';

  @override
  String get shareSent => 'Envoyé ✓';

  @override
  String shareSentTo(String name) {
    return 'Envoyé à $name';
  }

  @override
  String get shareView => 'Voir';

  @override
  String get shareNoTargets => 'Aucune conversation pour l\'instant';

  @override
  String get shareGroup => 'Groupe';

  @override
  String get immersiveSound => 'Son des vidéos';

  @override
  String get immersiveCreate => 'Créer un post';

  @override
  String get immersiveBookmark => 'Signet';

  @override
  String get immersiveSpot => 'Spot';

  @override
  String get immersiveEmpty => 'Aucun post à afficher pour le moment';

  @override
  String get mapAroundPin => 'Autour du signet';

  @override
  String get mapCategory => 'Catégorie';

  @override
  String mapCount(int spots, int posts) {
    return '$spots spot(s) · $posts post(s)';
  }

  @override
  String get mapDesktopHint =>
      'Clic droit ou appui long sur la carte pour poser le signet.';

  @override
  String get mapDropPin => 'Poser un signet';

  @override
  String get mapLongPressHint => 'Appui long sur la carte pour poser un signet';

  @override
  String get mapNearMe => 'Autour de moi';

  @override
  String get mapNone => 'Aucun spot dans ce rayon.';

  @override
  String mapPinAt(String lat, String lng) {
    return 'Point $lat, $lng';
  }

  @override
  String get mapPinAtMe => 'Autour de ma position';

  @override
  String get mapPinLabel => 'Signet';

  @override
  String get mapPlacingHint => 'Cliquez sur la carte pour poser le signet.';

  @override
  String get mapRadius => 'Rayon';

  @override
  String get mapRadiusRange => '100 m – 10 km';

  @override
  String mapRadiusValue(String radius) {
    return 'Rayon : $radius';
  }

  @override
  String get mapSeeSpot => 'Voir le spot';

  @override
  String mapTabPosts(int count) {
    return 'Posts ($count)';
  }

  @override
  String mapTabSpots(int count) {
    return 'Spots ($count)';
  }

  @override
  String get mapToggleList => 'Afficher ou masquer la liste';

  @override
  String get ratingTapToRate => 'Touchez une étoile pour noter ce spot';

  @override
  String ratingThanks(int value) {
    return 'Merci ! Vous avez donné $value/5';
  }

  @override
  String ratingYouGave(int value) {
    return 'Vous avez donné $value/5 · touchez pour modifier';
  }

  @override
  String get ratingYours => 'Votre note';

  @override
  String get spotAbout => 'À propos';

  @override
  String get spotAddedBy => 'Ajouté par';

  @override
  String spotAllPosts(int count) {
    return 'Tous les posts ($count)';
  }

  @override
  String spotCoordinates(String lat, String lng) {
    return 'Coordonnées : $lat, $lng';
  }

  @override
  String get spotCreatedBy => 'Spot créé par';

  @override
  String get spotDirectionsUnavailable => 'Impossible d\'ouvrir l\'itinéraire';

  @override
  String get spotEditDirectAuthor =>
      'Vous avez créé ce spot : vos modifications s\'appliquent immédiatement.';

  @override
  String get spotEditDirectMod =>
      'Vous êtes modérateur : vos modifications s\'appliquent directement.';

  @override
  String get spotEditDirectModLong =>
      'Vous êtes modérateur : vos modifications s\'appliquent immédiatement et sont inscrites au journal d\'audit.';

  @override
  String get spotEditMovePin => 'Touchez la carte pour déplacer le repère.';

  @override
  String get spotEditResetLocation => 'Remettre la position d\'origine';

  @override
  String get spotLinkCopied => 'Lien copié';

  @override
  String get spotMergedNotice =>
      'Ce spot a été fusionné avec un autre : redirection…';

  @override
  String get spotNoPosts => 'Aucun post pour l\'instant';

  @override
  String get spotNoPostsHint => 'Soyez le premier à publier ici.';

  @override
  String get spotNoReviews => 'Pas encore d\'avis';

  @override
  String get spotNotFound => 'Ce spot n\'existe pas ou a été supprimé.';

  @override
  String spotPostsCount(int count) {
    return '$count post(s)';
  }

  @override
  String spotPostsOfSpot(int count) {
    return 'POSTS DE CE SPOT · $count';
  }

  @override
  String get spotPropose => 'Proposer une modification';

  @override
  String get spotProposeHint =>
      'Ce spot ne vous appartient pas : votre proposition sera validée ou refusée par un modérateur.';

  @override
  String get spotPublishHere => 'Publier ici';

  @override
  String get spotRatingsTitle => 'Notes et avis';

  @override
  String get spotReportDetails => 'Détails (facultatif)';

  @override
  String get spotReportDetailsHint =>
      'Aidez les modérateurs à comprendre le problème…';

  @override
  String get spotReportDuplicate => 'Doublon d\'un autre spot';

  @override
  String get spotReportQuestion => 'Pourquoi signalez-vous ce contenu ?';

  @override
  String get spotReportSend => 'Envoyer le signalement';

  @override
  String get spotReportSpam => 'Spam ou publicité';

  @override
  String get spotReportTitle => 'Signaler ce spot';

  @override
  String get spotReportedToast => 'Merci, votre signalement a été envoyé';

  @override
  String get spotSaved => 'Enregistré';

  @override
  String get spotSavedToast => 'Spot ajouté à vos signets';

  @override
  String get spotSeeOnMap => 'Voir sur la carte';

  @override
  String get spotUnsavedToast => 'Spot retiré de vos signets';

  @override
  String spotVideosCount(int count) {
    return '$count vidéo(s)';
  }

  @override
  String suggestionDiffTitle(int count) {
    return '$count modification(s)';
  }

  @override
  String get suggestionEditTitle => 'Modifier le spot';

  @override
  String get suggestionFieldAddress => 'Adresse';

  @override
  String get suggestionFieldCategory => 'Catégorie';

  @override
  String get suggestionFieldDescription => 'Description';

  @override
  String get suggestionFieldLocation => 'Position';

  @override
  String get suggestionFieldTags => 'Tags';

  @override
  String get suggestionFieldTagsHint => 'Tags (séparés par des virgules)';

  @override
  String get suggestionFieldTitle => 'Nom du spot';

  @override
  String get suggestionFixErrors => 'Corrigez les champs en rouge.';

  @override
  String get suggestionNoChange => 'Aucune modification pour l\'instant.';

  @override
  String get suggestionNoChangeHint => 'Modifiez au moins un champ.';

  @override
  String get suggestionProposeTitle => 'Proposer une modification';

  @override
  String get suggestionReadyDirect => 'Prêt à enregistrer';

  @override
  String get suggestionReadyPropose => 'Prêt à envoyer pour validation';

  @override
  String get suggestionReason => 'Raison de la modification';

  @override
  String get suggestionReasonHint => 'Ex. : l\'entrée est dans la cour';

  @override
  String get suggestionSave => 'Enregistrer les modifications';

  @override
  String get suggestionSavedToast => 'Spot mis à jour';

  @override
  String get suggestionSend => 'Envoyer la proposition';

  @override
  String get suggestionSentToast => 'Proposition envoyée aux modérateurs';

  @override
  String get createTitle => 'Nouveau post';

  @override
  String createStepOf(int n) {
    return 'Étape $n/4';
  }

  @override
  String get createStepMedia => 'Médias';

  @override
  String get createStepAnnotate => 'Annoter';

  @override
  String get createStepSpot => 'Choisir le spot';

  @override
  String get createStepCaption => 'Légende';

  @override
  String get createAddMedia => 'Ajoutez photos et vidéos';

  @override
  String createAddMediaHint(int n, int s) {
    return 'Jusqu\'à $n médias · vidéos de $s s maximum';
  }

  @override
  String get createPhoto => 'Photo';

  @override
  String get createVideo => 'Vidéo';

  @override
  String get createGallery => 'Galerie';

  @override
  String get createOrderHint =>
      'Ordre : déplacez le média sélectionné ou faites glisser';

  @override
  String get createMoveLeft => 'Déplacer vers la gauche';

  @override
  String get createMoveRight => 'Déplacer vers la droite';

  @override
  String get createRemoveMedia => 'Retirer ce média';

  @override
  String createMediaN(int n) {
    return 'Média $n';
  }

  @override
  String get createCheckingVideo => 'Lecture de la vidéo…';

  @override
  String createErrorMaxMedia(int n) {
    return '$n médias maximum.';
  }

  @override
  String createErrorVideoLong(String d, int max) {
    return 'Vidéo trop longue ($d) : $max s maximum. Coupez-la puis réessayez.';
  }

  @override
  String createErrorImageBig(int n) {
    return 'Photo trop lourde : $n Mo maximum.';
  }

  @override
  String createErrorVideoBig(int n) {
    return 'Vidéo trop lourde : $n Mo maximum.';
  }

  @override
  String createErrorVideoUnreadable(String f) {
    return 'Impossible de lire cette vidéo $f.';
  }

  @override
  String get createErrorPick => 'Impossible d\'ouvrir la caméra ou la galerie.';

  @override
  String get createAnnotateHint =>
      'Dessinez sur la photo avec le doigt ou la souris';

  @override
  String get createVideoNoAnnot =>
      'Les vidéos ne s\'annotent pas : aperçu seulement.';

  @override
  String get createBrushColor => 'Couleur du pinceau';

  @override
  String get createBrushSize => 'Taille';

  @override
  String get createUndo => 'Annuler le dernier trait';

  @override
  String get createClear => 'Tout effacer';

  @override
  String get createWhichMedia => 'Média à annoter';

  @override
  String get createColorRed => 'Rouge';

  @override
  String get createColorYellow => 'Jaune';

  @override
  String get createColorTheme => 'Couleur du thème';

  @override
  String get createColorInk => 'Encre';

  @override
  String get createColorWhite => 'Blanc';

  @override
  String get createOfflineNote =>
      'Vous êtes hors ligne : le post sera mis en file d\'attente et envoyé au retour du réseau.';

  @override
  String get createSearchSpot => 'Rechercher un spot par nom';

  @override
  String get createNewSpot => 'Créer un nouveau spot';

  @override
  String get createNearbySpots => 'Spots proches de vous';

  @override
  String get createTabNearby => 'Spots à proximité';

  @override
  String createResults(int n) {
    return '$n résultat(s)';
  }

  @override
  String get createNoSpotFound => 'Aucun spot trouvé : créez-le !';

  @override
  String get createSelectedSpot => 'Spot sélectionné';

  @override
  String get createChangeSpot => 'Changer de spot';

  @override
  String createPostsCount(int n) {
    return '$n post(s)';
  }

  @override
  String get createChooseExisting => 'Choisir un spot existant';

  @override
  String get createSpotName => 'Nom du spot';

  @override
  String get createTitlePlaceholder => 'Nom du lieu';

  @override
  String get createFieldCategory => 'Catégorie';

  @override
  String get createFieldPosition => 'Position';

  @override
  String get createFieldTags => 'Tags';

  @override
  String get createFieldDescription => 'Description';

  @override
  String get createDescPlaceholder => 'Qu\'est-ce qui rend ce lieu spécial ?';

  @override
  String get createTagsPlaceholder => 'ex. rooftop';

  @override
  String get createTagsHint =>
      'Entrée, espace ou virgule pour ajouter · 10 max';

  @override
  String createRemoveTag(String tag) {
    return 'Retirer le tag $tag';
  }

  @override
  String get createTagDuplicate => 'Ce tag est déjà ajouté.';

  @override
  String get createTagsMax => '10 tags maximum.';

  @override
  String get createUseGps => 'Ma position (GPS)';

  @override
  String get createLocating => 'Localisation…';

  @override
  String get createOr => 'ou';

  @override
  String get createSearchAddress => 'Rechercher une adresse';

  @override
  String get createSearching => 'Recherche…';

  @override
  String get createNoAddress => 'Aucune adresse trouvée';

  @override
  String get createAddressError => 'Recherche d\'adresse indisponible';

  @override
  String get createGpsSource => 'GPS';

  @override
  String get createGpsApprox => 'GPS indisponible : position approximative';

  @override
  String get createAddressSource => 'Adresse';

  @override
  String get createChange => 'Modifier';

  @override
  String get createMapHint => 'Touchez la carte pour ajuster l\'épingle';

  @override
  String get createDupTitle => 'Ce spot existe peut-être déjà';

  @override
  String get createDupHint =>
      'Un spot existe à moins de 50 m. Publiez plutôt votre post dessus.';

  @override
  String get createDupUse => 'Utiliser ce spot';

  @override
  String createDupDistance(int d) {
    return 'à $d m de la position choisie';
  }

  @override
  String get createDupIgnore => 'Non, c\'est un autre lieu';

  @override
  String get createErrorTitleMin => 'Le nom doit faire au moins 3 caractères.';

  @override
  String get createErrorTitleMax =>
      'Le nom ne doit pas dépasser 80 caractères.';

  @override
  String get createErrorCategory => 'Choisissez une catégorie.';

  @override
  String get createErrorLocation => 'Indiquez la position (GPS ou adresse).';

  @override
  String get createErrorDescMax =>
      'La description ne doit pas dépasser 2000 caractères.';

  @override
  String get createErrorDuplicate => 'Vérifiez le doublon possible ci-dessus.';

  @override
  String createMissing(String list) {
    return 'À compléter : $list';
  }

  @override
  String get createReqTitle => 'nom';

  @override
  String get createReqCategory => 'catégorie';

  @override
  String get createReqLocation => 'position';

  @override
  String get createReqDescription => 'description';

  @override
  String get createReqDuplicate => 'doublon à vérifier';

  @override
  String get createSpotReady => 'Spot prêt';

  @override
  String get createCaption => 'Légende';

  @override
  String get createCaptionPlaceholder => 'Écrivez une légende… #tags bienvenus';

  @override
  String get createCaptionMax =>
      'La légende ne doit pas dépasser 2200 caractères.';

  @override
  String get createCaptionHint => '#hashtags et @mentions sont reconnus';

  @override
  String get createNewSpotLabel => 'Nouveau spot';

  @override
  String createMediaSummary(int p, int v) {
    return '$p photo(s) · $v vidéo(s)';
  }

  @override
  String get createReady => 'Tout est prêt !';

  @override
  String get createPublishOffline => 'Publier hors ligne';

  @override
  String get createPublishing => 'Publication…';

  @override
  String createPublished(String s) {
    return 'Post publié sur $s !';
  }

  @override
  String get createPublishedOffline =>
      'Publié hors ligne : en attente de synchro';

  @override
  String get createSeeSpot => 'Voir le spot';

  @override
  String createPublishFailed(String reason) {
    return 'Publication refusée : $reason';
  }

  @override
  String get createDiscardTitle => 'Abandonner ce post ?';

  @override
  String get createDiscardBody =>
      'Si vous quittez maintenant, vos modifications seront perdues.';

  @override
  String get createDiscard => 'Abandonner';

  @override
  String get createKeep => 'Continuer';

  @override
  String get searchPlaceholder => 'Rechercher spots, posts, personnes, #tags';

  @override
  String get searchClear => 'Effacer la recherche';

  @override
  String get searchRecent => 'Récents';

  @override
  String get searchClearAll => 'Tout effacer';

  @override
  String searchRemoveRecent(String query) {
    return 'Retirer « $query »';
  }

  @override
  String get searchNoRecent => 'Aucune recherche récente.';

  @override
  String get searchExplore => 'Explorer';

  @override
  String get searchExploreEmpty => 'Aucun post à explorer pour le moment.';

  @override
  String get searchTabSpots => 'Spots';

  @override
  String get searchTabPosts => 'Posts';

  @override
  String get searchTabUsers => 'Utilisateurs';

  @override
  String get searchTabTags => 'Tags';

  @override
  String searchNone(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get searchNoneHint => 'Essayez un autre mot ou un autre tag.';

  @override
  String get searchMinChars => 'Tapez au moins 2 caractères.';

  @override
  String searchTagCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count publications',
      one: '1 publication',
    );
    return '$_temp0';
  }

  @override
  String get searchNoPostsYet => 'Pas encore de post';

  @override
  String get profilePosts => 'posts';

  @override
  String get profileSpotsCreated => 'spots créés';

  @override
  String get profileFollowers => 'abonnés';

  @override
  String get profileFollowing => 'abonnements';

  @override
  String profileFollowersCount(String count) {
    return '$count abonnés';
  }

  @override
  String get profileTabPosts => 'Posts';

  @override
  String get profileTabCreated => 'Spots créés';

  @override
  String get profileTabSaved => 'Signets';

  @override
  String get profileEmptyPosts => 'Aucun post';

  @override
  String get profileEmptyPostsHint =>
      'Touchez + pour publier votre premier post.';

  @override
  String get profilePublishFirst => 'Publier votre premier post';

  @override
  String get profileEmptyCreated => 'Aucun spot créé';

  @override
  String get profileEmptyCreatedHint =>
      'Créez un spot en publiant un post sur un nouveau lieu.';

  @override
  String get profileEmptyFavs => 'Aucun signet';

  @override
  String get profileEmptyFavsHint =>
      'Touchez le signet d\'un spot pour le retrouver ici.';

  @override
  String profileSpotPosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
      one: '1 post',
      zero: 'aucun post',
    );
    return '$_temp0';
  }

  @override
  String get profileEdit => 'Modifier le profil';

  @override
  String get profileChangePhoto => 'Modifier la photo';

  @override
  String get profileUploadingPhoto => 'Envoi de la photo…';

  @override
  String get profileDisplayName => 'Nom affiché';

  @override
  String get profileBio => 'Bio';

  @override
  String get profileHandle => 'Pseudo';

  @override
  String get profileHandleTaken => 'Ce pseudo est déjà pris.';

  @override
  String get profileSaved => 'Profil mis à jour';

  @override
  String profileMemberSince(String date) {
    return 'Membre depuis $date';
  }

  @override
  String get profileReportUser => 'Signaler l\'utilisateur';

  @override
  String get profileReportTitle => 'Pourquoi signalez-vous ce compte ?';

  @override
  String get profileReported =>
      'Merci, votre signalement a été envoyé aux modérateurs';

  @override
  String get profileShare => 'Partager le profil';

  @override
  String profileShareText(String name, String handle) {
    return 'Découvrez $name (@$handle) sur SpotShare';
  }

  @override
  String get profileNotFound => 'Utilisateur introuvable';

  @override
  String get profileSuspended => 'Compte suspendu';

  @override
  String get profileFollowersTitle => 'Abonnés';

  @override
  String get profileFollowingTitle => 'Abonnements';

  @override
  String get profileNoFollowers => 'Aucun abonné pour le moment.';

  @override
  String get profileNoFollowing => 'Aucun abonnement pour le moment.';

  @override
  String get profileMore => 'Plus d\'options';

  @override
  String followDone(String user) {
    return 'Vous suivez maintenant $user';
  }

  @override
  String followUndone(String user) {
    return 'Vous ne suivez plus $user';
  }

  @override
  String notifLike(String user, String spot) {
    return '$user a aimé votre post à $spot.';
  }

  @override
  String notifComment(String user, String spot, String text) {
    return '$user a commenté votre post à $spot : $text';
  }

  @override
  String notifFollow(String user) {
    return '$user a commencé à vous suivre.';
  }

  @override
  String notifRating(String user, int value, String spot) {
    return '$user a donné $value★ à $spot.';
  }

  @override
  String notifMention(String user, String text) {
    return '$user vous a mentionné : $text';
  }

  @override
  String notifEditApproved(String user, String spot) {
    return '$user a accepté votre modification de $spot.';
  }

  @override
  String notifEditRejected(String user, String spot) {
    return '$user a refusé votre modification de $spot.';
  }

  @override
  String notifEditRejectedReason(String user, String spot, String reason) {
    return '$user a refusé votre modification de $spot : $reason';
  }

  @override
  String notifReportResolved(String spot) {
    return 'Votre signalement sur $spot a été traité. Merci !';
  }

  @override
  String get notifSomeSpot => 'un spot';

  @override
  String get notifSomeone => 'Quelqu\'un';

  @override
  String get notifReadAll => 'Tout marquer comme lu';

  @override
  String get notifAllRead => 'Toutes les notifications sont lues';

  @override
  String get notifAllCaughtUp => 'Tout est lu';

  @override
  String notifUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count non lues',
      one: '1 non lue',
    );
    return '$_temp0';
  }

  @override
  String get notifGroupToday => 'Aujourd\'hui';

  @override
  String get notifGroupWeek => 'Cette semaine';

  @override
  String get notifGroupEarlier => 'Plus tôt';

  @override
  String get notifEmpty => 'Aucune notification pour le moment.';

  @override
  String get notifSystem => 'Équipe SpotShare';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get settingsAppearanceDesc =>
      'Personnalisez l\'apparence de SpotShare. Chaque changement s\'applique immédiatement et est mémorisé sur cet appareil.';

  @override
  String get settingsMode => 'Mode';

  @override
  String get settingsModeDesc =>
      'Système suit le réglage clair/sombre de votre appareil.';

  @override
  String get settingsModeSystem => 'Système';

  @override
  String get settingsModeLight => 'Clair';

  @override
  String get settingsModeDark => 'Sombre';

  @override
  String settingsModeSystemHint(String mode) {
    return 'Suit le réglage du téléphone (actuellement : $mode).';
  }

  @override
  String get settingsTheme => 'Thème de couleurs';

  @override
  String get settingsThemeHint => 'Appliqué instantanément';

  @override
  String get settingsThemeDesc =>
      'Chaque thème change la couleur d\'action et le dégradé des anneaux. Les aperçus utilisent le mode actuel.';

  @override
  String get settingsPaletteSunset => 'Dégradé orange-rose, bleu d\'action';

  @override
  String get settingsPaletteVinyl => 'Vert vif sur noir profond';

  @override
  String get settingsPaletteGhost => 'Jaune électrique contrasté';

  @override
  String get settingsPaletteOcean => 'Bleu ciel apaisant';

  @override
  String get settingsPaletteGrape => 'Violet et rose';

  @override
  String get settingsSelected => 'Sélectionné';

  @override
  String settingsPreviewLikes(String count) {
    return '$count J\'aime';
  }

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageDesc =>
      'Langue de l\'interface. Les contenus publiés par les autres membres ne sont pas traduits.';

  @override
  String get settingsLanguageFr => 'Français';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsAccount => 'Compte';

  @override
  String get settingsAccountDesc =>
      'Gérez votre profil et votre session, et testez le mode hors ligne.';

  @override
  String get settingsSignedInAs => 'Connecté en tant que';

  @override
  String get settingsMyBookmarks => 'Mes signets';

  @override
  String get settingsAdminHint => 'Ouvre le back-office de modération.';

  @override
  String get settingsOfflineSection => 'Hors ligne';

  @override
  String get settingsOffline => 'Simuler le mode hors ligne';

  @override
  String get settingsOfflineHint =>
      'Les posts et messages attendent le retour du réseau.';

  @override
  String get settingsOfflineOn => 'Mode hors ligne activé';

  @override
  String get settingsOfflineOff => 'De retour en ligne';

  @override
  String settingsPendingOps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opérations en attente de synchro',
      one: '1 opération en attente de synchro',
      zero: 'Aucune opération en attente',
    );
    return '$_temp0';
  }

  @override
  String get settingsSuggestions => 'Mes propositions';

  @override
  String get settingsSuggestionsDesc =>
      'Les modifications de spots que vous avez proposées et leur statut.';

  @override
  String get settingsNoSuggestions =>
      'Vous n\'avez proposé aucune modification. Sur une page spot, utilisez « Proposer une modification ».';

  @override
  String get settingsStatusPending => 'En attente';

  @override
  String get settingsStatusApproved => 'Acceptée';

  @override
  String get settingsStatusRejected => 'Refusée';

  @override
  String settingsRejectReason(String reason) {
    return 'Motif du refus : $reason';
  }

  @override
  String get settingsFieldTitle => 'Nom';

  @override
  String get settingsFieldDescription => 'Description';

  @override
  String get settingsFieldCategory => 'Catégorie';

  @override
  String get settingsFieldAddress => 'Adresse';

  @override
  String get settingsFieldLocation => 'Position';

  @override
  String get settingsFieldTags => 'Tags';

  @override
  String get settingsBoDesc =>
      'Modération : propositions de modification, signalements, spots, posts, utilisateurs et journal d\'audit.';

  @override
  String get settingsBoOpen => 'Ouvrir le back-office';

  @override
  String get settingsBoPending => 'propositions en attente';

  @override
  String get settingsBoReports => 'signalements ouverts';

  @override
  String get settingsBoPosts => 'posts publiés';

  @override
  String settingsLogoutTitle(String handle) {
    return 'Se déconnecter de $handle ?';
  }

  @override
  String get settingsLogoutBody =>
      'Vous devrez vous reconnecter pour publier et voir vos messages.';

  @override
  String get settingsVersion => 'Version 1.0';

  @override
  String messagesUnreadCount(int n) {
    return '$n non lu(s)';
  }

  @override
  String get messagesNew => 'Nouveau message';

  @override
  String get messagesSearchHint => 'Rechercher une conversation';

  @override
  String get messagesNoResult => 'Aucune conversation trouvée.';

  @override
  String get messagesEmptyList =>
      'Aucune conversation pour le moment. Écrivez à quelqu\'un !';

  @override
  String get messagesYouPrefix => 'Vous : ';

  @override
  String messagesSenderPrefix(String name) {
    return '$name : ';
  }

  @override
  String get messagesSharedSpot => 'a partagé un spot';

  @override
  String get messagesSharedPost => 'a partagé un post';

  @override
  String get messagesStartConversation => 'Démarrez la conversation';

  @override
  String get messagesNewGroup => 'Nouveau groupe';

  @override
  String get messagesListTitle => 'Messages';

  @override
  String get messagesEmptyPaneTitle => 'Vos messages';

  @override
  String get messagesEmptyPaneText =>
      'Envoyez des messages privés, des spots et des posts à vos amis ou à un groupe.';

  @override
  String get messagesSendMessage => 'Envoyer un message';

  @override
  String convMembers(int n) {
    return '$n participants';
  }

  @override
  String get convOnSpotShare => 'Sur SpotShare';

  @override
  String get convInfo => 'Informations';

  @override
  String get convViewProfile => 'Voir le profil';

  @override
  String get convLeave => 'Quitter le groupe';

  @override
  String convLeaveConfirmTitle(String name) {
    return 'Quitter « $name » ?';
  }

  @override
  String get convLeaveConfirmBody =>
      'Vous ne recevrez plus les messages de ce groupe.';

  @override
  String get convLeft => 'Vous avez quitté le groupe';

  @override
  String get convYouShort => 'vous';

  @override
  String get convNotFound =>
      'Cette conversation n\'existe pas ou vous n\'en faites plus partie.';

  @override
  String get convSearchPeople => 'Rechercher des personnes';

  @override
  String get convTo => 'À :';

  @override
  String get convGroupName => 'Nom du groupe';

  @override
  String get convGroupNameHint => 'ex. Brunch du dimanche 🥐';

  @override
  String get convGroupHint => 'Plusieurs personnes : donnez un nom au groupe.';

  @override
  String get convPickPeople => 'Choisissez au moins une personne';

  @override
  String get convGroupNeedsName => 'Donnez un nom au groupe';

  @override
  String get convCreateGroup => 'Créer le groupe';

  @override
  String convChatWith(String name) {
    return 'Discuter avec $name';
  }

  @override
  String get convTooMany => '20 participants au maximum';

  @override
  String get convNameTooLong => '50 caractères maximum';

  @override
  String convGroupCreated(String name) {
    return 'Groupe « $name » créé';
  }

  @override
  String get convNoPeople => 'Aucune personne trouvée.';

  @override
  String convRemovePerson(String name) {
    return 'Retirer $name';
  }

  @override
  String get chatPlaceholder => 'Votre message…';

  @override
  String chatSendEmoji(String emoji) {
    return 'Envoyer $emoji';
  }

  @override
  String get chatSent => 'Envoyé';

  @override
  String get chatSeen => 'Vu';

  @override
  String chatSeenBy(int n) {
    return 'Vu par $n';
  }

  @override
  String get chatSpotLabel => 'Spot';

  @override
  String get chatOpenSpot => 'Ouvrir le spot';

  @override
  String get chatOpenPost => 'Voir le post';

  @override
  String get chatUnavailable => 'Ce contenu n\'est plus disponible';

  @override
  String chatSendFailed(String reason) {
    return 'Message non envoyé : $reason';
  }

  @override
  String get chatLoadOlder => 'Messages plus anciens';

  @override
  String get chatEmoji => 'Emoji';

  @override
  String get chatSendHeart => 'Envoyer un cœur';

  @override
  String get systemChannelSocialName => 'Activité';

  @override
  String get systemChannelSocialDescription =>
      'J\'aime, commentaires, abonnements, notes, mentions et modération';

  @override
  String get systemChannelMessagesName => 'Messages';

  @override
  String get systemChannelMessagesDescription =>
      'Nouveaux messages privés et de groupe';

  @override
  String get systemChannelSyncName => 'Publications';

  @override
  String get systemChannelSyncDescription =>
      'Posts envoyés en arrière-plan au retour du réseau';

  @override
  String get systemPostPublishedTitle => 'Votre post a été publié';

  @override
  String get systemPostPublishedBody =>
      'Il a été envoyé dès le retour du réseau. Touchez pour le voir.';

  @override
  String get systemPushToggle => 'Notifications push';

  @override
  String get systemPushToggleSubtitle =>
      'J\'aime, commentaires, abonnements et messages sur cet appareil';

  @override
  String get systemPushBlocked =>
      'Notifications bloquées dans les réglages du téléphone';

  @override
  String get systemPushUnsupported =>
      'Pas de notifications push sur cette plateforme';
}
