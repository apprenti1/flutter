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
  String get mapAroundPin => 'Around the pin';

  @override
  String get mapCategory => 'Category';

  @override
  String mapCount(int spots, int posts) {
    return '$spots spot(s) · $posts post(s)';
  }

  @override
  String get mapDesktopHint =>
      'Right-click or long-press the map to drop the pin.';

  @override
  String get mapDropPin => 'Drop a pin';

  @override
  String get mapLongPressHint => 'Long-press the map to drop a pin';

  @override
  String get mapNearMe => 'Near me';

  @override
  String get mapNone => 'No spots within this radius.';

  @override
  String mapPinAt(String lat, String lng) {
    return 'Point $lat, $lng';
  }

  @override
  String get mapPinAtMe => 'Around my position';

  @override
  String get mapPinLabel => 'Pin';

  @override
  String get mapPlacingHint => 'Click the map to drop the pin.';

  @override
  String get mapRadius => 'Radius';

  @override
  String get mapRadiusRange => '100 m – 10 km';

  @override
  String mapRadiusValue(String radius) {
    return 'Radius: $radius';
  }

  @override
  String get mapSeeSpot => 'See spot';

  @override
  String mapTabPosts(int count) {
    return 'Posts ($count)';
  }

  @override
  String mapTabSpots(int count) {
    return 'Spots ($count)';
  }

  @override
  String get mapToggleList => 'Show or hide the list';

  @override
  String get ratingTapToRate => 'Tap a star to rate this spot';

  @override
  String ratingThanks(int value) {
    return 'Thanks! You gave $value/5';
  }

  @override
  String ratingYouGave(int value) {
    return 'You gave $value/5 · tap to change';
  }

  @override
  String get ratingYours => 'Your rating';

  @override
  String get spotAbout => 'About';

  @override
  String get spotAddedBy => 'Added by';

  @override
  String spotAllPosts(int count) {
    return 'All posts ($count)';
  }

  @override
  String spotCoordinates(String lat, String lng) {
    return 'Coordinates: $lat, $lng';
  }

  @override
  String get spotCreatedBy => 'Spot created by';

  @override
  String get spotDirectionsUnavailable => 'Could not open directions';

  @override
  String get spotEditDirectAuthor =>
      'You created this spot: your changes apply immediately.';

  @override
  String get spotEditDirectMod =>
      'You are a moderator: your changes apply directly.';

  @override
  String get spotEditDirectModLong =>
      'You are a moderator: your changes apply immediately and are written to the audit log.';

  @override
  String get spotEditMovePin => 'Tap the map to move the pin.';

  @override
  String get spotEditResetLocation => 'Reset position';

  @override
  String get spotLinkCopied => 'Link copied';

  @override
  String get spotMergedNotice =>
      'This spot was merged into another one: redirecting…';

  @override
  String get spotNoPosts => 'No posts yet';

  @override
  String get spotNoPostsHint => 'Be the first to post here.';

  @override
  String get spotNoReviews => 'No reviews yet';

  @override
  String get spotNotFound => 'This spot does not exist or was deleted.';

  @override
  String spotPostsCount(int count) {
    return '$count post(s)';
  }

  @override
  String spotPostsOfSpot(int count) {
    return 'POSTS OF THIS SPOT · $count';
  }

  @override
  String get spotPropose => 'Suggest an edit';

  @override
  String get spotProposeHint =>
      'This spot isn\'t yours: a moderator will approve or reject your suggestion.';

  @override
  String get spotPublishHere => 'Post here';

  @override
  String get spotRatingsTitle => 'Ratings & reviews';

  @override
  String get spotReportDetails => 'Details (optional)';

  @override
  String get spotReportDetailsHint => 'Help moderators understand the problem…';

  @override
  String get spotReportDuplicate => 'Duplicate of another spot';

  @override
  String get spotReportQuestion => 'Why are you reporting this?';

  @override
  String get spotReportSend => 'Send report';

  @override
  String get spotReportSpam => 'Spam or advertising';

  @override
  String get spotReportTitle => 'Report this spot';

  @override
  String get spotReportedToast => 'Thanks, your report was sent';

  @override
  String get spotSaved => 'Saved';

  @override
  String get spotSavedToast => 'Spot added to your bookmarks';

  @override
  String get spotSeeOnMap => 'See on map';

  @override
  String get spotUnsavedToast => 'Spot removed from your bookmarks';

  @override
  String spotVideosCount(int count) {
    return '$count video(s)';
  }

  @override
  String suggestionDiffTitle(int count) {
    return '$count change(s)';
  }

  @override
  String get suggestionEditTitle => 'Edit spot';

  @override
  String get suggestionFieldAddress => 'Address';

  @override
  String get suggestionFieldCategory => 'Category';

  @override
  String get suggestionFieldDescription => 'Description';

  @override
  String get suggestionFieldLocation => 'Position';

  @override
  String get suggestionFieldTags => 'Tags';

  @override
  String get suggestionFieldTagsHint => 'Tags (comma separated)';

  @override
  String get suggestionFieldTitle => 'Spot name';

  @override
  String get suggestionFixErrors => 'Fix the fields in red.';

  @override
  String get suggestionNoChange => 'No changes yet.';

  @override
  String get suggestionNoChangeHint => 'Change at least one field.';

  @override
  String get suggestionProposeTitle => 'Suggest an edit';

  @override
  String get suggestionReadyDirect => 'Ready to save';

  @override
  String get suggestionReadyPropose => 'Ready to send for review';

  @override
  String get suggestionReason => 'Reason for the change';

  @override
  String get suggestionReasonHint => 'E.g. the entrance is in the courtyard';

  @override
  String get suggestionSave => 'Save changes';

  @override
  String get suggestionSavedToast => 'Spot updated';

  @override
  String get suggestionSend => 'Send suggestion';

  @override
  String get suggestionSentToast => 'Suggestion sent to moderators';
}
