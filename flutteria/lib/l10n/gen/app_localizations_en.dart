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
  String get createTitle => 'New post';

  @override
  String createStepOf(int n) {
    return 'Step $n/4';
  }

  @override
  String get createStepMedia => 'Media';

  @override
  String get createStepAnnotate => 'Annotate';

  @override
  String get createStepSpot => 'Choose the spot';

  @override
  String get createStepCaption => 'Caption';

  @override
  String get createAddMedia => 'Add photos and videos';

  @override
  String createAddMediaHint(int n, int s) {
    return 'Up to $n items · videos up to $s s';
  }

  @override
  String get createPhoto => 'Photo';

  @override
  String get createVideo => 'Video';

  @override
  String get createGallery => 'Gallery';

  @override
  String get createOrderHint => 'Order: move the selected item or drag it';

  @override
  String get createMoveLeft => 'Move left';

  @override
  String get createMoveRight => 'Move right';

  @override
  String get createRemoveMedia => 'Remove this item';

  @override
  String createMediaN(int n) {
    return 'Item $n';
  }

  @override
  String get createCheckingVideo => 'Reading video…';

  @override
  String createErrorMaxMedia(int n) {
    return '$n items maximum.';
  }

  @override
  String createErrorVideoLong(String d, int max) {
    return 'Video too long ($d): $max s maximum. Trim it and try again.';
  }

  @override
  String createErrorImageBig(int n) {
    return 'Photo too large: $n MB maximum.';
  }

  @override
  String createErrorVideoBig(int n) {
    return 'Video too large: $n MB maximum.';
  }

  @override
  String createErrorVideoUnreadable(String f) {
    return 'Can\'t read this video $f.';
  }

  @override
  String get createErrorPick => 'Can\'t open the camera or the gallery.';

  @override
  String get createAnnotateHint =>
      'Draw on the photo with your finger or mouse';

  @override
  String get createVideoNoAnnot => 'Videos can\'t be annotated: preview only.';

  @override
  String get createBrushColor => 'Brush color';

  @override
  String get createBrushSize => 'Size';

  @override
  String get createUndo => 'Undo last stroke';

  @override
  String get createClear => 'Clear all';

  @override
  String get createWhichMedia => 'Item to annotate';

  @override
  String get createColorRed => 'Red';

  @override
  String get createColorYellow => 'Yellow';

  @override
  String get createColorTheme => 'Theme color';

  @override
  String get createColorInk => 'Ink';

  @override
  String get createColorWhite => 'White';

  @override
  String get createOfflineNote =>
      'You are offline: the post will be queued and sent when you are back online.';

  @override
  String get createSearchSpot => 'Search a spot by name';

  @override
  String get createNewSpot => 'Create a new spot';

  @override
  String get createNearbySpots => 'Spots near you';

  @override
  String get createTabNearby => 'Nearby spots';

  @override
  String createResults(int n) {
    return '$n result(s)';
  }

  @override
  String get createNoSpotFound => 'No spot found: create it!';

  @override
  String get createSelectedSpot => 'Selected spot';

  @override
  String get createChangeSpot => 'Change spot';

  @override
  String createPostsCount(int n) {
    return '$n post(s)';
  }

  @override
  String get createChooseExisting => 'Pick an existing spot';

  @override
  String get createSpotName => 'Spot name';

  @override
  String get createTitlePlaceholder => 'Name of the place';

  @override
  String get createFieldCategory => 'Category';

  @override
  String get createFieldPosition => 'Location';

  @override
  String get createFieldTags => 'Tags';

  @override
  String get createFieldDescription => 'Description';

  @override
  String get createDescPlaceholder => 'What makes this place special?';

  @override
  String get createTagsPlaceholder => 'e.g. rooftop';

  @override
  String get createTagsHint => 'Enter, space or comma to add · 10 max';

  @override
  String createRemoveTag(String tag) {
    return 'Remove tag $tag';
  }

  @override
  String get createTagDuplicate => 'This tag is already added.';

  @override
  String get createTagsMax => '10 tags maximum.';

  @override
  String get createUseGps => 'My location (GPS)';

  @override
  String get createLocating => 'Locating…';

  @override
  String get createOr => 'or';

  @override
  String get createSearchAddress => 'Search an address';

  @override
  String get createSearching => 'Searching…';

  @override
  String get createNoAddress => 'No address found';

  @override
  String get createAddressError => 'Address search unavailable';

  @override
  String get createGpsSource => 'GPS';

  @override
  String get createGpsApprox => 'GPS unavailable: approximate position';

  @override
  String get createAddressSource => 'Address';

  @override
  String get createChange => 'Change';

  @override
  String get createMapHint => 'Tap the map to adjust the pin';

  @override
  String get createDupTitle => 'This spot may already exist';

  @override
  String get createDupHint =>
      'A spot exists less than 50 m away. Post on it instead.';

  @override
  String get createDupUse => 'Use this spot';

  @override
  String createDupDistance(int d) {
    return '$d m from the chosen position';
  }

  @override
  String get createDupIgnore => 'No, it\'s a different place';

  @override
  String get createErrorTitleMin => 'Name must be at least 3 characters.';

  @override
  String get createErrorTitleMax => 'Name must be 80 characters or fewer.';

  @override
  String get createErrorCategory => 'Choose a category.';

  @override
  String get createErrorLocation => 'Set the position (GPS or address).';

  @override
  String get createErrorDescMax =>
      'Description must be 2000 characters or fewer.';

  @override
  String get createErrorDuplicate => 'Check the possible duplicate above.';

  @override
  String createMissing(String list) {
    return 'Still needed: $list';
  }

  @override
  String get createReqTitle => 'name';

  @override
  String get createReqCategory => 'category';

  @override
  String get createReqLocation => 'position';

  @override
  String get createReqDescription => 'description';

  @override
  String get createReqDuplicate => 'duplicate to check';

  @override
  String get createSpotReady => 'Spot ready';

  @override
  String get createCaption => 'Caption';

  @override
  String get createCaptionPlaceholder => 'Write a caption… #tags welcome';

  @override
  String get createCaptionMax => 'Caption must be 2200 characters or fewer.';

  @override
  String get createCaptionHint => '#hashtags and @mentions are recognised';

  @override
  String get createNewSpotLabel => 'New spot';

  @override
  String createMediaSummary(int p, int v) {
    return '$p photo(s) · $v video(s)';
  }

  @override
  String get createReady => 'All set!';

  @override
  String get createPublishOffline => 'Publish offline';

  @override
  String get createPublishing => 'Publishing…';

  @override
  String createPublished(String s) {
    return 'Posted on $s!';
  }

  @override
  String get createPublishedOffline => 'Published offline: waiting for sync';

  @override
  String get createSeeSpot => 'See spot';

  @override
  String createPublishFailed(String reason) {
    return 'Post rejected: $reason';
  }

  @override
  String get createDiscardTitle => 'Discard this post?';

  @override
  String get createDiscardBody =>
      'If you leave now, your changes will be lost.';

  @override
  String get createDiscard => 'Discard';

  @override
  String get createKeep => 'Keep editing';
}
