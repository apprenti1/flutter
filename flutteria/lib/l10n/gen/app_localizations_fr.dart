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
}
