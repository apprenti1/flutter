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
  String get adminPill => 'Back-office';

  @override
  String get adminGroupOverview => 'Pilotage';

  @override
  String get adminGroupModeration => 'Modération';

  @override
  String get adminGroupContent => 'Contenus';

  @override
  String get adminGroupSystem => 'Système';

  @override
  String get adminNavDashboard => 'Tableau de bord';

  @override
  String get adminNavSuggestions => 'Propositions';

  @override
  String get adminNavReports => 'Signalements';

  @override
  String get adminNavSpots => 'Spots';

  @override
  String get adminNavPosts => 'Posts';

  @override
  String get adminNavUsers => 'Utilisateurs';

  @override
  String get adminNavAudit => 'Journal d\'audit';

  @override
  String get adminNavSettings => 'Paramètres de modération';

  @override
  String get adminMenu => 'Menu du back-office';

  @override
  String get adminSearchPlaceholder =>
      'Rechercher un spot, un post, un utilisateur…';

  @override
  String adminSearchEmpty(String q) {
    return 'Aucun résultat pour « $q »';
  }

  @override
  String get adminSearchHint => 'Tapez au moins 2 caractères';

  @override
  String get adminSearchSpots => 'Spots';

  @override
  String get adminSearchPosts => 'Posts';

  @override
  String get adminSearchUsers => 'Utilisateurs';

  @override
  String get adminStatusActive => 'Actif';

  @override
  String get adminStatusSuspended => 'Suspendu';

  @override
  String get adminPrefsTheme => 'Thème de couleurs';

  @override
  String get adminPrefsMode => 'Mode d\'affichage';

  @override
  String get adminPrefsLang => 'Langue';

  @override
  String get adminModeSystem => 'Système';

  @override
  String get adminModeLight => 'Clair';

  @override
  String get adminModeDark => 'Sombre';

  @override
  String get adminAccountMenu => 'Compte et rôle';

  @override
  String get adminAccountTitle => 'Connecté en tant que';

  @override
  String get adminAccountHintMod =>
      'Modérateur : vous ne pouvez ni changer les rôles ni modifier les réglages.';

  @override
  String get adminAccountHintAdmin =>
      'Admin : vous avez accès à toutes les actions.';

  @override
  String get adminSentTitle => 'Notifications envoyées';

  @override
  String get adminSentEmpty =>
      'Aucune notification envoyée pendant cette session.';

  @override
  String get adminSentHint =>
      'Créées par l\'API : elles arrivent dans l\'app des destinataires.';

  @override
  String adminSentTo(String handle) {
    return 'À @$handle';
  }

  @override
  String adminNotifEditApproved(String spot) {
    return 'Votre proposition sur « $spot » a été acceptée';
  }

  @override
  String adminNotifEditRejected(String spot) {
    return 'Votre proposition sur « $spot » a été refusée';
  }

  @override
  String get adminNotifReportResolved => 'Votre signalement a été traité';

  @override
  String get adminOptional => 'facultatif';

  @override
  String get adminReasonRequired => 'Motif obligatoire (3 caractères minimum)';

  @override
  String get adminUnknownUser => 'Compte inconnu';

  @override
  String get adminYou => 'vous';

  @override
  String get adminDeleted => 'supprimé';

  @override
  String get adminSystem => 'Système';

  @override
  String get adminRefresh => 'Actualiser';

  @override
  String get adminDashTitle => 'Tableau de bord';

  @override
  String get adminDashSubtitle =>
      'Vue d\'ensemble de l\'activité et de la modération';

  @override
  String get adminKpiUsers => 'Utilisateurs';

  @override
  String get adminKpiSpots => 'Spots';

  @override
  String get adminKpiPosts => 'Posts';

  @override
  String get adminKpiVideos => 'Posts vidéo';

  @override
  String get adminKpiReports => 'Signalements ouverts';

  @override
  String get adminKpiSuggestions => 'Propositions en attente';

  @override
  String get adminKpiVs7 => 'vs 7 j précédents';

  @override
  String get adminKpiVs30 => 'vs 30 j précédents';

  @override
  String get adminKpiFlat => 'stable';

  @override
  String get adminChartTitle => 'Activité des 14 derniers jours';

  @override
  String get adminChartPosts => 'Posts publiés';

  @override
  String get adminChartUsers => 'Nouveaux utilisateurs';

  @override
  String adminChartTotal(int n) {
    return '$n sur la période';
  }

  @override
  String get adminChartToggle => 'Afficher ou masquer la série';

  @override
  String get adminTopTitle => 'Top 5 des spots';

  @override
  String get adminTopByPosts => 'Posts';

  @override
  String get adminTopByRating => 'Note';

  @override
  String get adminDonutTitle => 'Spots par catégorie';

  @override
  String get adminDonutTotal => 'spots';

  @override
  String get adminRecentTitle => 'Dernières actions de modération';

  @override
  String get adminWorkTitle => 'À traiter';

  @override
  String get adminWorkNone => 'Rien à traiter : tout est à jour.';

  @override
  String adminWorkSuggestions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n propositions en attente',
      one: '1 proposition en attente',
      zero: '0 proposition en attente',
    );
    return '$_temp0';
  }

  @override
  String adminWorkReports(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cibles signalées',
      one: '1 cible signalée',
      zero: '0 cible signalée',
    );
    return '$_temp0';
  }

  @override
  String adminWorkSuspended(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n comptes suspendus',
      one: '1 compte suspendu',
      zero: '0 compte suspendu',
    );
    return '$_temp0';
  }

  @override
  String adminWorkLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'dont $n au-delà de 48 h',
      one: 'dont 1 au-delà de 48 h',
      zero: 'aucune au-delà de 48 h',
    );
    return '$_temp0';
  }

  @override
  String adminPostsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n posts',
      one: '1 post',
      zero: '0 post',
    );
    return '$_temp0';
  }

  @override
  String get adminSugTitle => 'Propositions de modification';

  @override
  String get adminSugSubtitle =>
      'Modifications de spots proposées par des utilisateurs qui n\'en sont pas les auteurs';

  @override
  String get adminSugTabPending => 'En attente';

  @override
  String get adminSugTabApproved => 'Approuvées';

  @override
  String get adminSugTabRejected => 'Refusées';

  @override
  String get adminSugSearch => 'Filtrer par spot, auteur ou motif…';

  @override
  String get adminSugReason => 'Motif de l\'auteur';

  @override
  String get adminSugNoReason => 'Aucun motif fourni';

  @override
  String get adminSugBefore => 'Avant';

  @override
  String get adminSugAfter => 'Après';

  @override
  String adminSugMoved(int m) {
    return 'Déplacement de $m m';
  }

  @override
  String adminSugStale(String v) {
    return 'La valeur actuelle a changé depuis la proposition : $v';
  }

  @override
  String get adminSugSpotGone =>
      'Ce spot n\'existe plus (fusionné ou supprimé) : la proposition ne peut plus être appliquée.';

  @override
  String get adminSugApprove => 'Approuver';

  @override
  String get adminSugReject => 'Refuser';

  @override
  String get adminSugViewSpot => 'Voir le spot';

  @override
  String adminSugApprovedBy(String name, String time) {
    return 'Approuvée par $name · $time';
  }

  @override
  String adminSugRejectedBy(String name, String time) {
    return 'Refusée par $name · $time';
  }

  @override
  String adminSugRejectReason(String reason) {
    return 'Motif du refus : $reason';
  }

  @override
  String adminSugToastApproved(String spot, String handle) {
    return 'Proposition approuvée, « $spot » mis à jour. @$handle est notifié.';
  }

  @override
  String adminSugToastRejected(String handle) {
    return 'Proposition refusée. @$handle est notifié.';
  }

  @override
  String get adminSugRejectTitle => 'Refuser la proposition';

  @override
  String adminSugRejectBody(String handle, String spot) {
    return 'Expliquez à @$handle pourquoi sa proposition sur « $spot » est refusée. Le motif lui sera envoyé.';
  }

  @override
  String get adminSugRejectLabel => 'Motif du refus';

  @override
  String get adminSugEmptyPending => 'Aucune proposition en attente';

  @override
  String get adminSugEmptyApproved => 'Aucune proposition approuvée';

  @override
  String get adminSugEmptyRejected => 'Aucune proposition refusée';

  @override
  String get adminSugEmptyHint =>
      'Les propositions envoyées depuis l\'app apparaîtront ici.';

  @override
  String get adminSugModeOn =>
      'Les propositions passent par la validation d\'un modérateur, à traiter sous 48 h.';

  @override
  String adminSugFields(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n champs',
      one: '1 champ',
      zero: '0 champ',
    );
    return '$_temp0';
  }

  @override
  String get adminSugOverdue => 'Plus de 48 h';

  @override
  String get adminSugOverdueHint =>
      'Délai de modération de 48 h dépassé : à traiter en priorité.';

  @override
  String get adminPresetInaccurate => 'Information inexacte';

  @override
  String get adminPresetUnclear => 'Proposition peu claire';

  @override
  String get adminPresetSpam => 'Spam ou promotion';

  @override
  String get adminPresetAlready => 'Déjà corrigé';

  @override
  String get adminPresetHarass => 'Harcèlement';

  @override
  String get adminPresetFake => 'Usurpation d\'identité';

  @override
  String get adminPresetInappropriate => 'Contenu inapproprié';

  @override
  String get adminFieldTitle => 'Nom';

  @override
  String get adminFieldCategory => 'Catégorie';

  @override
  String get adminFieldAddress => 'Adresse';

  @override
  String get adminFieldDescription => 'Description';

  @override
  String get adminFieldTags => 'Tags';

  @override
  String get adminFieldLocation => 'Position';

  @override
  String get adminRepTitle => 'Signalements';

  @override
  String get adminRepSubtitle =>
      'Regroupés par cible, les plus récents en premier';

  @override
  String get adminRepTabOpen => 'Ouverts';

  @override
  String get adminRepTabClosed => 'Traités';

  @override
  String get adminRepTabAll => 'Tous';

  @override
  String get adminTypeAll => 'Tous';

  @override
  String get adminTypePost => 'Post';

  @override
  String get adminTypeComment => 'Commentaire';

  @override
  String get adminTypeSpot => 'Spot';

  @override
  String get adminTypeUser => 'Utilisateur';

  @override
  String adminRepCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n signalements',
      one: '1 signalement',
      zero: '0 signalement',
    );
    return '$_temp0';
  }

  @override
  String adminRepOpenCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ouverts',
      one: '1 ouvert',
      zero: '0 ouvert',
    );
    return '$_temp0';
  }

  @override
  String get adminRStatusOpen => 'Ouvert';

  @override
  String get adminRStatusResolved => 'Résolu';

  @override
  String get adminRStatusDismissed => 'Classé sans suite';

  @override
  String get adminRepNoDetails => 'Sans précision';

  @override
  String get adminRepPreview => 'Aperçu de la cible';

  @override
  String get adminRepReports => 'Signalements reçus';

  @override
  String get adminRepActions => 'Actions';

  @override
  String adminRepThreshold(int n, int max) {
    return '$n / $max signalements ouverts avant masquage automatique';
  }

  @override
  String get adminRepThresholdOff => 'Masquage automatique désactivé';

  @override
  String get adminRepDeletedTarget => 'Cible supprimée ou introuvable.';

  @override
  String adminRepClosedBy(String name, String time) {
    return 'Traité par $name · $time';
  }

  @override
  String get adminRepEmptyOpen => 'Aucun signalement ouvert';

  @override
  String get adminRepEmptyClosed => 'Aucun signalement traité';

  @override
  String get adminRepEmptyAll => 'Aucun signalement';

  @override
  String get adminRepEmptyHint =>
      'Les signalements envoyés depuis l\'app apparaîtront ici.';

  @override
  String get adminRepNearby => 'Spots proches';

  @override
  String get adminRepNoNearby => 'Aucun autre spot à moins de 1 km';

  @override
  String get adminRepDismissTitle => 'Classer sans suite ?';

  @override
  String adminRepDismissBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Les $n signalements ouverts sur cette cible seront fermés sans action.',
      one: 'Le signalement ouvert sur cette cible sera fermé sans action.',
      zero: 'Aucun signalement ouvert sur cette cible.',
    );
    return '$_temp0';
  }

  @override
  String adminRepOnPost(String handle, String spot) {
    return 'Sur le post de @$handle · $spot';
  }

  @override
  String get adminResolutionHidden => 'post masqué';

  @override
  String get adminResolutionShown => 'post réaffiché';

  @override
  String get adminResolutionDeleted => 'cible supprimée';

  @override
  String get adminResolutionSuspended => 'compte suspendu';

  @override
  String get adminResolutionMerged => 'spots fusionnés';

  @override
  String get adminResolutionDismissed => 'sans suite';

  @override
  String get adminResolutionAutoHidden => 'masqué automatiquement';

  @override
  String get adminResolutionEdited => 'spot modifié';

  @override
  String get adminActHidePost => 'Masquer le post';

  @override
  String get adminActShowPost => 'Afficher le post';

  @override
  String get adminActDeleteComment => 'Supprimer le commentaire';

  @override
  String get adminActSuspend => 'Suspendre l\'utilisateur';

  @override
  String get adminActReactivate => 'Réactiver l\'utilisateur';

  @override
  String get adminActSuspendAuthor => 'Suspendre l\'auteur';

  @override
  String get adminActMerge => 'Fusionner les doublons';

  @override
  String get adminActEditSpot => 'Modifier le spot';

  @override
  String get adminActDismiss => 'Classer sans suite';

  @override
  String get adminActViewPost => 'Voir le post';

  @override
  String get adminActOpenUser => 'Voir le profil';

  @override
  String get adminActPreview => 'Aperçu';

  @override
  String get adminActOpenSpot => 'Voir le spot';

  @override
  String get adminActDetails => 'Détails';

  @override
  String get adminToastPostHidden => 'Post masqué · signaleurs notifiés';

  @override
  String get adminToastPostShown => 'Post de nouveau visible';

  @override
  String get adminToastCommentDeleted => 'Commentaire supprimé';

  @override
  String adminToastUserSuspended(String handle) {
    return '@$handle est suspendu';
  }

  @override
  String adminToastUserReactivated(String handle) {
    return '@$handle est réactivé';
  }

  @override
  String adminToastDismissed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n signalements classés sans suite',
      one: '1 signalement classé sans suite',
      zero: 'Aucun signalement classé',
    );
    return '$_temp0';
  }

  @override
  String get adminCommentDeleteTitle => 'Supprimer le commentaire ?';

  @override
  String adminCommentDeleteBody(String handle) {
    return 'Le commentaire de @$handle sera définitivement supprimé.';
  }

  @override
  String get adminColCover => 'Couverture';

  @override
  String get adminColName => 'Nom';

  @override
  String get adminColCategory => 'Catégorie';

  @override
  String get adminColPosts => 'Posts';

  @override
  String get adminColRating => 'Note';

  @override
  String get adminColCreator => 'Créateur';

  @override
  String get adminColCreated => 'Créé le';

  @override
  String get adminColActions => 'Actions';

  @override
  String get adminColMedia => 'Média';

  @override
  String get adminColCaption => 'Légende';

  @override
  String get adminColSpot => 'Spot';

  @override
  String get adminColAuthor => 'Auteur';

  @override
  String get adminColLikes => 'J\'aime';

  @override
  String get adminColComments => 'Comm.';

  @override
  String get adminColDate => 'Date';

  @override
  String get adminColVisibility => 'Visibilité';

  @override
  String get adminColUser => 'Utilisateur';

  @override
  String get adminColRole => 'Rôle';

  @override
  String get adminColStatus => 'Statut';

  @override
  String get adminColReports => 'Signal.';

  @override
  String get adminColJoined => 'Inscrit le';

  @override
  String get adminEmptyFiltered => 'Aucun résultat';

  @override
  String get adminEmptyFilteredHint =>
      'Essayez un autre mot-clé ou réinitialisez les filtres.';

  @override
  String get adminResetFilters => 'Réinitialiser les filtres';

  @override
  String adminPager(int start, int end, int total) {
    return '$start–$end sur $total';
  }

  @override
  String get adminPrev => 'Page précédente';

  @override
  String get adminNext => 'Page suivante';

  @override
  String adminSortBy(String col) {
    return 'Trier par $col';
  }

  @override
  String get adminSpotsTitle => 'Spots';

  @override
  String adminSpotsSubtitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n spots référencés',
      one: '1 spot référencé',
      zero: 'Aucun spot référencé',
    );
    return '$_temp0';
  }

  @override
  String get adminSpotsSearch => 'Rechercher par nom, adresse, tag…';

  @override
  String get adminCatAll => 'Toutes catégories';

  @override
  String get adminEditTitle => 'Modifier le spot';

  @override
  String get adminEditNameHelp => '3 à 80 caractères';

  @override
  String get adminWarnNameDup => 'Un autre spot porte déjà ce nom';

  @override
  String get adminErrTag => 'Tag invalide : 30 caractères maximum, sans espace';

  @override
  String get adminErrTagDup => 'Ce tag est déjà présent';

  @override
  String get adminEditTagsHelp =>
      'Entrée ou virgule pour ajouter ; 10 tags maximum';

  @override
  String get adminEditTagPlaceholder => 'Ajouter un tag…';

  @override
  String get adminEditMapHelp =>
      'Touchez la carte pour déplacer le spot. Le cercle montre le rayon anti-doublon (50 m).';

  @override
  String adminEditMoved(int m) {
    return 'Déplacé de $m m';
  }

  @override
  String get adminEditNotMoved => 'Position d\'origine';

  @override
  String get adminEditResetPos => 'Position initiale';

  @override
  String adminWarnNear(String name, int m) {
    return '« $name » est à $m m : doublon possible';
  }

  @override
  String adminEditSaved(String name) {
    return '« $name » mis à jour';
  }

  @override
  String get adminEditDiscardTitle => 'Abandonner les modifications ?';

  @override
  String get adminEditDiscardBody =>
      'Les changements non enregistrés seront perdus.';

  @override
  String get adminEditDiscard => 'Abandonner';

  @override
  String get adminEditDanger => 'Zone sensible';

  @override
  String adminEditCreatedBy(String name, String date) {
    return 'Créé par $name le $date';
  }

  @override
  String adminEditDirty(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n champs modifiés',
      one: '1 champ modifié',
      zero: 'Aucun champ modifié',
    );
    return '$_temp0';
  }

  @override
  String get adminEditClean => 'Aucune modification';

  @override
  String get adminEditInvalid => 'Corrigez les erreurs pour enregistrer';

  @override
  String adminEditRemoveTag(String tag) {
    return 'Retirer le tag $tag';
  }

  @override
  String get adminEditMergeHelp =>
      'Déplace tous les posts vers un autre spot, puis marque celui-ci comme fusionné.';

  @override
  String get adminEditDeleteHelp => 'Supprime le spot et tous ses posts.';

  @override
  String get adminEditViewPosts => 'Voir ses posts';

  @override
  String get adminEditGone => 'Ce spot n\'existe plus.';

  @override
  String adminDelTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String adminDelBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n posts',
      one: '1 post',
      zero: 'aucun post',
    );
    return 'Cette action est définitive. Les éléments rattachés seront aussi supprimés : $_temp0, leurs commentaires et J\'aime, les notes et les signets.';
  }

  @override
  String get adminDelAck =>
      'Je comprends que les posts de ce spot seront supprimés en cascade';

  @override
  String adminDelDone(String name) {
    return '« $name » supprimé';
  }

  @override
  String get adminMergeTitle => 'Fusionner des doublons';

  @override
  String get adminMergeSource => 'Doublon (sera fusionné)';

  @override
  String get adminMergeTarget => 'Spot conservé';

  @override
  String get adminMergePick => 'Choisissez le spot à conserver';

  @override
  String get adminMergeSearch => 'Rechercher un spot par nom…';

  @override
  String adminMergeNear(int m) {
    return 'Doublons probables (moins de $m m)';
  }

  @override
  String adminMergeNoneNear(int m) {
    return 'Aucun spot à moins de $m m. Spots les plus proches :';
  }

  @override
  String get adminMergeResults => 'Résultats de recherche';

  @override
  String get adminMergeNoResults => 'Aucun spot ne correspond';

  @override
  String get adminMergeSwap => 'Inverser';

  @override
  String get adminMergeChange => 'Changer';

  @override
  String get adminMergeSummary => 'Ce qui va se passer';

  @override
  String adminMergeSPosts(int n, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n posts déplacés vers « $name »',
      one: '1 post déplacé vers « $name »',
      zero: 'Aucun post à déplacer vers « $name »',
    );
    return '$_temp0';
  }

  @override
  String adminMergeSRatings(int n, String rating) {
    return '$n avis réunis, note recalculée (environ $rating ★)';
  }

  @override
  String adminMergeSTags(String tags) {
    return 'Tags du spot conservé : $tags';
  }

  @override
  String adminMergeSDelete(String name) {
    return '« $name » sera marqué comme fusionné et redirigera vers le spot conservé';
  }

  @override
  String adminMergeSReports(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n signalements ouverts sur le doublon seront résolus',
      one: '1 signalement ouvert sur le doublon sera résolu',
      zero: 'Aucun signalement ouvert sur le doublon',
    );
    return '$_temp0';
  }

  @override
  String get adminMergeConfirm => 'Fusionner';

  @override
  String adminMergeDone(String from, String to, int n) {
    return '« $from » fusionné dans « $to » ($n posts déplacés)';
  }

  @override
  String adminMergeDistance(int m) {
    return 'à $m m';
  }

  @override
  String adminMergeFar(int m) {
    return 'Les deux spots sont à $m m l\'un de l\'autre (plus de 200 m) : vérifiez qu\'il s\'agit bien du même lieu.';
  }

  @override
  String get adminPostsTitle => 'Posts';

  @override
  String adminPostsSubtitle(int n, int h) {
    return '$n posts · $h masqué(s)';
  }

  @override
  String get adminPostsSearch => 'Rechercher une légende, un spot, un auteur…';

  @override
  String get adminVisAll => 'Tous';

  @override
  String get adminVisVisible => 'Visibles';

  @override
  String get adminVisHidden => 'Masqués';

  @override
  String get adminMediaAll => 'Tous médias';

  @override
  String get adminMediaPhoto => 'Photos';

  @override
  String get adminMediaVideo => 'Vidéos';

  @override
  String get adminBadgeVisible => 'Visible';

  @override
  String get adminBadgeHidden => 'Masqué';

  @override
  String adminPreviewTitle(String handle) {
    return 'Post de @$handle';
  }

  @override
  String adminPreviewComments(int n) {
    return 'Commentaires ($n)';
  }

  @override
  String get adminPreviewNoComments => 'Aucun commentaire';

  @override
  String adminSec(int n) {
    return '$n s';
  }

  @override
  String adminPreviewRulesOk(int n, int max, int s) {
    return '$n / $max médias · vidéos ≤ $s s : conforme';
  }

  @override
  String adminPreviewRulesKo(int n, int max, int s) {
    return 'Hors des règles actuelles ($n / $max médias, vidéos ≤ $s s)';
  }

  @override
  String get adminMediaPrev => 'Média précédent';

  @override
  String get adminMediaNext => 'Média suivant';

  @override
  String get adminUsersTitle => 'Utilisateurs';

  @override
  String adminUsersSubtitle(int n, int s) {
    return '$n comptes · $s suspendu(s)';
  }

  @override
  String get adminUsersSearch => 'Rechercher par nom ou @pseudo…';

  @override
  String get adminRoleAll => 'Tous les rôles';

  @override
  String get adminStatusAll => 'Tous les statuts';

  @override
  String get adminRoleLocked => 'Seul un admin peut changer les rôles';

  @override
  String get adminRoleSelf => 'Vous ne pouvez pas modifier votre propre rôle';

  @override
  String adminRoleTitle(String handle) {
    return 'Changer le rôle de @$handle ?';
  }

  @override
  String adminRoleBody(String fromRole, String toRole, String name) {
    return '$fromRole → $toRole pour $name. Le changement est immédiat.';
  }

  @override
  String adminRoleDone(String handle, String role) {
    return '@$handle est maintenant $role';
  }

  @override
  String adminSuspTitle(String handle) {
    return 'Suspendre @$handle ?';
  }

  @override
  String get adminSuspBody =>
      'L\'utilisateur ne pourra plus publier, commenter ni proposer de modifications. Ses contenus restent en ligne.';

  @override
  String get adminSuspReason => 'Motif de la suspension';

  @override
  String adminReactTitle(String handle) {
    return 'Réactiver @$handle ?';
  }

  @override
  String get adminReactBody =>
      'L\'utilisateur retrouvera l\'accès complet à son compte.';

  @override
  String get adminSuspSelf => 'Vous ne pouvez pas vous suspendre vous-même';

  @override
  String get adminSuspMod =>
      'Un modérateur ne peut pas suspendre un autre modérateur ou un admin';

  @override
  String get adminUserDetails => 'Détails de l\'utilisateur';

  @override
  String adminUserJoined(String date) {
    return 'Inscrit le $date';
  }

  @override
  String get adminUserPosts => 'Posts';

  @override
  String get adminUserSpots => 'Spots créés';

  @override
  String get adminUserLikes => 'J\'aime reçus';

  @override
  String get adminUserReportsAgainst => 'Signalements';

  @override
  String get adminUserHistory => 'Historique de modération';

  @override
  String get adminUserNoHistory => 'Aucune action de modération le concernant';

  @override
  String get adminUserNoPosts => 'Aucun post';

  @override
  String get adminUserRole => 'Rôle';

  @override
  String get adminUserSuggestions => 'Propositions envoyées';

  @override
  String adminUserSugStats(int p, int a, int rj) {
    return '$p en attente · $a approuvée(s) · $rj refusée(s)';
  }

  @override
  String get adminUserReportsList => 'Signalements le concernant';

  @override
  String get adminUserNoReports => 'Aucun signalement';

  @override
  String adminUserActionsDone(int n) {
    return 'Actions de modération effectuées : $n';
  }

  @override
  String adminUserSuspendedReason(String reason) {
    return 'Motif de la suspension : $reason';
  }

  @override
  String get adminAuditTitle => 'Journal d\'audit';

  @override
  String get adminAuditSubtitle =>
      'Qui a fait quoi et quand. Chaque action est ajoutée en temps réel.';

  @override
  String get adminAuditActorAll => 'Tous les auteurs';

  @override
  String get adminAuditKindAll => 'Toutes les actions';

  @override
  String get adminAuditKindSuggestions => 'Propositions';

  @override
  String get adminAuditKindReports => 'Signalements';

  @override
  String get adminAuditKindContent => 'Posts et commentaires';

  @override
  String get adminAuditKindSpots => 'Spots';

  @override
  String get adminAuditKindUsers => 'Utilisateurs';

  @override
  String get adminAuditKindSettings => 'Paramètres';

  @override
  String get adminAuditPeriodAll => 'Toute la période';

  @override
  String get adminAuditPeriodToday => 'Aujourd\'hui';

  @override
  String get adminAuditPeriodWeek => '7 derniers jours';

  @override
  String get adminAuditSearch => 'Rechercher dans le journal…';

  @override
  String get adminAuditExport => 'Copier en CSV';

  @override
  String adminAuditExported(int n) {
    return '$n entrée(s) copiée(s) au format CSV dans le presse-papiers';
  }

  @override
  String get adminAuditNew => 'Cette session';

  @override
  String adminAuditCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n entrées',
      one: '1 entrée',
      zero: '0 entrée',
    );
    return '$_temp0';
  }

  @override
  String get adminAuditEmpty => 'Aucune entrée ne correspond aux filtres';

  @override
  String adminLogApproveEdit(String actor, String target) {
    return '$actor a approuvé une modification de $target';
  }

  @override
  String adminLogRejectEdit(String actor, String target) {
    return '$actor a refusé une modification de $target';
  }

  @override
  String adminLogHidePost(String actor, String target) {
    return '$actor a masqué $target';
  }

  @override
  String adminLogUnhidePost(String actor, String target) {
    return '$actor a rendu visible $target';
  }

  @override
  String adminLogAutoHidePost(String actor, String target) {
    return '$actor : $target masqué automatiquement (seuil atteint)';
  }

  @override
  String adminLogDeletePost(String actor, String target) {
    return '$actor a supprimé $target';
  }

  @override
  String adminLogDeleteComment(String actor, String target) {
    return '$actor a supprimé $target';
  }

  @override
  String adminLogSuspendUser(String actor, String target) {
    return '$actor a suspendu $target';
  }

  @override
  String adminLogReactivateUser(String actor, String target) {
    return '$actor a réactivé $target';
  }

  @override
  String adminLogChangeRole(String actor, String target) {
    return '$actor a changé le rôle de $target';
  }

  @override
  String adminLogDismissReport(String actor, String target) {
    return '$actor a classé sans suite les signalements sur $target';
  }

  @override
  String adminLogResolveReport(String actor, String target) {
    return '$actor a résolu les signalements sur $target';
  }

  @override
  String adminLogMergeSpots(String actor, String target, String into) {
    return '$actor a fusionné $target dans « $into »';
  }

  @override
  String adminLogEditSpot(String actor, String target) {
    return '$actor a modifié $target';
  }

  @override
  String adminLogDeleteSpot(String actor, String target) {
    return '$actor a supprimé le spot $target';
  }

  @override
  String adminLogUpdateSettings(String actor) {
    return '$actor a mis à jour les paramètres de modération';
  }

  @override
  String adminLogUnknown(String actor, String action, String target) {
    return '$actor : $action sur $target';
  }

  @override
  String adminTgtPost(String handle) {
    return 'le post de @$handle';
  }

  @override
  String get adminTgtPostUnknown => 'un post supprimé';

  @override
  String get adminTgtComment => 'un commentaire';

  @override
  String adminTgtSpot(String name) {
    return '« $name »';
  }

  @override
  String adminTgtUser(String handle) {
    return '@$handle';
  }

  @override
  String adminMetaReason(String reason) {
    return 'Motif : $reason';
  }

  @override
  String adminMetaFields(String fields) {
    return 'Champs : $fields';
  }

  @override
  String adminMetaRole(String fromRole, String toRole) {
    return '$fromRole → $toRole';
  }

  @override
  String adminMetaPosts(int n) {
    return '$n post(s) déplacé(s)';
  }

  @override
  String adminMetaThreshold(int n) {
    return 'Seuil de masquage : $n';
  }

  @override
  String adminMetaCount(int n) {
    return '$n signalement(s)';
  }

  @override
  String get adminSetTitle => 'Paramètres de modération';

  @override
  String get adminSetSubtitle =>
      'Règles appliquées par l\'app et le back-office';

  @override
  String get adminSetReports => 'Signalements';

  @override
  String get adminSetThreshold => 'Seuil de masquage automatique';

  @override
  String get adminSetThresholdHelp =>
      'Signaleurs distincts avant qu\'un post soit masqué automatiquement (0 = désactivé, 20 maximum)';

  @override
  String get adminSetUnitReports => 'signaleurs';

  @override
  String get adminSetCancel => 'Annuler les changements';

  @override
  String get adminSetDefaults => 'Valeurs par défaut';

  @override
  String get adminSetSaved => 'Paramètres de modération enregistrés';

  @override
  String get adminSetDirty => 'Modifications non enregistrées';

  @override
  String get adminSetClean => 'Tout est enregistré';

  @override
  String adminSetErrRange(int min, int max) {
    return 'Valeur attendue : nombre entier entre $min et $max';
  }

  @override
  String get adminSetImpact => 'Impact des réglages';

  @override
  String adminSetImpactHide(int n) {
    return '$n post(s) visible(s) atteignent déjà ce seuil de signaleurs';
  }

  @override
  String get adminSetImpactNoneHide =>
      'Aucun post visible n\'atteint ce seuil de signalements';

  @override
  String get adminSetImpactOff =>
      'Masquage automatique désactivé : seuls les modérateurs masquent les posts';

  @override
  String adminSetImpactPending(int n) {
    return '$n proposition(s) en attente à traiter';
  }

  @override
  String get adminSetDefaultsApplied =>
      'Valeurs par défaut chargées : enregistrez pour les appliquer';

  @override
  String get adminSetReverted => 'Changements annulés';

  @override
  String adminSetCurrent(String v) {
    return 'Valeur enregistrée : $v';
  }

  @override
  String get adminSetAdminOnly =>
      'Seul un admin peut modifier les réglages de modération';

  @override
  String get adminSetRules => 'Règles de l\'app';

  @override
  String get adminSetRulesHint =>
      'Fixées dans l\'app et l\'API (lecture seule)';

  @override
  String get adminSetMaxItems => 'Médias max par post';

  @override
  String get adminSetMaxVideo => 'Durée max d\'une vidéo';

  @override
  String get adminSetMaxImageMb => 'Poids max d\'une photo';

  @override
  String get adminSetMaxVideoMb => 'Poids max d\'une vidéo';

  @override
  String get adminSetDupRadius => 'Rayon anti-doublon';

  @override
  String get adminSetDelay => 'Délai de modération';

  @override
  String get adminSetFarMerge => 'Avertissement de fusion lointaine';

  @override
  String adminSetValueItems(int n) {
    return '$n médias';
  }

  @override
  String adminSetValueSeconds(int n) {
    return '$n s';
  }

  @override
  String adminSetValueMb(int n) {
    return '$n Mo';
  }

  @override
  String adminSetValueMeters(int n) {
    return '$n m';
  }

  @override
  String adminSetValueHours(int n) {
    return '$n h';
  }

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
