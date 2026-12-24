import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('fr'),
    Locale('en'),
  ];

  /// No description provided for @coreAppName.
  ///
  /// In fr, this message translates to:
  /// **'SpotShare'**
  String get coreAppName;

  /// No description provided for @coreDistanceKm.
  ///
  /// In fr, this message translates to:
  /// **'à {distance} km'**
  String coreDistanceKm(String distance);

  /// No description provided for @coreDistanceM.
  ///
  /// In fr, this message translates to:
  /// **'à {distance} m'**
  String coreDistanceM(int distance);

  /// No description provided for @coreLikeCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{0 J\'aime} other{{formatted} J\'aime}}'**
  String coreLikeCount(int count, String formatted);

  /// No description provided for @coreRatingCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun avis} =1{1 avis} other{{formatted} avis}}'**
  String coreRatingCount(int count, String formatted);

  /// No description provided for @coreVideoBadge.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo'**
  String get coreVideoBadge;

  /// No description provided for @coreMute.
  ///
  /// In fr, this message translates to:
  /// **'Couper le son'**
  String get coreMute;

  /// No description provided for @coreUnmute.
  ///
  /// In fr, this message translates to:
  /// **'Activer le son'**
  String get coreUnmute;

  /// No description provided for @corePendingSync.
  ///
  /// In fr, this message translates to:
  /// **'En attente de synchro'**
  String get corePendingSync;

  /// No description provided for @coreHiddenByModeration.
  ///
  /// In fr, this message translates to:
  /// **'Masqué par la modération'**
  String get coreHiddenByModeration;

  /// No description provided for @coreSuspendedBanner.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte est suspendu : vous pouvez lire mais plus publier.'**
  String get coreSuspendedBanner;

  /// No description provided for @coreContentUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Contenu indisponible'**
  String get coreContentUnavailable;

  /// No description provided for @coreReportReasonSpam.
  ///
  /// In fr, this message translates to:
  /// **'Spam'**
  String get coreReportReasonSpam;

  /// No description provided for @coreReportReasonInappropriate.
  ///
  /// In fr, this message translates to:
  /// **'Contenu inapproprié'**
  String get coreReportReasonInappropriate;

  /// No description provided for @coreReportReasonWrongInfo.
  ///
  /// In fr, this message translates to:
  /// **'Informations erronées'**
  String get coreReportReasonWrongInfo;

  /// No description provided for @coreReportReasonDuplicate.
  ///
  /// In fr, this message translates to:
  /// **'Doublon'**
  String get coreReportReasonDuplicate;

  /// No description provided for @coreReportReasonOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get coreReportReasonOther;

  /// No description provided for @coreRoleUser.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur'**
  String get coreRoleUser;

  /// No description provided for @coreRoleModerator.
  ///
  /// In fr, this message translates to:
  /// **'Modérateur'**
  String get coreRoleModerator;

  /// No description provided for @coreRoleAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Admin'**
  String get coreRoleAdmin;

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navSearch.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get navSearch;

  /// No description provided for @navImmersive.
  ///
  /// In fr, this message translates to:
  /// **'Immersif'**
  String get navImmersive;

  /// No description provided for @navMap.
  ///
  /// In fr, this message translates to:
  /// **'Carte'**
  String get navMap;

  /// No description provided for @navMessages.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get navCreate;

  /// No description provided for @navProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @navSettings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get navSettings;

  /// No description provided for @navAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Back-office'**
  String get navAdmin;

  /// No description provided for @navBackToApp.
  ///
  /// In fr, this message translates to:
  /// **'Retour à l\'app'**
  String get navBackToApp;

  /// No description provided for @commonCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get commonConfirm;

  /// No description provided for @commonSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get commonSave;

  /// No description provided for @commonRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get commonRetry;

  /// No description provided for @commonSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get commonSend;

  /// No description provided for @commonNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get commonNext;

  /// No description provided for @commonBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get commonBack;

  /// No description provided for @commonClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get commonClose;

  /// No description provided for @commonDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get commonEdit;

  /// No description provided for @commonPublish.
  ///
  /// In fr, this message translates to:
  /// **'Publier'**
  String get commonPublish;

  /// No description provided for @commonShare.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get commonShare;

  /// No description provided for @commonLike.
  ///
  /// In fr, this message translates to:
  /// **'J\'aime'**
  String get commonLike;

  /// No description provided for @commonComment.
  ///
  /// In fr, this message translates to:
  /// **'Commenter'**
  String get commonComment;

  /// No description provided for @commonBookmark.
  ///
  /// In fr, this message translates to:
  /// **'Signet'**
  String get commonBookmark;

  /// No description provided for @commonRate.
  ///
  /// In fr, this message translates to:
  /// **'Noter'**
  String get commonRate;

  /// No description provided for @commonSeeAll.
  ///
  /// In fr, this message translates to:
  /// **'Voir tout'**
  String get commonSeeAll;

  /// No description provided for @commonSee.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get commonSee;

  /// No description provided for @commonLoading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get commonLoading;

  /// No description provided for @commonEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Rien à afficher pour le moment.'**
  String get commonEmpty;

  /// No description provided for @commonOk.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonYes.
  ///
  /// In fr, this message translates to:
  /// **'Oui'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In fr, this message translates to:
  /// **'Non'**
  String get commonNo;

  /// No description provided for @commonAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get commonAll;

  /// No description provided for @commonReport.
  ///
  /// In fr, this message translates to:
  /// **'Signaler'**
  String get commonReport;

  /// No description provided for @commonFollow.
  ///
  /// In fr, this message translates to:
  /// **'S\'abonner'**
  String get commonFollow;

  /// No description provided for @commonFollowing.
  ///
  /// In fr, this message translates to:
  /// **'Abonné'**
  String get commonFollowing;

  /// No description provided for @commonMessage.
  ///
  /// In fr, this message translates to:
  /// **'Message'**
  String get commonMessage;

  /// No description provided for @commonDirections.
  ///
  /// In fr, this message translates to:
  /// **'Itinéraire'**
  String get commonDirections;

  /// No description provided for @commonSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get commonSearchHint;

  /// No description provided for @commonTodoZone.
  ///
  /// In fr, this message translates to:
  /// **'Écran provisoire : zone {zone} à venir'**
  String commonTodoZone(String zone);

  /// No description provided for @authLoginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get authLoginTitle;

  /// No description provided for @authRegisterTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get authRegisterTitle;

  /// No description provided for @authTagline.
  ///
  /// In fr, this message translates to:
  /// **'Partagez vos meilleurs spots.'**
  String get authTagline;

  /// No description provided for @authEmail.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get authPassword;

  /// No description provided for @authConfirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get authConfirmPassword;

  /// No description provided for @authDisplayName.
  ///
  /// In fr, this message translates to:
  /// **'Nom affiché'**
  String get authDisplayName;

  /// No description provided for @authLoginButton.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get authLoginButton;

  /// No description provided for @authRegisterButton.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire'**
  String get authRegisterButton;

  /// No description provided for @authNoAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ?'**
  String get authNoAccount;

  /// No description provided for @authHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ?'**
  String get authHaveAccount;

  /// No description provided for @authGoRegister.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get authGoRegister;

  /// No description provided for @authGoLogin.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get authGoLogin;

  /// No description provided for @authLogout.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get authLogout;

  /// No description provided for @authLogoutConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter ?'**
  String get authLogoutConfirmTitle;

  /// No description provided for @authLogoutConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous devrez saisir à nouveau votre e-mail et votre mot de passe.'**
  String get authLogoutConfirmBody;

  /// No description provided for @authErrorRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ est obligatoire'**
  String get authErrorRequired;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail invalide'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorPasswordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'6 caractères minimum'**
  String get authErrorPasswordTooShort;

  /// No description provided for @authErrorPasswordsDoNotMatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas'**
  String get authErrorPasswordsDoNotMatch;

  /// No description provided for @authErrorDisplayNameTooLong.
  ///
  /// In fr, this message translates to:
  /// **'50 caractères maximum'**
  String get authErrorDisplayNameTooLong;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'E-mail ou mot de passe incorrect'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmailAlreadyInUse.
  ///
  /// In fr, this message translates to:
  /// **'Cette adresse e-mail est déjà utilisée'**
  String get authErrorEmailAlreadyInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe trop faible'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives, réessayez plus tard'**
  String get authErrorTooManyRequests;

  /// No description provided for @errorNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion. Vérifiez votre réseau.'**
  String get errorNetwork;

  /// No description provided for @errorUnauthorized.
  ///
  /// In fr, this message translates to:
  /// **'Session expirée, reconnectez-vous.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In fr, this message translates to:
  /// **'Action non autorisée.'**
  String get errorForbidden;

  /// No description provided for @errorSuspended.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte est suspendu'**
  String get errorSuspended;

  /// No description provided for @errorNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Introuvable.'**
  String get errorNotFound;

  /// No description provided for @errorValidation.
  ///
  /// In fr, this message translates to:
  /// **'Données invalides : {message}'**
  String errorValidation(String message);

  /// No description provided for @errorConflict.
  ///
  /// In fr, this message translates to:
  /// **'Conflit : {message}'**
  String errorConflict(String message);

  /// No description provided for @errorServer.
  ///
  /// In fr, this message translates to:
  /// **'Erreur du serveur ({code}).'**
  String errorServer(int code);

  /// No description provided for @errorFileTooLarge.
  ///
  /// In fr, this message translates to:
  /// **'Fichier trop lourd'**
  String get errorFileTooLarge;

  /// No description provided for @errorUnsupportedFormat.
  ///
  /// In fr, this message translates to:
  /// **'Format non supporté'**
  String get errorUnsupportedFormat;

  /// No description provided for @errorVideoTooLong.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo trop longue (60 s maximum)'**
  String get errorVideoTooLong;

  /// No description provided for @errorTooManyMedia.
  ///
  /// In fr, this message translates to:
  /// **'10 médias maximum'**
  String get errorTooManyMedia;

  /// No description provided for @errorUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur inattendue est survenue.'**
  String get errorUnknown;

  /// No description provided for @timeNow.
  ///
  /// In fr, this message translates to:
  /// **'à l\'instant'**
  String get timeNow;

  /// No description provided for @timeMinutes.
  ///
  /// In fr, this message translates to:
  /// **'il y a {n} min'**
  String timeMinutes(int n);

  /// No description provided for @timeHours.
  ///
  /// In fr, this message translates to:
  /// **'il y a {n} h'**
  String timeHours(int n);

  /// No description provided for @timeDays.
  ///
  /// In fr, this message translates to:
  /// **'il y a {n} j'**
  String timeDays(int n);

  /// No description provided for @timeWeeks.
  ///
  /// In fr, this message translates to:
  /// **'il y a {n} sem.'**
  String timeWeeks(int n);

  /// No description provided for @categoryCafe.
  ///
  /// In fr, this message translates to:
  /// **'Café'**
  String get categoryCafe;

  /// No description provided for @categoryViewpoint.
  ///
  /// In fr, this message translates to:
  /// **'Point de vue'**
  String get categoryViewpoint;

  /// No description provided for @categoryStreetArt.
  ///
  /// In fr, this message translates to:
  /// **'Street art'**
  String get categoryStreetArt;

  /// No description provided for @categoryRestaurant.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant'**
  String get categoryRestaurant;

  /// No description provided for @categoryPark.
  ///
  /// In fr, this message translates to:
  /// **'Parc'**
  String get categoryPark;

  /// No description provided for @categoryOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get categoryOther;

  /// No description provided for @offlineBanner.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne — vos publications seront envoyées au retour du réseau'**
  String get offlineBanner;

  /// No description provided for @offlinePending.
  ///
  /// In fr, this message translates to:
  /// **'{n} en attente'**
  String offlinePending(int n);

  /// No description provided for @errorFieldTooShort.
  ///
  /// In fr, this message translates to:
  /// **'{min} caractères minimum'**
  String errorFieldTooShort(int min);

  /// No description provided for @errorFieldTooLong.
  ///
  /// In fr, this message translates to:
  /// **'{max} caractères maximum'**
  String errorFieldTooLong(int max);

  /// No description provided for @errorInvalidHandle.
  ///
  /// In fr, this message translates to:
  /// **'3 à 30 caractères : lettres minuscules, chiffres, . et _'**
  String get errorInvalidHandle;

  /// No description provided for @errorTooManyTags.
  ///
  /// In fr, this message translates to:
  /// **'{max} tags maximum'**
  String errorTooManyTags(int max);

  /// No description provided for @errorTagTooLong.
  ///
  /// In fr, this message translates to:
  /// **'{max} caractères maximum par tag'**
  String errorTagTooLong(int max);

  /// No description provided for @errorInvalidLocation.
  ///
  /// In fr, this message translates to:
  /// **'Position invalide'**
  String get errorInvalidLocation;

  /// No description provided for @authGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get authGoogle;

  /// No description provided for @authOr.
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get authOr;

  /// No description provided for @authErrorCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Connexion annulée'**
  String get authErrorCancelled;

  /// No description provided for @feedYourPost.
  ///
  /// In fr, this message translates to:
  /// **'Publier'**
  String get feedYourPost;

  /// No description provided for @feedCategories.
  ///
  /// In fr, this message translates to:
  /// **'Catégories'**
  String get feedCategories;

  /// No description provided for @feedFilterLabel.
  ///
  /// In fr, this message translates to:
  /// **'Filtrer : {category}'**
  String feedFilterLabel(String category);

  /// No description provided for @feedCaughtUp.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes à jour'**
  String get feedCaughtUp;

  /// No description provided for @feedCaughtUpHint.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez vu tous les posts récents.'**
  String get feedCaughtUpHint;

  /// No description provided for @feedEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun post ici'**
  String get feedEmpty;

  /// No description provided for @feedEmptyHint.
  ///
  /// In fr, this message translates to:
  /// **'Essayez une autre catégorie.'**
  String get feedEmptyHint;

  /// No description provided for @feedClearFilter.
  ///
  /// In fr, this message translates to:
  /// **'Voir tous les posts'**
  String get feedClearFilter;

  /// No description provided for @feedMore.
  ///
  /// In fr, this message translates to:
  /// **'plus'**
  String get feedMore;

  /// No description provided for @feedMoreOptions.
  ///
  /// In fr, this message translates to:
  /// **'Plus d\'options'**
  String get feedMoreOptions;

  /// No description provided for @feedViewOneComment.
  ///
  /// In fr, this message translates to:
  /// **'Voir le commentaire'**
  String get feedViewOneComment;

  /// No description provided for @feedViewAllComments.
  ///
  /// In fr, this message translates to:
  /// **'Voir les {count} commentaires'**
  String feedViewAllComments(String count);

  /// No description provided for @feedTapToRate.
  ///
  /// In fr, this message translates to:
  /// **'Touchez une étoile pour noter ce spot'**
  String get feedTapToRate;

  /// No description provided for @feedYouRated.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez donné {value}/5 · touchez pour modifier'**
  String feedYouRated(int value);

  /// No description provided for @feedRated.
  ///
  /// In fr, this message translates to:
  /// **'Merci ! Vous avez donné {value}/5'**
  String feedRated(int value);

  /// No description provided for @feedRateStars.
  ///
  /// In fr, this message translates to:
  /// **'{value} étoile(s)'**
  String feedRateStars(int value);

  /// No description provided for @feedYourRating.
  ///
  /// In fr, this message translates to:
  /// **'Votre note'**
  String get feedYourRating;

  /// No description provided for @feedUnlike.
  ///
  /// In fr, this message translates to:
  /// **'Je n\'aime plus'**
  String get feedUnlike;

  /// No description provided for @feedSaveSpot.
  ///
  /// In fr, this message translates to:
  /// **'Mettre un signet sur le spot'**
  String get feedSaveSpot;

  /// No description provided for @feedUnsaveSpot.
  ///
  /// In fr, this message translates to:
  /// **'Retirer le signet du spot'**
  String get feedUnsaveSpot;

  /// No description provided for @feedSaved.
  ///
  /// In fr, this message translates to:
  /// **'Signet ajouté : {spot}'**
  String feedSaved(String spot);

  /// No description provided for @feedUnsaved.
  ///
  /// In fr, this message translates to:
  /// **'Signet retiré : {spot}'**
  String feedUnsaved(String spot);

  /// No description provided for @feedLinkCopied.
  ///
  /// In fr, this message translates to:
  /// **'Lien copié'**
  String get feedLinkCopied;

  /// No description provided for @feedSuggestedSpots.
  ///
  /// In fr, this message translates to:
  /// **'Spots populaires près de vous'**
  String get feedSuggestedSpots;

  /// No description provided for @feedSuggestedPeople.
  ///
  /// In fr, this message translates to:
  /// **'Suggestions pour vous'**
  String get feedSuggestedPeople;

  /// No description provided for @feedViewProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get feedViewProfile;

  /// No description provided for @feedLanguageLine.
  ///
  /// In fr, this message translates to:
  /// **'Langue · Français'**
  String get feedLanguageLine;

  /// No description provided for @feedCopyright.
  ///
  /// In fr, this message translates to:
  /// **'© 2026 SPOTSHARE · PROJET ÉTUDIANT'**
  String get feedCopyright;

  /// No description provided for @feedFollowed.
  ///
  /// In fr, this message translates to:
  /// **'Vous suivez maintenant {user}'**
  String feedFollowed(String user);

  /// No description provided for @feedUnfollowed.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne suivez plus {user}'**
  String feedUnfollowed(String user);

  /// No description provided for @feedReportTitlePost.
  ///
  /// In fr, this message translates to:
  /// **'Signaler ce post'**
  String get feedReportTitlePost;

  /// No description provided for @feedReportTitleComment.
  ///
  /// In fr, this message translates to:
  /// **'Signaler ce commentaire'**
  String get feedReportTitleComment;

  /// No description provided for @feedReportTitleSpot.
  ///
  /// In fr, this message translates to:
  /// **'Signaler ce spot'**
  String get feedReportTitleSpot;

  /// No description provided for @feedReportTitleUser.
  ///
  /// In fr, this message translates to:
  /// **'Signaler cet utilisateur'**
  String get feedReportTitleUser;

  /// No description provided for @feedReportHint.
  ///
  /// In fr, this message translates to:
  /// **'Votre signalement est anonyme. Un modérateur l\'examinera.'**
  String get feedReportHint;

  /// No description provided for @feedReportReasonSpam.
  ///
  /// In fr, this message translates to:
  /// **'Spam ou publicité'**
  String get feedReportReasonSpam;

  /// No description provided for @feedReportReasonInappropriate.
  ///
  /// In fr, this message translates to:
  /// **'Contenu inapproprié'**
  String get feedReportReasonInappropriate;

  /// No description provided for @feedReportReasonWrongInfo.
  ///
  /// In fr, this message translates to:
  /// **'Informations erronées'**
  String get feedReportReasonWrongInfo;

  /// No description provided for @feedReportReasonDuplicate.
  ///
  /// In fr, this message translates to:
  /// **'Doublon d\'un autre spot'**
  String get feedReportReasonDuplicate;

  /// No description provided for @feedReportReasonOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get feedReportReasonOther;

  /// No description provided for @feedReportDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détails (facultatif)'**
  String get feedReportDetails;

  /// No description provided for @feedReportDetailsHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez des précisions…'**
  String get feedReportDetailsHint;

  /// No description provided for @feedReportSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le signalement'**
  String get feedReportSend;

  /// No description provided for @feedReportSent.
  ///
  /// In fr, this message translates to:
  /// **'Merci, votre signalement a été envoyé aux modérateurs'**
  String get feedReportSent;

  /// No description provided for @feedReportAutoHidden.
  ///
  /// In fr, this message translates to:
  /// **'Merci : ce post est masqué en attendant les modérateurs'**
  String get feedReportAutoHidden;

  /// No description provided for @postTitle.
  ///
  /// In fr, this message translates to:
  /// **'Publication'**
  String get postTitle;

  /// No description provided for @postUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Publication indisponible'**
  String get postUnavailable;

  /// No description provided for @postUnavailableHint.
  ///
  /// In fr, this message translates to:
  /// **'Elle a été supprimée ou masquée par la modération.'**
  String get postUnavailableHint;

  /// No description provided for @postCommentsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commentaires ({count})'**
  String postCommentsTitle(String count);

  /// No description provided for @postSeeSpot.
  ///
  /// In fr, this message translates to:
  /// **'Voir le spot'**
  String get postSeeSpot;

  /// No description provided for @postPostsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 post} other{{count} posts}}'**
  String postPostsCount(int count);

  /// No description provided for @postMediaOf.
  ///
  /// In fr, this message translates to:
  /// **'Média {index} sur {count}'**
  String postMediaOf(int index, int count);

  /// No description provided for @postPrevious.
  ///
  /// In fr, this message translates to:
  /// **'Post précédent'**
  String get postPrevious;

  /// No description provided for @postNext.
  ///
  /// In fr, this message translates to:
  /// **'Post suivant'**
  String get postNext;

  /// No description provided for @postLightboxHint.
  ///
  /// In fr, this message translates to:
  /// **'Pincez ou touchez deux fois pour zoomer · balayez pour changer de média'**
  String get postLightboxHint;

  /// No description provided for @postMenuSeeSpot.
  ///
  /// In fr, this message translates to:
  /// **'Voir le spot'**
  String get postMenuSeeSpot;

  /// No description provided for @postMenuOpenPost.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le post'**
  String get postMenuOpenPost;

  /// No description provided for @postMenuProfile.
  ///
  /// In fr, this message translates to:
  /// **'Voir le profil de {user}'**
  String postMenuProfile(String user);

  /// No description provided for @postMenuShare.
  ///
  /// In fr, this message translates to:
  /// **'Partager…'**
  String get postMenuShare;

  /// No description provided for @postMenuShowOnMap.
  ///
  /// In fr, this message translates to:
  /// **'Voir sur la carte'**
  String get postMenuShowOnMap;

  /// No description provided for @postMenuReport.
  ///
  /// In fr, this message translates to:
  /// **'Signaler le post'**
  String get postMenuReport;

  /// No description provided for @postMenuDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le post'**
  String get postMenuDelete;

  /// No description provided for @postMenuEditCaption.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la légende'**
  String get postMenuEditCaption;

  /// No description provided for @postCaptionHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez une légende…'**
  String get postCaptionHint;

  /// No description provided for @postCaptionUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Légende mise à jour'**
  String get postCaptionUpdated;

  /// No description provided for @postDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce post ?'**
  String get postDeleteTitle;

  /// No description provided for @postDeleteBody.
  ///
  /// In fr, this message translates to:
  /// **'Il disparaîtra du spot et de votre profil.'**
  String get postDeleteBody;

  /// No description provided for @postDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Post supprimé'**
  String get postDeleted;

  /// No description provided for @commentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commentaires'**
  String get commentTitle;

  /// No description provided for @commentAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un commentaire…'**
  String get commentAdd;

  /// No description provided for @commentNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucun commentaire pour l\'instant. Lancez la conversation !'**
  String get commentNone;

  /// No description provided for @commentReply.
  ///
  /// In fr, this message translates to:
  /// **'Répondre'**
  String get commentReply;

  /// No description provided for @commentDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get commentDelete;

  /// No description provided for @commentDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce commentaire ?'**
  String get commentDeleteTitle;

  /// No description provided for @commentDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Commentaire supprimé'**
  String get commentDeleted;

  /// No description provided for @commentLike.
  ///
  /// In fr, this message translates to:
  /// **'Aimer le commentaire'**
  String get commentLike;

  /// No description provided for @shareTitle.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get shareTitle;

  /// No description provided for @shareSendTo.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer dans une conversation'**
  String get shareSendTo;

  /// No description provided for @shareCopyLink.
  ///
  /// In fr, this message translates to:
  /// **'Copier le lien'**
  String get shareCopyLink;

  /// No description provided for @shareWhatsapp.
  ///
  /// In fr, this message translates to:
  /// **'WhatsApp'**
  String get shareWhatsapp;

  /// No description provided for @shareEmail.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get shareEmail;

  /// No description provided for @shareMore.
  ///
  /// In fr, this message translates to:
  /// **'Plus…'**
  String get shareMore;

  /// No description provided for @shareSent.
  ///
  /// In fr, this message translates to:
  /// **'Envoyé ✓'**
  String get shareSent;

  /// No description provided for @shareSentTo.
  ///
  /// In fr, this message translates to:
  /// **'Envoyé à {name}'**
  String shareSentTo(String name);

  /// No description provided for @shareView.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get shareView;

  /// No description provided for @shareNoTargets.
  ///
  /// In fr, this message translates to:
  /// **'Aucune conversation pour l\'instant'**
  String get shareNoTargets;

  /// No description provided for @shareGroup.
  ///
  /// In fr, this message translates to:
  /// **'Groupe'**
  String get shareGroup;

  /// No description provided for @immersiveSound.
  ///
  /// In fr, this message translates to:
  /// **'Son des vidéos'**
  String get immersiveSound;

  /// No description provided for @immersiveCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer un post'**
  String get immersiveCreate;

  /// No description provided for @immersiveBookmark.
  ///
  /// In fr, this message translates to:
  /// **'Signet'**
  String get immersiveBookmark;

  /// No description provided for @immersiveSpot.
  ///
  /// In fr, this message translates to:
  /// **'Spot'**
  String get immersiveSpot;

  /// No description provided for @immersiveEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun post à afficher pour le moment'**
  String get immersiveEmpty;

  /// No description provided for @mapAroundPin.
  ///
  /// In fr, this message translates to:
  /// **'Autour du signet'**
  String get mapAroundPin;

  /// No description provided for @mapCategory.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get mapCategory;

  /// No description provided for @mapCount.
  ///
  /// In fr, this message translates to:
  /// **'{spots} spot(s) · {posts} post(s)'**
  String mapCount(int spots, int posts);

  /// No description provided for @mapDesktopHint.
  ///
  /// In fr, this message translates to:
  /// **'Clic droit ou appui long sur la carte pour poser le signet.'**
  String get mapDesktopHint;

  /// No description provided for @mapDropPin.
  ///
  /// In fr, this message translates to:
  /// **'Poser un signet'**
  String get mapDropPin;

  /// No description provided for @mapLongPressHint.
  ///
  /// In fr, this message translates to:
  /// **'Appui long sur la carte pour poser un signet'**
  String get mapLongPressHint;

  /// No description provided for @mapNearMe.
  ///
  /// In fr, this message translates to:
  /// **'Autour de moi'**
  String get mapNearMe;

  /// No description provided for @mapNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucun spot dans ce rayon.'**
  String get mapNone;

  /// No description provided for @mapPinAt.
  ///
  /// In fr, this message translates to:
  /// **'Point {lat}, {lng}'**
  String mapPinAt(String lat, String lng);

  /// No description provided for @mapPinAtMe.
  ///
  /// In fr, this message translates to:
  /// **'Autour de ma position'**
  String get mapPinAtMe;

  /// No description provided for @mapPinLabel.
  ///
  /// In fr, this message translates to:
  /// **'Signet'**
  String get mapPinLabel;

  /// No description provided for @mapPlacingHint.
  ///
  /// In fr, this message translates to:
  /// **'Cliquez sur la carte pour poser le signet.'**
  String get mapPlacingHint;

  /// No description provided for @mapRadius.
  ///
  /// In fr, this message translates to:
  /// **'Rayon'**
  String get mapRadius;

  /// No description provided for @mapRadiusRange.
  ///
  /// In fr, this message translates to:
  /// **'100 m – 10 km'**
  String get mapRadiusRange;

  /// No description provided for @mapRadiusValue.
  ///
  /// In fr, this message translates to:
  /// **'Rayon : {radius}'**
  String mapRadiusValue(String radius);

  /// No description provided for @mapSeeSpot.
  ///
  /// In fr, this message translates to:
  /// **'Voir le spot'**
  String get mapSeeSpot;

  /// No description provided for @mapTabPosts.
  ///
  /// In fr, this message translates to:
  /// **'Posts ({count})'**
  String mapTabPosts(int count);

  /// No description provided for @mapTabSpots.
  ///
  /// In fr, this message translates to:
  /// **'Spots ({count})'**
  String mapTabSpots(int count);

  /// No description provided for @mapToggleList.
  ///
  /// In fr, this message translates to:
  /// **'Afficher ou masquer la liste'**
  String get mapToggleList;

  /// No description provided for @ratingTapToRate.
  ///
  /// In fr, this message translates to:
  /// **'Touchez une étoile pour noter ce spot'**
  String get ratingTapToRate;

  /// No description provided for @ratingThanks.
  ///
  /// In fr, this message translates to:
  /// **'Merci ! Vous avez donné {value}/5'**
  String ratingThanks(int value);

  /// No description provided for @ratingYouGave.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez donné {value}/5 · touchez pour modifier'**
  String ratingYouGave(int value);

  /// No description provided for @ratingYours.
  ///
  /// In fr, this message translates to:
  /// **'Votre note'**
  String get ratingYours;

  /// No description provided for @spotAbout.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get spotAbout;

  /// No description provided for @spotAddedBy.
  ///
  /// In fr, this message translates to:
  /// **'Ajouté par'**
  String get spotAddedBy;

  /// No description provided for @spotAllPosts.
  ///
  /// In fr, this message translates to:
  /// **'Tous les posts ({count})'**
  String spotAllPosts(int count);

  /// No description provided for @spotCoordinates.
  ///
  /// In fr, this message translates to:
  /// **'Coordonnées : {lat}, {lng}'**
  String spotCoordinates(String lat, String lng);

  /// No description provided for @spotCreatedBy.
  ///
  /// In fr, this message translates to:
  /// **'Spot créé par'**
  String get spotCreatedBy;

  /// No description provided for @spotDirectionsUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir l\'itinéraire'**
  String get spotDirectionsUnavailable;

  /// No description provided for @spotEditDirectAuthor.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez créé ce spot : vos modifications s\'appliquent immédiatement.'**
  String get spotEditDirectAuthor;

  /// No description provided for @spotEditDirectMod.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes modérateur : vos modifications s\'appliquent directement.'**
  String get spotEditDirectMod;

  /// No description provided for @spotEditDirectModLong.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes modérateur : vos modifications s\'appliquent immédiatement et sont inscrites au journal d\'audit.'**
  String get spotEditDirectModLong;

  /// No description provided for @spotEditMovePin.
  ///
  /// In fr, this message translates to:
  /// **'Touchez la carte pour déplacer le repère.'**
  String get spotEditMovePin;

  /// No description provided for @spotEditResetLocation.
  ///
  /// In fr, this message translates to:
  /// **'Remettre la position d\'origine'**
  String get spotEditResetLocation;

  /// No description provided for @spotLinkCopied.
  ///
  /// In fr, this message translates to:
  /// **'Lien copié'**
  String get spotLinkCopied;

  /// No description provided for @spotMergedNotice.
  ///
  /// In fr, this message translates to:
  /// **'Ce spot a été fusionné avec un autre : redirection…'**
  String get spotMergedNotice;

  /// No description provided for @spotNoPosts.
  ///
  /// In fr, this message translates to:
  /// **'Aucun post pour l\'instant'**
  String get spotNoPosts;

  /// No description provided for @spotNoPostsHint.
  ///
  /// In fr, this message translates to:
  /// **'Soyez le premier à publier ici.'**
  String get spotNoPostsHint;

  /// No description provided for @spotNoReviews.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore d\'avis'**
  String get spotNoReviews;

  /// No description provided for @spotNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Ce spot n\'existe pas ou a été supprimé.'**
  String get spotNotFound;

  /// No description provided for @spotPostsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} post(s)'**
  String spotPostsCount(int count);

  /// No description provided for @spotPostsOfSpot.
  ///
  /// In fr, this message translates to:
  /// **'POSTS DE CE SPOT · {count}'**
  String spotPostsOfSpot(int count);

  /// No description provided for @spotPropose.
  ///
  /// In fr, this message translates to:
  /// **'Proposer une modification'**
  String get spotPropose;

  /// No description provided for @spotProposeHint.
  ///
  /// In fr, this message translates to:
  /// **'Ce spot ne vous appartient pas : votre proposition sera validée ou refusée par un modérateur.'**
  String get spotProposeHint;

  /// No description provided for @spotPublishHere.
  ///
  /// In fr, this message translates to:
  /// **'Publier ici'**
  String get spotPublishHere;

  /// No description provided for @spotRatingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notes et avis'**
  String get spotRatingsTitle;

  /// No description provided for @spotReportDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détails (facultatif)'**
  String get spotReportDetails;

  /// No description provided for @spotReportDetailsHint.
  ///
  /// In fr, this message translates to:
  /// **'Aidez les modérateurs à comprendre le problème…'**
  String get spotReportDetailsHint;

  /// No description provided for @spotReportDuplicate.
  ///
  /// In fr, this message translates to:
  /// **'Doublon d\'un autre spot'**
  String get spotReportDuplicate;

  /// No description provided for @spotReportQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi signalez-vous ce contenu ?'**
  String get spotReportQuestion;

  /// No description provided for @spotReportSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le signalement'**
  String get spotReportSend;

  /// No description provided for @spotReportSpam.
  ///
  /// In fr, this message translates to:
  /// **'Spam ou publicité'**
  String get spotReportSpam;

  /// No description provided for @spotReportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Signaler ce spot'**
  String get spotReportTitle;

  /// No description provided for @spotReportedToast.
  ///
  /// In fr, this message translates to:
  /// **'Merci, votre signalement a été envoyé'**
  String get spotReportedToast;

  /// No description provided for @spotSaved.
  ///
  /// In fr, this message translates to:
  /// **'Enregistré'**
  String get spotSaved;

  /// No description provided for @spotSavedToast.
  ///
  /// In fr, this message translates to:
  /// **'Spot ajouté à vos signets'**
  String get spotSavedToast;

  /// No description provided for @spotSeeOnMap.
  ///
  /// In fr, this message translates to:
  /// **'Voir sur la carte'**
  String get spotSeeOnMap;

  /// No description provided for @spotUnsavedToast.
  ///
  /// In fr, this message translates to:
  /// **'Spot retiré de vos signets'**
  String get spotUnsavedToast;

  /// No description provided for @spotVideosCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} vidéo(s)'**
  String spotVideosCount(int count);

  /// No description provided for @suggestionDiffTitle.
  ///
  /// In fr, this message translates to:
  /// **'{count} modification(s)'**
  String suggestionDiffTitle(int count);

  /// No description provided for @suggestionEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le spot'**
  String get suggestionEditTitle;

  /// No description provided for @suggestionFieldAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get suggestionFieldAddress;

  /// No description provided for @suggestionFieldCategory.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get suggestionFieldCategory;

  /// No description provided for @suggestionFieldDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get suggestionFieldDescription;

  /// No description provided for @suggestionFieldLocation.
  ///
  /// In fr, this message translates to:
  /// **'Position'**
  String get suggestionFieldLocation;

  /// No description provided for @suggestionFieldTags.
  ///
  /// In fr, this message translates to:
  /// **'Tags'**
  String get suggestionFieldTags;

  /// No description provided for @suggestionFieldTagsHint.
  ///
  /// In fr, this message translates to:
  /// **'Tags (séparés par des virgules)'**
  String get suggestionFieldTagsHint;

  /// No description provided for @suggestionFieldTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nom du spot'**
  String get suggestionFieldTitle;

  /// No description provided for @suggestionFixErrors.
  ///
  /// In fr, this message translates to:
  /// **'Corrigez les champs en rouge.'**
  String get suggestionFixErrors;

  /// No description provided for @suggestionNoChange.
  ///
  /// In fr, this message translates to:
  /// **'Aucune modification pour l\'instant.'**
  String get suggestionNoChange;

  /// No description provided for @suggestionNoChangeHint.
  ///
  /// In fr, this message translates to:
  /// **'Modifiez au moins un champ.'**
  String get suggestionNoChangeHint;

  /// No description provided for @suggestionProposeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Proposer une modification'**
  String get suggestionProposeTitle;

  /// No description provided for @suggestionReadyDirect.
  ///
  /// In fr, this message translates to:
  /// **'Prêt à enregistrer'**
  String get suggestionReadyDirect;

  /// No description provided for @suggestionReadyPropose.
  ///
  /// In fr, this message translates to:
  /// **'Prêt à envoyer pour validation'**
  String get suggestionReadyPropose;

  /// No description provided for @suggestionReason.
  ///
  /// In fr, this message translates to:
  /// **'Raison de la modification'**
  String get suggestionReason;

  /// No description provided for @suggestionReasonHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : l\'entrée est dans la cour'**
  String get suggestionReasonHint;

  /// No description provided for @suggestionSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer les modifications'**
  String get suggestionSave;

  /// No description provided for @suggestionSavedToast.
  ///
  /// In fr, this message translates to:
  /// **'Spot mis à jour'**
  String get suggestionSavedToast;

  /// No description provided for @suggestionSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la proposition'**
  String get suggestionSend;

  /// No description provided for @suggestionSentToast.
  ///
  /// In fr, this message translates to:
  /// **'Proposition envoyée aux modérateurs'**
  String get suggestionSentToast;

  /// No description provided for @createTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau post'**
  String get createTitle;

  /// No description provided for @createStepOf.
  ///
  /// In fr, this message translates to:
  /// **'Étape {n}/4'**
  String createStepOf(int n);

  /// No description provided for @createStepMedia.
  ///
  /// In fr, this message translates to:
  /// **'Médias'**
  String get createStepMedia;

  /// No description provided for @createStepAnnotate.
  ///
  /// In fr, this message translates to:
  /// **'Annoter'**
  String get createStepAnnotate;

  /// No description provided for @createStepSpot.
  ///
  /// In fr, this message translates to:
  /// **'Choisir le spot'**
  String get createStepSpot;

  /// No description provided for @createStepCaption.
  ///
  /// In fr, this message translates to:
  /// **'Légende'**
  String get createStepCaption;

  /// No description provided for @createAddMedia.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez photos et vidéos'**
  String get createAddMedia;

  /// No description provided for @createAddMediaHint.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'à {n} médias · vidéos de {s} s maximum'**
  String createAddMediaHint(int n, int s);

  /// No description provided for @createPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get createPhoto;

  /// No description provided for @createVideo.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo'**
  String get createVideo;

  /// No description provided for @createGallery.
  ///
  /// In fr, this message translates to:
  /// **'Galerie'**
  String get createGallery;

  /// No description provided for @createOrderHint.
  ///
  /// In fr, this message translates to:
  /// **'Ordre : déplacez le média sélectionné ou faites glisser'**
  String get createOrderHint;

  /// No description provided for @createMoveLeft.
  ///
  /// In fr, this message translates to:
  /// **'Déplacer vers la gauche'**
  String get createMoveLeft;

  /// No description provided for @createMoveRight.
  ///
  /// In fr, this message translates to:
  /// **'Déplacer vers la droite'**
  String get createMoveRight;

  /// No description provided for @createRemoveMedia.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ce média'**
  String get createRemoveMedia;

  /// No description provided for @createMediaN.
  ///
  /// In fr, this message translates to:
  /// **'Média {n}'**
  String createMediaN(int n);

  /// No description provided for @createCheckingVideo.
  ///
  /// In fr, this message translates to:
  /// **'Lecture de la vidéo…'**
  String get createCheckingVideo;

  /// No description provided for @createErrorMaxMedia.
  ///
  /// In fr, this message translates to:
  /// **'{n} médias maximum.'**
  String createErrorMaxMedia(int n);

  /// No description provided for @createErrorVideoLong.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo trop longue ({d}) : {max} s maximum. Coupez-la puis réessayez.'**
  String createErrorVideoLong(String d, int max);

  /// No description provided for @createErrorImageBig.
  ///
  /// In fr, this message translates to:
  /// **'Photo trop lourde : {n} Mo maximum.'**
  String createErrorImageBig(int n);

  /// No description provided for @createErrorVideoBig.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo trop lourde : {n} Mo maximum.'**
  String createErrorVideoBig(int n);

  /// No description provided for @createErrorVideoUnreadable.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de lire cette vidéo {f}.'**
  String createErrorVideoUnreadable(String f);

  /// No description provided for @createErrorPick.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir la caméra ou la galerie.'**
  String get createErrorPick;

  /// No description provided for @createAnnotateHint.
  ///
  /// In fr, this message translates to:
  /// **'Dessinez sur la photo avec le doigt ou la souris'**
  String get createAnnotateHint;

  /// No description provided for @createVideoNoAnnot.
  ///
  /// In fr, this message translates to:
  /// **'Les vidéos ne s\'annotent pas : aperçu seulement.'**
  String get createVideoNoAnnot;

  /// No description provided for @createBrushColor.
  ///
  /// In fr, this message translates to:
  /// **'Couleur du pinceau'**
  String get createBrushColor;

  /// No description provided for @createBrushSize.
  ///
  /// In fr, this message translates to:
  /// **'Taille'**
  String get createBrushSize;

  /// No description provided for @createUndo.
  ///
  /// In fr, this message translates to:
  /// **'Annuler le dernier trait'**
  String get createUndo;

  /// No description provided for @createClear.
  ///
  /// In fr, this message translates to:
  /// **'Tout effacer'**
  String get createClear;

  /// No description provided for @createWhichMedia.
  ///
  /// In fr, this message translates to:
  /// **'Média à annoter'**
  String get createWhichMedia;

  /// No description provided for @createColorRed.
  ///
  /// In fr, this message translates to:
  /// **'Rouge'**
  String get createColorRed;

  /// No description provided for @createColorYellow.
  ///
  /// In fr, this message translates to:
  /// **'Jaune'**
  String get createColorYellow;

  /// No description provided for @createColorTheme.
  ///
  /// In fr, this message translates to:
  /// **'Couleur du thème'**
  String get createColorTheme;

  /// No description provided for @createColorInk.
  ///
  /// In fr, this message translates to:
  /// **'Encre'**
  String get createColorInk;

  /// No description provided for @createColorWhite.
  ///
  /// In fr, this message translates to:
  /// **'Blanc'**
  String get createColorWhite;

  /// No description provided for @createOfflineNote.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes hors ligne : le post sera mis en file d\'attente et envoyé au retour du réseau.'**
  String get createOfflineNote;

  /// No description provided for @createSearchSpot.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un spot par nom'**
  String get createSearchSpot;

  /// No description provided for @createNewSpot.
  ///
  /// In fr, this message translates to:
  /// **'Créer un nouveau spot'**
  String get createNewSpot;

  /// No description provided for @createNearbySpots.
  ///
  /// In fr, this message translates to:
  /// **'Spots proches de vous'**
  String get createNearbySpots;

  /// No description provided for @createTabNearby.
  ///
  /// In fr, this message translates to:
  /// **'Spots à proximité'**
  String get createTabNearby;

  /// No description provided for @createResults.
  ///
  /// In fr, this message translates to:
  /// **'{n} résultat(s)'**
  String createResults(int n);

  /// No description provided for @createNoSpotFound.
  ///
  /// In fr, this message translates to:
  /// **'Aucun spot trouvé : créez-le !'**
  String get createNoSpotFound;

  /// No description provided for @createSelectedSpot.
  ///
  /// In fr, this message translates to:
  /// **'Spot sélectionné'**
  String get createSelectedSpot;

  /// No description provided for @createChangeSpot.
  ///
  /// In fr, this message translates to:
  /// **'Changer de spot'**
  String get createChangeSpot;

  /// No description provided for @createPostsCount.
  ///
  /// In fr, this message translates to:
  /// **'{n} post(s)'**
  String createPostsCount(int n);

  /// No description provided for @createChooseExisting.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un spot existant'**
  String get createChooseExisting;

  /// No description provided for @createSpotName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du spot'**
  String get createSpotName;

  /// No description provided for @createTitlePlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'Nom du lieu'**
  String get createTitlePlaceholder;

  /// No description provided for @createFieldCategory.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get createFieldCategory;

  /// No description provided for @createFieldPosition.
  ///
  /// In fr, this message translates to:
  /// **'Position'**
  String get createFieldPosition;

  /// No description provided for @createFieldTags.
  ///
  /// In fr, this message translates to:
  /// **'Tags'**
  String get createFieldTags;

  /// No description provided for @createFieldDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get createFieldDescription;

  /// No description provided for @createDescPlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'Qu\'est-ce qui rend ce lieu spécial ?'**
  String get createDescPlaceholder;

  /// No description provided for @createTagsPlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'ex. rooftop'**
  String get createTagsPlaceholder;

  /// No description provided for @createTagsHint.
  ///
  /// In fr, this message translates to:
  /// **'Entrée, espace ou virgule pour ajouter · 10 max'**
  String get createTagsHint;

  /// No description provided for @createRemoveTag.
  ///
  /// In fr, this message translates to:
  /// **'Retirer le tag {tag}'**
  String createRemoveTag(String tag);

  /// No description provided for @createTagDuplicate.
  ///
  /// In fr, this message translates to:
  /// **'Ce tag est déjà ajouté.'**
  String get createTagDuplicate;

  /// No description provided for @createTagsMax.
  ///
  /// In fr, this message translates to:
  /// **'10 tags maximum.'**
  String get createTagsMax;

  /// No description provided for @createUseGps.
  ///
  /// In fr, this message translates to:
  /// **'Ma position (GPS)'**
  String get createUseGps;

  /// No description provided for @createLocating.
  ///
  /// In fr, this message translates to:
  /// **'Localisation…'**
  String get createLocating;

  /// No description provided for @createOr.
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get createOr;

  /// No description provided for @createSearchAddress.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une adresse'**
  String get createSearchAddress;

  /// No description provided for @createSearching.
  ///
  /// In fr, this message translates to:
  /// **'Recherche…'**
  String get createSearching;

  /// No description provided for @createNoAddress.
  ///
  /// In fr, this message translates to:
  /// **'Aucune adresse trouvée'**
  String get createNoAddress;

  /// No description provided for @createAddressError.
  ///
  /// In fr, this message translates to:
  /// **'Recherche d\'adresse indisponible'**
  String get createAddressError;

  /// No description provided for @createGpsSource.
  ///
  /// In fr, this message translates to:
  /// **'GPS'**
  String get createGpsSource;

  /// No description provided for @createGpsApprox.
  ///
  /// In fr, this message translates to:
  /// **'GPS indisponible : position approximative'**
  String get createGpsApprox;

  /// No description provided for @createAddressSource.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get createAddressSource;

  /// No description provided for @createChange.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get createChange;

  /// No description provided for @createMapHint.
  ///
  /// In fr, this message translates to:
  /// **'Touchez la carte pour ajuster l\'épingle'**
  String get createMapHint;

  /// No description provided for @createDupTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ce spot existe peut-être déjà'**
  String get createDupTitle;

  /// No description provided for @createDupHint.
  ///
  /// In fr, this message translates to:
  /// **'Un spot existe à moins de 50 m. Publiez plutôt votre post dessus.'**
  String get createDupHint;

  /// No description provided for @createDupUse.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser ce spot'**
  String get createDupUse;

  /// No description provided for @createDupDistance.
  ///
  /// In fr, this message translates to:
  /// **'à {d} m de la position choisie'**
  String createDupDistance(int d);

  /// No description provided for @createDupIgnore.
  ///
  /// In fr, this message translates to:
  /// **'Non, c\'est un autre lieu'**
  String get createDupIgnore;

  /// No description provided for @createErrorTitleMin.
  ///
  /// In fr, this message translates to:
  /// **'Le nom doit faire au moins 3 caractères.'**
  String get createErrorTitleMin;

  /// No description provided for @createErrorTitleMax.
  ///
  /// In fr, this message translates to:
  /// **'Le nom ne doit pas dépasser 80 caractères.'**
  String get createErrorTitleMax;

  /// No description provided for @createErrorCategory.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une catégorie.'**
  String get createErrorCategory;

  /// No description provided for @createErrorLocation.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez la position (GPS ou adresse).'**
  String get createErrorLocation;

  /// No description provided for @createErrorDescMax.
  ///
  /// In fr, this message translates to:
  /// **'La description ne doit pas dépasser 2000 caractères.'**
  String get createErrorDescMax;

  /// No description provided for @createErrorDuplicate.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez le doublon possible ci-dessus.'**
  String get createErrorDuplicate;

  /// No description provided for @createMissing.
  ///
  /// In fr, this message translates to:
  /// **'À compléter : {list}'**
  String createMissing(String list);

  /// No description provided for @createReqTitle.
  ///
  /// In fr, this message translates to:
  /// **'nom'**
  String get createReqTitle;

  /// No description provided for @createReqCategory.
  ///
  /// In fr, this message translates to:
  /// **'catégorie'**
  String get createReqCategory;

  /// No description provided for @createReqLocation.
  ///
  /// In fr, this message translates to:
  /// **'position'**
  String get createReqLocation;

  /// No description provided for @createReqDescription.
  ///
  /// In fr, this message translates to:
  /// **'description'**
  String get createReqDescription;

  /// No description provided for @createReqDuplicate.
  ///
  /// In fr, this message translates to:
  /// **'doublon à vérifier'**
  String get createReqDuplicate;

  /// No description provided for @createSpotReady.
  ///
  /// In fr, this message translates to:
  /// **'Spot prêt'**
  String get createSpotReady;

  /// No description provided for @createCaption.
  ///
  /// In fr, this message translates to:
  /// **'Légende'**
  String get createCaption;

  /// No description provided for @createCaptionPlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez une légende… #tags bienvenus'**
  String get createCaptionPlaceholder;

  /// No description provided for @createCaptionMax.
  ///
  /// In fr, this message translates to:
  /// **'La légende ne doit pas dépasser 2200 caractères.'**
  String get createCaptionMax;

  /// No description provided for @createCaptionHint.
  ///
  /// In fr, this message translates to:
  /// **'#hashtags et @mentions sont reconnus'**
  String get createCaptionHint;

  /// No description provided for @createNewSpotLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau spot'**
  String get createNewSpotLabel;

  /// No description provided for @createMediaSummary.
  ///
  /// In fr, this message translates to:
  /// **'{p} photo(s) · {v} vidéo(s)'**
  String createMediaSummary(int p, int v);

  /// No description provided for @createReady.
  ///
  /// In fr, this message translates to:
  /// **'Tout est prêt !'**
  String get createReady;

  /// No description provided for @createPublishOffline.
  ///
  /// In fr, this message translates to:
  /// **'Publier hors ligne'**
  String get createPublishOffline;

  /// No description provided for @createPublishing.
  ///
  /// In fr, this message translates to:
  /// **'Publication…'**
  String get createPublishing;

  /// No description provided for @createPublished.
  ///
  /// In fr, this message translates to:
  /// **'Post publié sur {s} !'**
  String createPublished(String s);

  /// No description provided for @createPublishedOffline.
  ///
  /// In fr, this message translates to:
  /// **'Publié hors ligne : en attente de synchro'**
  String get createPublishedOffline;

  /// No description provided for @createSeeSpot.
  ///
  /// In fr, this message translates to:
  /// **'Voir le spot'**
  String get createSeeSpot;

  /// No description provided for @createPublishFailed.
  ///
  /// In fr, this message translates to:
  /// **'Publication refusée : {reason}'**
  String createPublishFailed(String reason);

  /// No description provided for @createDiscardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner ce post ?'**
  String get createDiscardTitle;

  /// No description provided for @createDiscardBody.
  ///
  /// In fr, this message translates to:
  /// **'Si vous quittez maintenant, vos modifications seront perdues.'**
  String get createDiscardBody;

  /// No description provided for @createDiscard.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner'**
  String get createDiscard;

  /// No description provided for @createKeep.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get createKeep;

  /// No description provided for @searchPlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher spots, posts, personnes, #tags'**
  String get searchPlaceholder;

  /// No description provided for @searchClear.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la recherche'**
  String get searchClear;

  /// No description provided for @searchRecent.
  ///
  /// In fr, this message translates to:
  /// **'Récents'**
  String get searchRecent;

  /// No description provided for @searchClearAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout effacer'**
  String get searchClearAll;

  /// No description provided for @searchRemoveRecent.
  ///
  /// In fr, this message translates to:
  /// **'Retirer « {query} »'**
  String searchRemoveRecent(String query);

  /// No description provided for @searchNoRecent.
  ///
  /// In fr, this message translates to:
  /// **'Aucune recherche récente.'**
  String get searchNoRecent;

  /// No description provided for @searchExplore.
  ///
  /// In fr, this message translates to:
  /// **'Explorer'**
  String get searchExplore;

  /// No description provided for @searchExploreEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun post à explorer pour le moment.'**
  String get searchExploreEmpty;

  /// No description provided for @searchTabSpots.
  ///
  /// In fr, this message translates to:
  /// **'Spots'**
  String get searchTabSpots;

  /// No description provided for @searchTabPosts.
  ///
  /// In fr, this message translates to:
  /// **'Posts'**
  String get searchTabPosts;

  /// No description provided for @searchTabUsers.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateurs'**
  String get searchTabUsers;

  /// No description provided for @searchTabTags.
  ///
  /// In fr, this message translates to:
  /// **'Tags'**
  String get searchTabTags;

  /// No description provided for @searchNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat pour « {query} »'**
  String searchNone(String query);

  /// No description provided for @searchNoneHint.
  ///
  /// In fr, this message translates to:
  /// **'Essayez un autre mot ou un autre tag.'**
  String get searchNoneHint;

  /// No description provided for @searchMinChars.
  ///
  /// In fr, this message translates to:
  /// **'Tapez au moins 2 caractères.'**
  String get searchMinChars;

  /// No description provided for @searchTagCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 publication} other{{count} publications}}'**
  String searchTagCount(int count);

  /// No description provided for @searchNoPostsYet.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de post'**
  String get searchNoPostsYet;

  /// No description provided for @profilePosts.
  ///
  /// In fr, this message translates to:
  /// **'posts'**
  String get profilePosts;

  /// No description provided for @profileSpotsCreated.
  ///
  /// In fr, this message translates to:
  /// **'spots créés'**
  String get profileSpotsCreated;

  /// No description provided for @profileFollowers.
  ///
  /// In fr, this message translates to:
  /// **'abonnés'**
  String get profileFollowers;

  /// No description provided for @profileFollowing.
  ///
  /// In fr, this message translates to:
  /// **'abonnements'**
  String get profileFollowing;

  /// No description provided for @profileFollowersCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} abonnés'**
  String profileFollowersCount(String count);

  /// No description provided for @profileTabPosts.
  ///
  /// In fr, this message translates to:
  /// **'Posts'**
  String get profileTabPosts;

  /// No description provided for @profileTabCreated.
  ///
  /// In fr, this message translates to:
  /// **'Spots créés'**
  String get profileTabCreated;

  /// No description provided for @profileTabSaved.
  ///
  /// In fr, this message translates to:
  /// **'Signets'**
  String get profileTabSaved;

  /// No description provided for @profileEmptyPosts.
  ///
  /// In fr, this message translates to:
  /// **'Aucun post'**
  String get profileEmptyPosts;

  /// No description provided for @profileEmptyPostsHint.
  ///
  /// In fr, this message translates to:
  /// **'Touchez + pour publier votre premier post.'**
  String get profileEmptyPostsHint;

  /// No description provided for @profilePublishFirst.
  ///
  /// In fr, this message translates to:
  /// **'Publier votre premier post'**
  String get profilePublishFirst;

  /// No description provided for @profileEmptyCreated.
  ///
  /// In fr, this message translates to:
  /// **'Aucun spot créé'**
  String get profileEmptyCreated;

  /// No description provided for @profileEmptyCreatedHint.
  ///
  /// In fr, this message translates to:
  /// **'Créez un spot en publiant un post sur un nouveau lieu.'**
  String get profileEmptyCreatedHint;

  /// No description provided for @profileEmptyFavs.
  ///
  /// In fr, this message translates to:
  /// **'Aucun signet'**
  String get profileEmptyFavs;

  /// No description provided for @profileEmptyFavsHint.
  ///
  /// In fr, this message translates to:
  /// **'Touchez le signet d\'un spot pour le retrouver ici.'**
  String get profileEmptyFavsHint;

  /// No description provided for @profileSpotPosts.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun post} =1{1 post} other{{count} posts}}'**
  String profileSpotPosts(int count);

  /// No description provided for @profileEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get profileEdit;

  /// No description provided for @profileChangePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la photo'**
  String get profileChangePhoto;

  /// No description provided for @profileUploadingPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Envoi de la photo…'**
  String get profileUploadingPhoto;

  /// No description provided for @profileDisplayName.
  ///
  /// In fr, this message translates to:
  /// **'Nom affiché'**
  String get profileDisplayName;

  /// No description provided for @profileBio.
  ///
  /// In fr, this message translates to:
  /// **'Bio'**
  String get profileBio;

  /// No description provided for @profileHandle.
  ///
  /// In fr, this message translates to:
  /// **'Pseudo'**
  String get profileHandle;

  /// No description provided for @profileHandleTaken.
  ///
  /// In fr, this message translates to:
  /// **'Ce pseudo est déjà pris.'**
  String get profileHandleTaken;

  /// No description provided for @profileSaved.
  ///
  /// In fr, this message translates to:
  /// **'Profil mis à jour'**
  String get profileSaved;

  /// No description provided for @profileMemberSince.
  ///
  /// In fr, this message translates to:
  /// **'Membre depuis {date}'**
  String profileMemberSince(String date);

  /// No description provided for @profileReportUser.
  ///
  /// In fr, this message translates to:
  /// **'Signaler l\'utilisateur'**
  String get profileReportUser;

  /// No description provided for @profileReportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi signalez-vous ce compte ?'**
  String get profileReportTitle;

  /// No description provided for @profileReported.
  ///
  /// In fr, this message translates to:
  /// **'Merci, votre signalement a été envoyé aux modérateurs'**
  String get profileReported;

  /// No description provided for @profileShare.
  ///
  /// In fr, this message translates to:
  /// **'Partager le profil'**
  String get profileShare;

  /// No description provided for @profileShareText.
  ///
  /// In fr, this message translates to:
  /// **'Découvrez {name} (@{handle}) sur SpotShare'**
  String profileShareText(String name, String handle);

  /// No description provided for @profileNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur introuvable'**
  String get profileNotFound;

  /// No description provided for @profileSuspended.
  ///
  /// In fr, this message translates to:
  /// **'Compte suspendu'**
  String get profileSuspended;

  /// No description provided for @profileFollowersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Abonnés'**
  String get profileFollowersTitle;

  /// No description provided for @profileFollowingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Abonnements'**
  String get profileFollowingTitle;

  /// No description provided for @profileNoFollowers.
  ///
  /// In fr, this message translates to:
  /// **'Aucun abonné pour le moment.'**
  String get profileNoFollowers;

  /// No description provided for @profileNoFollowing.
  ///
  /// In fr, this message translates to:
  /// **'Aucun abonnement pour le moment.'**
  String get profileNoFollowing;

  /// No description provided for @profileMore.
  ///
  /// In fr, this message translates to:
  /// **'Plus d\'options'**
  String get profileMore;

  /// No description provided for @followDone.
  ///
  /// In fr, this message translates to:
  /// **'Vous suivez maintenant {user}'**
  String followDone(String user);

  /// No description provided for @followUndone.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne suivez plus {user}'**
  String followUndone(String user);

  /// No description provided for @notifLike.
  ///
  /// In fr, this message translates to:
  /// **'{user} a aimé votre post à {spot}.'**
  String notifLike(String user, String spot);

  /// No description provided for @notifComment.
  ///
  /// In fr, this message translates to:
  /// **'{user} a commenté votre post à {spot} : {text}'**
  String notifComment(String user, String spot, String text);

  /// No description provided for @notifFollow.
  ///
  /// In fr, this message translates to:
  /// **'{user} a commencé à vous suivre.'**
  String notifFollow(String user);

  /// No description provided for @notifRating.
  ///
  /// In fr, this message translates to:
  /// **'{user} a donné {value}★ à {spot}.'**
  String notifRating(String user, int value, String spot);

  /// No description provided for @notifMention.
  ///
  /// In fr, this message translates to:
  /// **'{user} vous a mentionné : {text}'**
  String notifMention(String user, String text);

  /// No description provided for @notifEditApproved.
  ///
  /// In fr, this message translates to:
  /// **'{user} a accepté votre modification de {spot}.'**
  String notifEditApproved(String user, String spot);

  /// No description provided for @notifEditRejected.
  ///
  /// In fr, this message translates to:
  /// **'{user} a refusé votre modification de {spot}.'**
  String notifEditRejected(String user, String spot);

  /// No description provided for @notifEditRejectedReason.
  ///
  /// In fr, this message translates to:
  /// **'{user} a refusé votre modification de {spot} : {reason}'**
  String notifEditRejectedReason(String user, String spot, String reason);

  /// No description provided for @notifReportResolved.
  ///
  /// In fr, this message translates to:
  /// **'Votre signalement sur {spot} a été traité. Merci !'**
  String notifReportResolved(String spot);

  /// No description provided for @notifSomeSpot.
  ///
  /// In fr, this message translates to:
  /// **'un spot'**
  String get notifSomeSpot;

  /// No description provided for @notifSomeone.
  ///
  /// In fr, this message translates to:
  /// **'Quelqu\'un'**
  String get notifSomeone;

  /// No description provided for @notifReadAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout marquer comme lu'**
  String get notifReadAll;

  /// No description provided for @notifAllRead.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les notifications sont lues'**
  String get notifAllRead;

  /// No description provided for @notifAllCaughtUp.
  ///
  /// In fr, this message translates to:
  /// **'Tout est lu'**
  String get notifAllCaughtUp;

  /// No description provided for @notifUnreadCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 non lue} other{{count} non lues}}'**
  String notifUnreadCount(int count);

  /// No description provided for @notifGroupToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get notifGroupToday;

  /// No description provided for @notifGroupWeek.
  ///
  /// In fr, this message translates to:
  /// **'Cette semaine'**
  String get notifGroupWeek;

  /// No description provided for @notifGroupEarlier.
  ///
  /// In fr, this message translates to:
  /// **'Plus tôt'**
  String get notifGroupEarlier;

  /// No description provided for @notifEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification pour le moment.'**
  String get notifEmpty;

  /// No description provided for @notifSystem.
  ///
  /// In fr, this message translates to:
  /// **'Équipe SpotShare'**
  String get notifSystem;

  /// No description provided for @settingsAppearance.
  ///
  /// In fr, this message translates to:
  /// **'Apparence'**
  String get settingsAppearance;

  /// No description provided for @settingsAppearanceDesc.
  ///
  /// In fr, this message translates to:
  /// **'Personnalisez l\'apparence de SpotShare. Chaque changement s\'applique immédiatement et est mémorisé sur cet appareil.'**
  String get settingsAppearanceDesc;

  /// No description provided for @settingsMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode'**
  String get settingsMode;

  /// No description provided for @settingsModeDesc.
  ///
  /// In fr, this message translates to:
  /// **'Système suit le réglage clair/sombre de votre appareil.'**
  String get settingsModeDesc;

  /// No description provided for @settingsModeSystem.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get settingsModeSystem;

  /// No description provided for @settingsModeLight.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get settingsModeLight;

  /// No description provided for @settingsModeDark.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get settingsModeDark;

  /// No description provided for @settingsModeSystemHint.
  ///
  /// In fr, this message translates to:
  /// **'Suit le réglage du téléphone (actuellement : {mode}).'**
  String settingsModeSystemHint(String mode);

  /// No description provided for @settingsTheme.
  ///
  /// In fr, this message translates to:
  /// **'Thème de couleurs'**
  String get settingsTheme;

  /// No description provided for @settingsThemeHint.
  ///
  /// In fr, this message translates to:
  /// **'Appliqué instantanément'**
  String get settingsThemeHint;

  /// No description provided for @settingsThemeDesc.
  ///
  /// In fr, this message translates to:
  /// **'Chaque thème change la couleur d\'action et le dégradé des anneaux. Les aperçus utilisent le mode actuel.'**
  String get settingsThemeDesc;

  /// No description provided for @settingsPaletteSunset.
  ///
  /// In fr, this message translates to:
  /// **'Dégradé orange-rose, bleu d\'action'**
  String get settingsPaletteSunset;

  /// No description provided for @settingsPaletteVinyl.
  ///
  /// In fr, this message translates to:
  /// **'Vert vif sur noir profond'**
  String get settingsPaletteVinyl;

  /// No description provided for @settingsPaletteGhost.
  ///
  /// In fr, this message translates to:
  /// **'Jaune électrique contrasté'**
  String get settingsPaletteGhost;

  /// No description provided for @settingsPaletteOcean.
  ///
  /// In fr, this message translates to:
  /// **'Bleu ciel apaisant'**
  String get settingsPaletteOcean;

  /// No description provided for @settingsPaletteGrape.
  ///
  /// In fr, this message translates to:
  /// **'Violet et rose'**
  String get settingsPaletteGrape;

  /// No description provided for @settingsSelected.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionné'**
  String get settingsSelected;

  /// No description provided for @settingsPreviewLikes.
  ///
  /// In fr, this message translates to:
  /// **'{count} J\'aime'**
  String settingsPreviewLikes(String count);

  /// No description provided for @settingsLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageDesc.
  ///
  /// In fr, this message translates to:
  /// **'Langue de l\'interface. Les contenus publiés par les autres membres ne sont pas traduits.'**
  String get settingsLanguageDesc;

  /// No description provided for @settingsLanguageFr.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get settingsLanguageFr;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @settingsAccount.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get settingsAccount;

  /// No description provided for @settingsAccountDesc.
  ///
  /// In fr, this message translates to:
  /// **'Gérez votre profil et votre session, et testez le mode hors ligne.'**
  String get settingsAccountDesc;

  /// No description provided for @settingsSignedInAs.
  ///
  /// In fr, this message translates to:
  /// **'Connecté en tant que'**
  String get settingsSignedInAs;

  /// No description provided for @settingsMyBookmarks.
  ///
  /// In fr, this message translates to:
  /// **'Mes signets'**
  String get settingsMyBookmarks;

  /// No description provided for @settingsAdminHint.
  ///
  /// In fr, this message translates to:
  /// **'Ouvre le back-office de modération.'**
  String get settingsAdminHint;

  /// No description provided for @settingsOfflineSection.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne'**
  String get settingsOfflineSection;

  /// No description provided for @settingsOffline.
  ///
  /// In fr, this message translates to:
  /// **'Simuler le mode hors ligne'**
  String get settingsOffline;

  /// No description provided for @settingsOfflineHint.
  ///
  /// In fr, this message translates to:
  /// **'Les posts et messages attendent le retour du réseau.'**
  String get settingsOfflineHint;

  /// No description provided for @settingsOfflineOn.
  ///
  /// In fr, this message translates to:
  /// **'Mode hors ligne activé'**
  String get settingsOfflineOn;

  /// No description provided for @settingsOfflineOff.
  ///
  /// In fr, this message translates to:
  /// **'De retour en ligne'**
  String get settingsOfflineOff;

  /// No description provided for @settingsPendingOps.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune opération en attente} =1{1 opération en attente de synchro} other{{count} opérations en attente de synchro}}'**
  String settingsPendingOps(int count);

  /// No description provided for @settingsSuggestions.
  ///
  /// In fr, this message translates to:
  /// **'Mes propositions'**
  String get settingsSuggestions;

  /// No description provided for @settingsSuggestionsDesc.
  ///
  /// In fr, this message translates to:
  /// **'Les modifications de spots que vous avez proposées et leur statut.'**
  String get settingsSuggestionsDesc;

  /// No description provided for @settingsNoSuggestions.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez proposé aucune modification. Sur une page spot, utilisez « Proposer une modification ».'**
  String get settingsNoSuggestions;

  /// No description provided for @settingsStatusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get settingsStatusPending;

  /// No description provided for @settingsStatusApproved.
  ///
  /// In fr, this message translates to:
  /// **'Acceptée'**
  String get settingsStatusApproved;

  /// No description provided for @settingsStatusRejected.
  ///
  /// In fr, this message translates to:
  /// **'Refusée'**
  String get settingsStatusRejected;

  /// No description provided for @settingsRejectReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif du refus : {reason}'**
  String settingsRejectReason(String reason);

  /// No description provided for @settingsFieldTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get settingsFieldTitle;

  /// No description provided for @settingsFieldDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get settingsFieldDescription;

  /// No description provided for @settingsFieldCategory.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get settingsFieldCategory;

  /// No description provided for @settingsFieldAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get settingsFieldAddress;

  /// No description provided for @settingsFieldLocation.
  ///
  /// In fr, this message translates to:
  /// **'Position'**
  String get settingsFieldLocation;

  /// No description provided for @settingsFieldTags.
  ///
  /// In fr, this message translates to:
  /// **'Tags'**
  String get settingsFieldTags;

  /// No description provided for @settingsBoDesc.
  ///
  /// In fr, this message translates to:
  /// **'Modération : propositions de modification, signalements, spots, posts, utilisateurs et journal d\'audit.'**
  String get settingsBoDesc;

  /// No description provided for @settingsBoOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le back-office'**
  String get settingsBoOpen;

  /// No description provided for @settingsBoPending.
  ///
  /// In fr, this message translates to:
  /// **'propositions en attente'**
  String get settingsBoPending;

  /// No description provided for @settingsBoReports.
  ///
  /// In fr, this message translates to:
  /// **'signalements ouverts'**
  String get settingsBoReports;

  /// No description provided for @settingsBoPosts.
  ///
  /// In fr, this message translates to:
  /// **'posts publiés'**
  String get settingsBoPosts;

  /// No description provided for @settingsLogoutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter de {handle} ?'**
  String settingsLogoutTitle(String handle);

  /// No description provided for @settingsLogoutBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous devrez vous reconnecter pour publier et voir vos messages.'**
  String get settingsLogoutBody;

  /// No description provided for @settingsVersion.
  ///
  /// In fr, this message translates to:
  /// **'Version 1.0'**
  String get settingsVersion;

  /// No description provided for @messagesUnreadCount.
  ///
  /// In fr, this message translates to:
  /// **'{n} non lu(s)'**
  String messagesUnreadCount(int n);

  /// No description provided for @messagesNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau message'**
  String get messagesNew;

  /// No description provided for @messagesSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une conversation'**
  String get messagesSearchHint;

  /// No description provided for @messagesNoResult.
  ///
  /// In fr, this message translates to:
  /// **'Aucune conversation trouvée.'**
  String get messagesNoResult;

  /// No description provided for @messagesEmptyList.
  ///
  /// In fr, this message translates to:
  /// **'Aucune conversation pour le moment. Écrivez à quelqu\'un !'**
  String get messagesEmptyList;

  /// No description provided for @messagesYouPrefix.
  ///
  /// In fr, this message translates to:
  /// **'Vous : '**
  String get messagesYouPrefix;

  /// No description provided for @messagesSenderPrefix.
  ///
  /// In fr, this message translates to:
  /// **'{name} : '**
  String messagesSenderPrefix(String name);

  /// No description provided for @messagesSharedSpot.
  ///
  /// In fr, this message translates to:
  /// **'a partagé un spot'**
  String get messagesSharedSpot;

  /// No description provided for @messagesSharedPost.
  ///
  /// In fr, this message translates to:
  /// **'a partagé un post'**
  String get messagesSharedPost;

  /// No description provided for @messagesStartConversation.
  ///
  /// In fr, this message translates to:
  /// **'Démarrez la conversation'**
  String get messagesStartConversation;

  /// No description provided for @messagesNewGroup.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau groupe'**
  String get messagesNewGroup;

  /// No description provided for @messagesListTitle.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get messagesListTitle;

  /// No description provided for @messagesEmptyPaneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos messages'**
  String get messagesEmptyPaneTitle;

  /// No description provided for @messagesEmptyPaneText.
  ///
  /// In fr, this message translates to:
  /// **'Envoyez des messages privés, des spots et des posts à vos amis ou à un groupe.'**
  String get messagesEmptyPaneText;

  /// No description provided for @messagesSendMessage.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer un message'**
  String get messagesSendMessage;

  /// No description provided for @convMembers.
  ///
  /// In fr, this message translates to:
  /// **'{n} participants'**
  String convMembers(int n);

  /// No description provided for @convOnSpotShare.
  ///
  /// In fr, this message translates to:
  /// **'Sur SpotShare'**
  String get convOnSpotShare;

  /// No description provided for @convInfo.
  ///
  /// In fr, this message translates to:
  /// **'Informations'**
  String get convInfo;

  /// No description provided for @convViewProfile.
  ///
  /// In fr, this message translates to:
  /// **'Voir le profil'**
  String get convViewProfile;

  /// No description provided for @convLeave.
  ///
  /// In fr, this message translates to:
  /// **'Quitter le groupe'**
  String get convLeave;

  /// No description provided for @convLeaveConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quitter « {name} » ?'**
  String convLeaveConfirmTitle(String name);

  /// No description provided for @convLeaveConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne recevrez plus les messages de ce groupe.'**
  String get convLeaveConfirmBody;

  /// No description provided for @convLeft.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez quitté le groupe'**
  String get convLeft;

  /// No description provided for @convYouShort.
  ///
  /// In fr, this message translates to:
  /// **'vous'**
  String get convYouShort;

  /// No description provided for @convNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cette conversation n\'existe pas ou vous n\'en faites plus partie.'**
  String get convNotFound;

  /// No description provided for @convSearchPeople.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher des personnes'**
  String get convSearchPeople;

  /// No description provided for @convTo.
  ///
  /// In fr, this message translates to:
  /// **'À :'**
  String get convTo;

  /// No description provided for @convGroupName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du groupe'**
  String get convGroupName;

  /// No description provided for @convGroupNameHint.
  ///
  /// In fr, this message translates to:
  /// **'ex. Brunch du dimanche 🥐'**
  String get convGroupNameHint;

  /// No description provided for @convGroupHint.
  ///
  /// In fr, this message translates to:
  /// **'Plusieurs personnes : donnez un nom au groupe.'**
  String get convGroupHint;

  /// No description provided for @convPickPeople.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins une personne'**
  String get convPickPeople;

  /// No description provided for @convGroupNeedsName.
  ///
  /// In fr, this message translates to:
  /// **'Donnez un nom au groupe'**
  String get convGroupNeedsName;

  /// No description provided for @convCreateGroup.
  ///
  /// In fr, this message translates to:
  /// **'Créer le groupe'**
  String get convCreateGroup;

  /// No description provided for @convChatWith.
  ///
  /// In fr, this message translates to:
  /// **'Discuter avec {name}'**
  String convChatWith(String name);

  /// No description provided for @convTooMany.
  ///
  /// In fr, this message translates to:
  /// **'20 participants au maximum'**
  String get convTooMany;

  /// No description provided for @convNameTooLong.
  ///
  /// In fr, this message translates to:
  /// **'50 caractères maximum'**
  String get convNameTooLong;

  /// No description provided for @convGroupCreated.
  ///
  /// In fr, this message translates to:
  /// **'Groupe « {name} » créé'**
  String convGroupCreated(String name);

  /// No description provided for @convNoPeople.
  ///
  /// In fr, this message translates to:
  /// **'Aucune personne trouvée.'**
  String get convNoPeople;

  /// No description provided for @convRemovePerson.
  ///
  /// In fr, this message translates to:
  /// **'Retirer {name}'**
  String convRemovePerson(String name);

  /// No description provided for @chatPlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'Votre message…'**
  String get chatPlaceholder;

  /// No description provided for @chatSendEmoji.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer {emoji}'**
  String chatSendEmoji(String emoji);

  /// No description provided for @chatSent.
  ///
  /// In fr, this message translates to:
  /// **'Envoyé'**
  String get chatSent;

  /// No description provided for @chatSeen.
  ///
  /// In fr, this message translates to:
  /// **'Vu'**
  String get chatSeen;

  /// No description provided for @chatSeenBy.
  ///
  /// In fr, this message translates to:
  /// **'Vu par {n}'**
  String chatSeenBy(int n);

  /// No description provided for @chatSpotLabel.
  ///
  /// In fr, this message translates to:
  /// **'Spot'**
  String get chatSpotLabel;

  /// No description provided for @chatOpenSpot.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le spot'**
  String get chatOpenSpot;

  /// No description provided for @chatOpenPost.
  ///
  /// In fr, this message translates to:
  /// **'Voir le post'**
  String get chatOpenPost;

  /// No description provided for @chatUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Ce contenu n\'est plus disponible'**
  String get chatUnavailable;

  /// No description provided for @chatSendFailed.
  ///
  /// In fr, this message translates to:
  /// **'Message non envoyé : {reason}'**
  String chatSendFailed(String reason);

  /// No description provided for @chatLoadOlder.
  ///
  /// In fr, this message translates to:
  /// **'Messages plus anciens'**
  String get chatLoadOlder;

  /// No description provided for @chatEmoji.
  ///
  /// In fr, this message translates to:
  /// **'Emoji'**
  String get chatEmoji;

  /// No description provided for @chatSendHeart.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer un cœur'**
  String get chatSendHeart;

  /// No description provided for @systemChannelSocialName.
  ///
  /// In fr, this message translates to:
  /// **'Activité'**
  String get systemChannelSocialName;

  /// No description provided for @systemChannelSocialDescription.
  ///
  /// In fr, this message translates to:
  /// **'J\'aime, commentaires, abonnements, notes, mentions et modération'**
  String get systemChannelSocialDescription;

  /// No description provided for @systemChannelMessagesName.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get systemChannelMessagesName;

  /// No description provided for @systemChannelMessagesDescription.
  ///
  /// In fr, this message translates to:
  /// **'Nouveaux messages privés et de groupe'**
  String get systemChannelMessagesDescription;

  /// No description provided for @systemChannelSyncName.
  ///
  /// In fr, this message translates to:
  /// **'Publications'**
  String get systemChannelSyncName;

  /// No description provided for @systemChannelSyncDescription.
  ///
  /// In fr, this message translates to:
  /// **'Posts envoyés en arrière-plan au retour du réseau'**
  String get systemChannelSyncDescription;

  /// No description provided for @systemPostPublishedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre post a été publié'**
  String get systemPostPublishedTitle;

  /// No description provided for @systemPostPublishedBody.
  ///
  /// In fr, this message translates to:
  /// **'Il a été envoyé dès le retour du réseau. Touchez pour le voir.'**
  String get systemPostPublishedBody;

  /// No description provided for @systemPushToggle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications push'**
  String get systemPushToggle;

  /// No description provided for @systemPushToggleSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'J\'aime, commentaires, abonnements et messages sur cet appareil'**
  String get systemPushToggleSubtitle;

  /// No description provided for @systemPushBlocked.
  ///
  /// In fr, this message translates to:
  /// **'Notifications bloquées dans les réglages du téléphone'**
  String get systemPushBlocked;

  /// No description provided for @systemPushUnsupported.
  ///
  /// In fr, this message translates to:
  /// **'Pas de notifications push sur cette plateforme'**
  String get systemPushUnsupported;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
