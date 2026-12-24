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
}
