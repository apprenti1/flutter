// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get coreAppName => 'SpotShare';

  @override
  String coreDistanceKm(String distance) {
    return '$distance km away';
  }

  @override
  String coreDistanceM(int distance) {
    return '$distance m away';
  }

  @override
  String coreLikeCount(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted likes',
      one: '1 like',
      zero: '0 likes',
    );
    return '$_temp0';
  }

  @override
  String coreRatingCount(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted reviews',
      one: '1 review',
      zero: 'No reviews',
    );
    return '$_temp0';
  }

  @override
  String get coreVideoBadge => 'Video';

  @override
  String get coreMute => 'Mute';

  @override
  String get coreUnmute => 'Unmute';

  @override
  String get corePendingSync => 'Waiting to sync';

  @override
  String get coreHiddenByModeration => 'Hidden by moderation';

  @override
  String get coreSuspendedBanner =>
      'Your account is suspended: you can read but no longer post.';

  @override
  String get coreContentUnavailable => 'Content unavailable';

  @override
  String get coreReportReasonSpam => 'Spam';

  @override
  String get coreReportReasonInappropriate => 'Inappropriate content';

  @override
  String get coreReportReasonWrongInfo => 'Wrong information';

  @override
  String get coreReportReasonDuplicate => 'Duplicate';

  @override
  String get coreReportReasonOther => 'Other';

  @override
  String get coreRoleUser => 'User';

  @override
  String get coreRoleModerator => 'Moderator';

  @override
  String get coreRoleAdmin => 'Admin';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navImmersive => 'Immersive';

  @override
  String get navMap => 'Map';

  @override
  String get navMessages => 'Messages';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navCreate => 'Create';

  @override
  String get navProfile => 'Profile';

  @override
  String get navSettings => 'Settings';

  @override
  String get navAdmin => 'Back office';

  @override
  String get navBackToApp => 'Back to the app';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSave => 'Save';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonSend => 'Send';

  @override
  String get commonNext => 'Next';

  @override
  String get commonBack => 'Back';

  @override
  String get commonClose => 'Close';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonPublish => 'Publish';

  @override
  String get commonShare => 'Share';

  @override
  String get commonLike => 'Like';

  @override
  String get commonComment => 'Comment';

  @override
  String get commonBookmark => 'Bookmark';

  @override
  String get commonRate => 'Rate';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonSee => 'View';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonEmpty => 'Nothing to show yet.';

  @override
  String get commonOk => 'OK';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonAll => 'All';

  @override
  String get commonReport => 'Report';

  @override
  String get commonFollow => 'Follow';

  @override
  String get commonFollowing => 'Following';

  @override
  String get commonMessage => 'Message';

  @override
  String get commonDirections => 'Directions';

  @override
  String get commonSearchHint => 'Search';

  @override
  String commonTodoZone(String zone) {
    return 'Placeholder screen: zone $zone coming';
  }

  @override
  String get authLoginTitle => 'Log in';

  @override
  String get authRegisterTitle => 'Create an account';

  @override
  String get authTagline => 'Share your favourite spots.';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authDisplayName => 'Display name';

  @override
  String get authLoginButton => 'Log in';

  @override
  String get authRegisterButton => 'Sign up';

  @override
  String get authNoAccount => 'No account yet?';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authGoRegister => 'Create an account';

  @override
  String get authGoLogin => 'Log in';

  @override
  String get authLogout => 'Log out';

  @override
  String get authLogoutConfirmTitle => 'Log out?';

  @override
  String get authLogoutConfirmBody =>
      'You will need to enter your email and password again.';

  @override
  String get authErrorRequired => 'This field is required';

  @override
  String get authErrorInvalidEmail => 'Invalid email address';

  @override
  String get authErrorPasswordTooShort => 'At least 6 characters';

  @override
  String get authErrorPasswordsDoNotMatch => 'Passwords do not match';

  @override
  String get authErrorDisplayNameTooLong => '50 characters maximum';

  @override
  String get authErrorInvalidCredentials => 'Wrong email or password';

  @override
  String get authErrorEmailAlreadyInUse =>
      'This email address is already in use';

  @override
  String get authErrorWeakPassword => 'Password too weak';

  @override
  String get authErrorTooManyRequests => 'Too many attempts, try again later';

  @override
  String get errorNetwork => 'No connection. Check your network.';

  @override
  String get errorUnauthorized => 'Session expired, please log in again.';

  @override
  String get errorForbidden => 'Action not allowed.';

  @override
  String get errorSuspended => 'Your account is suspended';

  @override
  String get errorNotFound => 'Not found.';

  @override
  String errorValidation(String message) {
    return 'Invalid data: $message';
  }

  @override
  String errorConflict(String message) {
    return 'Conflict: $message';
  }

  @override
  String errorServer(int code) {
    return 'Server error ($code).';
  }

  @override
  String get errorFileTooLarge => 'File too large';

  @override
  String get errorUnsupportedFormat => 'Unsupported format';

  @override
  String get errorVideoTooLong => 'Video too long (60 s maximum)';

  @override
  String get errorTooManyMedia => '10 media maximum';

  @override
  String get errorUnknown => 'An unexpected error occurred.';

  @override
  String get timeNow => 'just now';

  @override
  String timeMinutes(int n) {
    return '$n min ago';
  }

  @override
  String timeHours(int n) {
    return '$n h ago';
  }

  @override
  String timeDays(int n) {
    return '$n d ago';
  }

  @override
  String timeWeeks(int n) {
    return '$n w ago';
  }

  @override
  String get categoryCafe => 'Café';

  @override
  String get categoryViewpoint => 'Viewpoint';

  @override
  String get categoryStreetArt => 'Street art';

  @override
  String get categoryRestaurant => 'Restaurant';

  @override
  String get categoryPark => 'Park';

  @override
  String get categoryOther => 'Other';

  @override
  String get offlineBanner =>
      'Offline — your posts will be sent when you\'re back online';

  @override
  String offlinePending(int n) {
    return '$n pending';
  }

  @override
  String errorFieldTooShort(int min) {
    return 'At least $min characters';
  }

  @override
  String errorFieldTooLong(int max) {
    return '$max characters maximum';
  }

  @override
  String get errorInvalidHandle =>
      '3 to 30 characters: lowercase letters, digits, . and _';

  @override
  String errorTooManyTags(int max) {
    return '$max tags maximum';
  }

  @override
  String errorTagTooLong(int max) {
    return '$max characters maximum per tag';
  }

  @override
  String get errorInvalidLocation => 'Invalid location';

  @override
  String get authGoogle => 'Continue with Google';

  @override
  String get authOr => 'or';

  @override
  String get authErrorCancelled => 'Sign-in cancelled';
}
