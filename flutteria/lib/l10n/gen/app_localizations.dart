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
