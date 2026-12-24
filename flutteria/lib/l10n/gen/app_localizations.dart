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
