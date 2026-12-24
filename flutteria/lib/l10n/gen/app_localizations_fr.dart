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
}
