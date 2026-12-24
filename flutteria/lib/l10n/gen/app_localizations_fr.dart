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
}
