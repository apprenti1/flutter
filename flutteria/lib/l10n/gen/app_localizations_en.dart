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

  @override
  String get feedYourPost => 'Post';

  @override
  String get feedCategories => 'Categories';

  @override
  String feedFilterLabel(String category) {
    return 'Filter: $category';
  }

  @override
  String get feedCaughtUp => 'You\'re all caught up';

  @override
  String get feedCaughtUpHint => 'You\'ve seen all recent posts.';

  @override
  String get feedEmpty => 'No posts here';

  @override
  String get feedEmptyHint => 'Try another category.';

  @override
  String get feedClearFilter => 'Show all posts';

  @override
  String get feedMore => 'more';

  @override
  String get feedMoreOptions => 'More options';

  @override
  String get feedViewOneComment => 'View 1 comment';

  @override
  String feedViewAllComments(String count) {
    return 'View all $count comments';
  }

  @override
  String get feedTapToRate => 'Tap a star to rate this spot';

  @override
  String feedYouRated(int value) {
    return 'You rated $value/5 · tap to change';
  }

  @override
  String feedRated(int value) {
    return 'Thanks! You rated $value/5';
  }

  @override
  String feedRateStars(int value) {
    return '$value star(s)';
  }

  @override
  String get feedYourRating => 'Your rating';

  @override
  String get feedUnlike => 'Unlike';

  @override
  String get feedSaveSpot => 'Bookmark the spot';

  @override
  String get feedUnsaveSpot => 'Remove the spot bookmark';

  @override
  String feedSaved(String spot) {
    return 'Bookmarked: $spot';
  }

  @override
  String feedUnsaved(String spot) {
    return 'Bookmark removed: $spot';
  }

  @override
  String get feedLinkCopied => 'Link copied';

  @override
  String get feedSuggestedSpots => 'Popular spots near you';

  @override
  String get feedSuggestedPeople => 'Suggested for you';

  @override
  String get feedViewProfile => 'Profile';

  @override
  String get feedLanguageLine => 'Language · English';

  @override
  String get feedCopyright => '© 2026 SPOTSHARE · STUDENT PROJECT';

  @override
  String feedFollowed(String user) {
    return 'You now follow $user';
  }

  @override
  String feedUnfollowed(String user) {
    return 'You unfollowed $user';
  }

  @override
  String get feedReportTitlePost => 'Report this post';

  @override
  String get feedReportTitleComment => 'Report this comment';

  @override
  String get feedReportTitleSpot => 'Report this spot';

  @override
  String get feedReportTitleUser => 'Report this user';

  @override
  String get feedReportHint =>
      'Your report is anonymous. A moderator will review it.';

  @override
  String get feedReportReasonSpam => 'Spam or advertising';

  @override
  String get feedReportReasonInappropriate => 'Inappropriate content';

  @override
  String get feedReportReasonWrongInfo => 'Wrong information';

  @override
  String get feedReportReasonDuplicate => 'Duplicate of another spot';

  @override
  String get feedReportReasonOther => 'Other';

  @override
  String get feedReportDetails => 'Details (optional)';

  @override
  String get feedReportDetailsHint => 'Add some details…';

  @override
  String get feedReportSend => 'Send report';

  @override
  String get feedReportSent => 'Thanks, your report was sent to the moderators';

  @override
  String get feedReportAutoHidden =>
      'Thanks: this post is hidden until moderators review it';

  @override
  String get postTitle => 'Post';

  @override
  String get postUnavailable => 'Post unavailable';

  @override
  String get postUnavailableHint => 'It was deleted or hidden by moderators.';

  @override
  String postCommentsTitle(String count) {
    return 'Comments ($count)';
  }

  @override
  String get postSeeSpot => 'View spot';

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
    return 'Media $index of $count';
  }

  @override
  String get postPrevious => 'Previous post';

  @override
  String get postNext => 'Next post';

  @override
  String get postLightboxHint =>
      'Pinch or double-tap to zoom · swipe to change media';

  @override
  String get postMenuSeeSpot => 'View spot';

  @override
  String get postMenuOpenPost => 'Open post';

  @override
  String postMenuProfile(String user) {
    return 'View $user\'s profile';
  }

  @override
  String get postMenuShare => 'Share…';

  @override
  String get postMenuShowOnMap => 'Show on map';

  @override
  String get postMenuReport => 'Report post';

  @override
  String get postMenuDelete => 'Delete post';

  @override
  String get postMenuEditCaption => 'Edit caption';

  @override
  String get postCaptionHint => 'Write a caption…';

  @override
  String get postCaptionUpdated => 'Caption updated';

  @override
  String get postDeleteTitle => 'Delete this post?';

  @override
  String get postDeleteBody =>
      'It will be removed from the spot and your profile.';

  @override
  String get postDeleted => 'Post deleted';

  @override
  String get commentTitle => 'Comments';

  @override
  String get commentAdd => 'Add a comment…';

  @override
  String get commentNone => 'No comments yet. Start the conversation!';

  @override
  String get commentReply => 'Reply';

  @override
  String get commentDelete => 'Delete';

  @override
  String get commentDeleteTitle => 'Delete this comment?';

  @override
  String get commentDeleted => 'Comment deleted';

  @override
  String get commentLike => 'Like comment';

  @override
  String get shareTitle => 'Share';

  @override
  String get shareSendTo => 'Send in a conversation';

  @override
  String get shareCopyLink => 'Copy link';

  @override
  String get shareWhatsapp => 'WhatsApp';

  @override
  String get shareEmail => 'Email';

  @override
  String get shareMore => 'More…';

  @override
  String get shareSent => 'Sent ✓';

  @override
  String shareSentTo(String name) {
    return 'Sent to $name';
  }

  @override
  String get shareView => 'View';

  @override
  String get shareNoTargets => 'No conversations yet';

  @override
  String get shareGroup => 'Group';

  @override
  String get immersiveSound => 'Video sound';

  @override
  String get immersiveCreate => 'Create a post';

  @override
  String get immersiveBookmark => 'Bookmark';

  @override
  String get immersiveSpot => 'Spot';

  @override
  String get immersiveEmpty => 'No posts to show yet';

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

  @override
  String get searchPlaceholder => 'Search spots, posts, people, #tags';

  @override
  String get searchClear => 'Clear search';

  @override
  String get searchRecent => 'Recent';

  @override
  String get searchClearAll => 'Clear all';

  @override
  String searchRemoveRecent(String query) {
    return 'Remove “$query”';
  }

  @override
  String get searchNoRecent => 'No recent searches.';

  @override
  String get searchExplore => 'Explore';

  @override
  String get searchExploreEmpty => 'Nothing to explore yet.';

  @override
  String get searchTabSpots => 'Spots';

  @override
  String get searchTabPosts => 'Posts';

  @override
  String get searchTabUsers => 'Users';

  @override
  String get searchTabTags => 'Tags';

  @override
  String searchNone(String query) {
    return 'No results for “$query”';
  }

  @override
  String get searchNoneHint => 'Try another word or tag.';

  @override
  String get searchMinChars => 'Type at least 2 characters.';

  @override
  String searchTagCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
      one: '1 post',
    );
    return '$_temp0';
  }

  @override
  String get searchNoPostsYet => 'No posts yet';

  @override
  String get profilePosts => 'posts';

  @override
  String get profileSpotsCreated => 'spots created';

  @override
  String get profileFollowers => 'followers';

  @override
  String get profileFollowing => 'following';

  @override
  String profileFollowersCount(String count) {
    return '$count followers';
  }

  @override
  String get profileTabPosts => 'Posts';

  @override
  String get profileTabCreated => 'Spots created';

  @override
  String get profileTabSaved => 'Bookmarks';

  @override
  String get profileEmptyPosts => 'No posts';

  @override
  String get profileEmptyPostsHint => 'Tap + to share your first post.';

  @override
  String get profilePublishFirst => 'Publish your first post';

  @override
  String get profileEmptyCreated => 'No spots created';

  @override
  String get profileEmptyCreatedHint =>
      'Create a spot by posting at a new place.';

  @override
  String get profileEmptyFavs => 'No bookmarks';

  @override
  String get profileEmptyFavsHint => 'Tap a spot\'s bookmark to find it here.';

  @override
  String profileSpotPosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
      one: '1 post',
      zero: 'no posts',
    );
    return '$_temp0';
  }

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileChangePhoto => 'Change photo';

  @override
  String get profileUploadingPhoto => 'Uploading photo…';

  @override
  String get profileDisplayName => 'Display name';

  @override
  String get profileBio => 'Bio';

  @override
  String get profileHandle => 'Username';

  @override
  String get profileHandleTaken => 'This username is already taken.';

  @override
  String get profileSaved => 'Profile updated';

  @override
  String profileMemberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get profileReportUser => 'Report user';

  @override
  String get profileReportTitle => 'Why are you reporting this account?';

  @override
  String get profileReported =>
      'Thanks, your report was sent to the moderators';

  @override
  String get profileShare => 'Share profile';

  @override
  String profileShareText(String name, String handle) {
    return 'Check out $name (@$handle) on SpotShare';
  }

  @override
  String get profileNotFound => 'User not found';

  @override
  String get profileSuspended => 'Suspended account';

  @override
  String get profileFollowersTitle => 'Followers';

  @override
  String get profileFollowingTitle => 'Following';

  @override
  String get profileNoFollowers => 'No followers yet.';

  @override
  String get profileNoFollowing => 'Not following anyone yet.';

  @override
  String get profileMore => 'More options';

  @override
  String followDone(String user) {
    return 'You now follow $user';
  }

  @override
  String followUndone(String user) {
    return 'You unfollowed $user';
  }

  @override
  String notifLike(String user, String spot) {
    return '$user liked your post at $spot.';
  }

  @override
  String notifComment(String user, String spot, String text) {
    return '$user commented on your post at $spot: $text';
  }

  @override
  String notifFollow(String user) {
    return '$user started following you.';
  }

  @override
  String notifRating(String user, int value, String spot) {
    return '$user gave $spot $value★.';
  }

  @override
  String notifMention(String user, String text) {
    return '$user mentioned you: $text';
  }

  @override
  String notifEditApproved(String user, String spot) {
    return '$user approved your edit of $spot.';
  }

  @override
  String notifEditRejected(String user, String spot) {
    return '$user rejected your edit of $spot.';
  }

  @override
  String notifEditRejectedReason(String user, String spot, String reason) {
    return '$user rejected your edit of $spot: $reason';
  }

  @override
  String notifReportResolved(String spot) {
    return 'Your report about $spot has been handled. Thanks!';
  }

  @override
  String get notifSomeSpot => 'a spot';

  @override
  String get notifSomeone => 'Someone';

  @override
  String get notifReadAll => 'Mark all as read';

  @override
  String get notifAllRead => 'All notifications read';

  @override
  String get notifAllCaughtUp => 'All caught up';

  @override
  String notifUnreadCount(int count) {
    return '$count unread';
  }

  @override
  String get notifGroupToday => 'Today';

  @override
  String get notifGroupWeek => 'This week';

  @override
  String get notifGroupEarlier => 'Earlier';

  @override
  String get notifEmpty => 'No notifications yet.';

  @override
  String get notifSystem => 'SpotShare team';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsAppearanceDesc =>
      'Customize how SpotShare looks. Every change applies instantly and is remembered on this device.';

  @override
  String get settingsMode => 'Mode';

  @override
  String get settingsModeDesc =>
      'System follows your device\'s light/dark setting.';

  @override
  String get settingsModeSystem => 'System';

  @override
  String get settingsModeLight => 'Light';

  @override
  String get settingsModeDark => 'Dark';

  @override
  String settingsModeSystemHint(String mode) {
    return 'Follows your phone setting (currently: $mode).';
  }

  @override
  String get settingsTheme => 'Color theme';

  @override
  String get settingsThemeHint => 'Applied instantly';

  @override
  String get settingsThemeDesc =>
      'Each theme changes the action color and the ring gradient. Previews use the current mode.';

  @override
  String get settingsPaletteSunset => 'Orange-pink gradient, blue actions';

  @override
  String get settingsPaletteVinyl => 'Bright green on deep black';

  @override
  String get settingsPaletteGhost => 'High-contrast electric yellow';

  @override
  String get settingsPaletteOcean => 'Calm sky blue';

  @override
  String get settingsPaletteGrape => 'Purple and pink';

  @override
  String get settingsSelected => 'Selected';

  @override
  String settingsPreviewLikes(String count) {
    return '$count likes';
  }

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageDesc =>
      'Interface language. Content posted by other members is not translated.';

  @override
  String get settingsLanguageFr => 'Français';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsAccountDesc =>
      'Manage your profile and session, and test offline mode.';

  @override
  String get settingsSignedInAs => 'Signed in as';

  @override
  String get settingsMyBookmarks => 'My bookmarks';

  @override
  String get settingsAdminHint => 'Opens the moderation back office.';

  @override
  String get settingsOfflineSection => 'Offline';

  @override
  String get settingsOffline => 'Simulate offline mode';

  @override
  String get settingsOfflineHint =>
      'Posts and messages wait for the network to come back.';

  @override
  String get settingsOfflineOn => 'Offline mode on';

  @override
  String get settingsOfflineOff => 'Back online';

  @override
  String settingsPendingOps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count operations waiting to sync',
      one: '1 operation waiting to sync',
      zero: 'Nothing waiting to sync',
    );
    return '$_temp0';
  }

  @override
  String get settingsSuggestions => 'My suggestions';

  @override
  String get settingsSuggestionsDesc =>
      'The spot edits you suggested and their status.';

  @override
  String get settingsNoSuggestions =>
      'You have not suggested any edit yet. On a spot page, use “Suggest an edit”.';

  @override
  String get settingsStatusPending => 'Pending';

  @override
  String get settingsStatusApproved => 'Approved';

  @override
  String get settingsStatusRejected => 'Rejected';

  @override
  String settingsRejectReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get settingsFieldTitle => 'Name';

  @override
  String get settingsFieldDescription => 'Description';

  @override
  String get settingsFieldCategory => 'Category';

  @override
  String get settingsFieldAddress => 'Address';

  @override
  String get settingsFieldLocation => 'Location';

  @override
  String get settingsFieldTags => 'Tags';

  @override
  String get settingsBoDesc =>
      'Moderation: suggested edits, reports, spots, posts, users and audit log.';

  @override
  String get settingsBoOpen => 'Open the back office';

  @override
  String get settingsBoPending => 'pending suggestions';

  @override
  String get settingsBoReports => 'open reports';

  @override
  String get settingsBoPosts => 'published posts';

  @override
  String settingsLogoutTitle(String handle) {
    return 'Log out of $handle?';
  }

  @override
  String get settingsLogoutBody =>
      'You will need to log in again to post and see your messages.';

  @override
  String get settingsVersion => 'Version 1.0';

  @override
  String messagesUnreadCount(int n) {
    return '$n unread';
  }

  @override
  String get messagesNew => 'New message';

  @override
  String get messagesSearchHint => 'Search conversations';

  @override
  String get messagesNoResult => 'No conversation found.';

  @override
  String get messagesEmptyList => 'No conversations yet. Write to someone!';

  @override
  String get messagesYouPrefix => 'You: ';

  @override
  String messagesSenderPrefix(String name) {
    return '$name: ';
  }

  @override
  String get messagesSharedSpot => 'shared a spot';

  @override
  String get messagesSharedPost => 'shared a post';

  @override
  String get messagesStartConversation => 'Start the conversation';

  @override
  String get messagesNewGroup => 'New group';

  @override
  String get messagesListTitle => 'Messages';

  @override
  String get messagesEmptyPaneTitle => 'Your messages';

  @override
  String get messagesEmptyPaneText =>
      'Send private messages, spots and posts to a friend or a group.';

  @override
  String get messagesSendMessage => 'Send message';

  @override
  String convMembers(int n) {
    return '$n members';
  }

  @override
  String get convOnSpotShare => 'On SpotShare';

  @override
  String get convInfo => 'Details';

  @override
  String get convViewProfile => 'View profile';

  @override
  String get convLeave => 'Leave group';

  @override
  String convLeaveConfirmTitle(String name) {
    return 'Leave “$name”?';
  }

  @override
  String get convLeaveConfirmBody =>
      'You will no longer receive messages from this group.';

  @override
  String get convLeft => 'You left the group';

  @override
  String get convYouShort => 'you';

  @override
  String get convNotFound =>
      'This conversation does not exist or you are no longer a member.';

  @override
  String get convSearchPeople => 'Search people';

  @override
  String get convTo => 'To:';

  @override
  String get convGroupName => 'Group name';

  @override
  String get convGroupNameHint => 'e.g. Sunday brunch 🥐';

  @override
  String get convGroupHint => 'Several people: give the group a name.';

  @override
  String get convPickPeople => 'Pick at least one person';

  @override
  String get convGroupNeedsName => 'Name the group';

  @override
  String get convCreateGroup => 'Create group';

  @override
  String convChatWith(String name) {
    return 'Chat with $name';
  }

  @override
  String get convTooMany => '20 members at most';

  @override
  String get convNameTooLong => '50 characters at most';

  @override
  String convGroupCreated(String name) {
    return 'Group “$name” created';
  }

  @override
  String get convNoPeople => 'No one found.';

  @override
  String convRemovePerson(String name) {
    return 'Remove $name';
  }

  @override
  String get chatPlaceholder => 'Message…';

  @override
  String chatSendEmoji(String emoji) {
    return 'Send $emoji';
  }

  @override
  String get chatSent => 'Sent';

  @override
  String get chatSeen => 'Seen';

  @override
  String chatSeenBy(int n) {
    return 'Seen by $n';
  }

  @override
  String get chatSpotLabel => 'Spot';

  @override
  String get chatOpenSpot => 'Open spot';

  @override
  String get chatOpenPost => 'View post';

  @override
  String get chatUnavailable => 'This content is no longer available';

  @override
  String chatSendFailed(String reason) {
    return 'Message not sent: $reason';
  }

  @override
  String get chatLoadOlder => 'Older messages';

  @override
  String get chatEmoji => 'Emoji';

  @override
  String get chatSendHeart => 'Send a heart';

  @override
  String get adminPill => 'Back office';

  @override
  String get adminGroupOverview => 'Overview';

  @override
  String get adminGroupModeration => 'Moderation';

  @override
  String get adminGroupContent => 'Content';

  @override
  String get adminGroupSystem => 'System';

  @override
  String get adminNavDashboard => 'Dashboard';

  @override
  String get adminNavSuggestions => 'Edit suggestions';

  @override
  String get adminNavReports => 'Reports';

  @override
  String get adminNavSpots => 'Spots';

  @override
  String get adminNavPosts => 'Posts';

  @override
  String get adminNavUsers => 'Users';

  @override
  String get adminNavAudit => 'Audit log';

  @override
  String get adminNavSettings => 'Moderation settings';

  @override
  String get adminMenu => 'Back office menu';

  @override
  String get adminSearchPlaceholder => 'Search a spot, a post, a user…';

  @override
  String adminSearchEmpty(String q) {
    return 'No results for “$q”';
  }

  @override
  String get adminSearchHint => 'Type at least 2 characters';

  @override
  String get adminSearchSpots => 'Spots';

  @override
  String get adminSearchPosts => 'Posts';

  @override
  String get adminSearchUsers => 'Users';

  @override
  String get adminStatusActive => 'Active';

  @override
  String get adminStatusSuspended => 'Suspended';

  @override
  String get adminPrefsTheme => 'Color theme';

  @override
  String get adminPrefsMode => 'Display mode';

  @override
  String get adminPrefsLang => 'Language';

  @override
  String get adminModeSystem => 'System';

  @override
  String get adminModeLight => 'Light';

  @override
  String get adminModeDark => 'Dark';

  @override
  String get adminAccountMenu => 'Account and role';

  @override
  String get adminAccountTitle => 'Signed in as';

  @override
  String get adminAccountHintMod =>
      'Moderator: you cannot change roles or settings.';

  @override
  String get adminAccountHintAdmin => 'Admin: you have access to every action.';

  @override
  String get adminSentTitle => 'Sent notifications';

  @override
  String get adminSentEmpty => 'No notification sent during this session.';

  @override
  String get adminSentHint =>
      'Created by the API: they land in the recipients\' app.';

  @override
  String adminSentTo(String handle) {
    return 'To @$handle';
  }

  @override
  String adminNotifEditApproved(String spot) {
    return 'Your suggestion on “$spot” was accepted';
  }

  @override
  String adminNotifEditRejected(String spot) {
    return 'Your suggestion on “$spot” was rejected';
  }

  @override
  String get adminNotifReportResolved => 'Your report has been handled';

  @override
  String get adminOptional => 'optional';

  @override
  String get adminReasonRequired =>
      'A reason is required (at least 3 characters)';

  @override
  String get adminUnknownUser => 'Unknown account';

  @override
  String get adminYou => 'you';

  @override
  String get adminDeleted => 'deleted';

  @override
  String get adminSystem => 'System';

  @override
  String get adminRefresh => 'Refresh';

  @override
  String get adminDashTitle => 'Dashboard';

  @override
  String get adminDashSubtitle => 'Overview of activity and moderation';

  @override
  String get adminKpiUsers => 'Users';

  @override
  String get adminKpiSpots => 'Spots';

  @override
  String get adminKpiPosts => 'Posts';

  @override
  String get adminKpiVideos => 'Video posts';

  @override
  String get adminKpiReports => 'Open reports';

  @override
  String get adminKpiSuggestions => 'Pending suggestions';

  @override
  String get adminKpiVs7 => 'vs previous 7 d';

  @override
  String get adminKpiVs30 => 'vs previous 30 d';

  @override
  String get adminKpiFlat => 'flat';

  @override
  String get adminChartTitle => 'Activity over the last 14 days';

  @override
  String get adminChartPosts => 'Posts published';

  @override
  String get adminChartUsers => 'New users';

  @override
  String adminChartTotal(int n) {
    return '$n over the period';
  }

  @override
  String get adminChartToggle => 'Show or hide the series';

  @override
  String get adminTopTitle => 'Top 5 spots';

  @override
  String get adminTopByPosts => 'Posts';

  @override
  String get adminTopByRating => 'Rating';

  @override
  String get adminDonutTitle => 'Spots by category';

  @override
  String get adminDonutTotal => 'spots';

  @override
  String get adminRecentTitle => 'Latest moderation actions';

  @override
  String get adminWorkTitle => 'To do';

  @override
  String get adminWorkNone => 'Nothing to handle: all caught up.';

  @override
  String adminWorkSuggestions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pending suggestions',
      one: '1 pending suggestion',
    );
    return '$_temp0';
  }

  @override
  String adminWorkReports(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n reported targets',
      one: '1 reported target',
    );
    return '$_temp0';
  }

  @override
  String adminWorkSuspended(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n suspended accounts',
      one: '1 suspended account',
    );
    return '$_temp0';
  }

  @override
  String adminWorkLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n over 48 h',
      one: '1 over 48 h',
      zero: 'none over 48 h',
    );
    return '$_temp0';
  }

  @override
  String adminPostsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n posts',
      one: '1 post',
    );
    return '$_temp0';
  }

  @override
  String get adminSugTitle => 'Edit suggestions';

  @override
  String get adminSugSubtitle =>
      'Spot changes suggested by users who did not create the spot';

  @override
  String get adminSugTabPending => 'Pending';

  @override
  String get adminSugTabApproved => 'Approved';

  @override
  String get adminSugTabRejected => 'Rejected';

  @override
  String get adminSugSearch => 'Filter by spot, author or reason…';

  @override
  String get adminSugReason => 'Author\'s reason';

  @override
  String get adminSugNoReason => 'No reason given';

  @override
  String get adminSugBefore => 'Before';

  @override
  String get adminSugAfter => 'After';

  @override
  String adminSugMoved(int m) {
    return 'Moved by $m m';
  }

  @override
  String adminSugStale(String v) {
    return 'The current value changed since the suggestion: $v';
  }

  @override
  String get adminSugSpotGone =>
      'This spot no longer exists (merged or deleted): the suggestion can no longer be applied.';

  @override
  String get adminSugApprove => 'Approve';

  @override
  String get adminSugReject => 'Reject';

  @override
  String get adminSugViewSpot => 'View spot';

  @override
  String adminSugApprovedBy(String name, String time) {
    return 'Approved by $name · $time';
  }

  @override
  String adminSugRejectedBy(String name, String time) {
    return 'Rejected by $name · $time';
  }

  @override
  String adminSugRejectReason(String reason) {
    return 'Rejection reason: $reason';
  }

  @override
  String adminSugToastApproved(String spot, String handle) {
    return 'Suggestion approved, “$spot” updated. @$handle has been notified.';
  }

  @override
  String adminSugToastRejected(String handle) {
    return 'Suggestion rejected. @$handle has been notified.';
  }

  @override
  String get adminSugRejectTitle => 'Reject the suggestion';

  @override
  String adminSugRejectBody(String handle, String spot) {
    return 'Tell @$handle why their suggestion on “$spot” is rejected. The reason will be sent to them.';
  }

  @override
  String get adminSugRejectLabel => 'Rejection reason';

  @override
  String get adminSugEmptyPending => 'No pending suggestion';

  @override
  String get adminSugEmptyApproved => 'No approved suggestion';

  @override
  String get adminSugEmptyRejected => 'No rejected suggestion';

  @override
  String get adminSugEmptyHint =>
      'Suggestions sent from the app will show up here.';

  @override
  String get adminSugModeOn =>
      'Suggestions require a moderator\'s approval, within 48 h.';

  @override
  String adminSugFields(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fields',
      one: '1 field',
    );
    return '$_temp0';
  }

  @override
  String get adminSugOverdue => 'Over 48 h';

  @override
  String get adminSugOverdueHint =>
      '48 h moderation delay exceeded: handle it first.';

  @override
  String get adminPresetInaccurate => 'Inaccurate information';

  @override
  String get adminPresetUnclear => 'Unclear suggestion';

  @override
  String get adminPresetSpam => 'Spam or promotion';

  @override
  String get adminPresetAlready => 'Already fixed';

  @override
  String get adminPresetHarass => 'Harassment';

  @override
  String get adminPresetFake => 'Impersonation';

  @override
  String get adminPresetInappropriate => 'Inappropriate content';

  @override
  String get adminFieldTitle => 'Name';

  @override
  String get adminFieldCategory => 'Category';

  @override
  String get adminFieldAddress => 'Address';

  @override
  String get adminFieldDescription => 'Description';

  @override
  String get adminFieldTags => 'Tags';

  @override
  String get adminFieldLocation => 'Location';

  @override
  String get adminRepTitle => 'Reports';

  @override
  String get adminRepSubtitle => 'Grouped by target, most recent first';

  @override
  String get adminRepTabOpen => 'Open';

  @override
  String get adminRepTabClosed => 'Handled';

  @override
  String get adminRepTabAll => 'All';

  @override
  String get adminTypeAll => 'All';

  @override
  String get adminTypePost => 'Post';

  @override
  String get adminTypeComment => 'Comment';

  @override
  String get adminTypeSpot => 'Spot';

  @override
  String get adminTypeUser => 'User';

  @override
  String adminRepCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n reports',
      one: '1 report',
    );
    return '$_temp0';
  }

  @override
  String adminRepOpenCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n open',
    );
    return '$_temp0';
  }

  @override
  String get adminRStatusOpen => 'Open';

  @override
  String get adminRStatusResolved => 'Resolved';

  @override
  String get adminRStatusDismissed => 'Dismissed';

  @override
  String get adminRepNoDetails => 'No details';

  @override
  String get adminRepPreview => 'Target preview';

  @override
  String get adminRepReports => 'Reports received';

  @override
  String get adminRepActions => 'Actions';

  @override
  String adminRepThreshold(int n, int max) {
    return '$n / $max open reports before auto-hide';
  }

  @override
  String get adminRepThresholdOff => 'Auto-hide disabled';

  @override
  String get adminRepDeletedTarget => 'Target deleted or not found.';

  @override
  String adminRepClosedBy(String name, String time) {
    return 'Handled by $name · $time';
  }

  @override
  String get adminRepEmptyOpen => 'No open report';

  @override
  String get adminRepEmptyClosed => 'No handled report';

  @override
  String get adminRepEmptyAll => 'No report';

  @override
  String get adminRepEmptyHint =>
      'Reports sent from the app will show up here.';

  @override
  String get adminRepNearby => 'Nearby spots';

  @override
  String get adminRepNoNearby => 'No other spot within 1 km';

  @override
  String get adminRepDismissTitle => 'Dismiss?';

  @override
  String adminRepDismissBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'The $n open reports on this target will be closed with no action.',
      one: 'The open report on this target will be closed with no action.',
      zero: 'No open report on this target.',
    );
    return '$_temp0';
  }

  @override
  String adminRepOnPost(String handle, String spot) {
    return 'On @$handle\'s post · $spot';
  }

  @override
  String get adminResolutionHidden => 'post hidden';

  @override
  String get adminResolutionShown => 'post shown again';

  @override
  String get adminResolutionDeleted => 'target deleted';

  @override
  String get adminResolutionSuspended => 'account suspended';

  @override
  String get adminResolutionMerged => 'spots merged';

  @override
  String get adminResolutionDismissed => 'dismissed';

  @override
  String get adminResolutionAutoHidden => 'auto-hidden';

  @override
  String get adminResolutionEdited => 'spot edited';

  @override
  String get adminActHidePost => 'Hide post';

  @override
  String get adminActShowPost => 'Show post';

  @override
  String get adminActDeleteComment => 'Delete comment';

  @override
  String get adminActSuspend => 'Suspend user';

  @override
  String get adminActReactivate => 'Reactivate user';

  @override
  String get adminActSuspendAuthor => 'Suspend author';

  @override
  String get adminActMerge => 'Merge duplicates';

  @override
  String get adminActEditSpot => 'Edit spot';

  @override
  String get adminActDismiss => 'Dismiss';

  @override
  String get adminActViewPost => 'View post';

  @override
  String get adminActOpenUser => 'View profile';

  @override
  String get adminActPreview => 'Preview';

  @override
  String get adminActOpenSpot => 'View spot';

  @override
  String get adminActDetails => 'Details';

  @override
  String get adminToastPostHidden => 'Post hidden · reporters notified';

  @override
  String get adminToastPostShown => 'Post visible again';

  @override
  String get adminToastCommentDeleted => 'Comment deleted';

  @override
  String adminToastUserSuspended(String handle) {
    return '@$handle is suspended';
  }

  @override
  String adminToastUserReactivated(String handle) {
    return '@$handle is reactivated';
  }

  @override
  String adminToastDismissed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n reports dismissed',
      one: '1 report dismissed',
      zero: 'No report dismissed',
    );
    return '$_temp0';
  }

  @override
  String get adminCommentDeleteTitle => 'Delete the comment?';

  @override
  String adminCommentDeleteBody(String handle) {
    return '@$handle\'s comment will be permanently deleted.';
  }

  @override
  String get adminColCover => 'Cover';

  @override
  String get adminColName => 'Name';

  @override
  String get adminColCategory => 'Category';

  @override
  String get adminColPosts => 'Posts';

  @override
  String get adminColRating => 'Rating';

  @override
  String get adminColCreator => 'Creator';

  @override
  String get adminColCreated => 'Created';

  @override
  String get adminColActions => 'Actions';

  @override
  String get adminColMedia => 'Media';

  @override
  String get adminColCaption => 'Caption';

  @override
  String get adminColSpot => 'Spot';

  @override
  String get adminColAuthor => 'Author';

  @override
  String get adminColLikes => 'Likes';

  @override
  String get adminColComments => 'Comm.';

  @override
  String get adminColDate => 'Date';

  @override
  String get adminColVisibility => 'Visibility';

  @override
  String get adminColUser => 'User';

  @override
  String get adminColRole => 'Role';

  @override
  String get adminColStatus => 'Status';

  @override
  String get adminColReports => 'Reports';

  @override
  String get adminColJoined => 'Joined';

  @override
  String get adminEmptyFiltered => 'No results';

  @override
  String get adminEmptyFilteredHint =>
      'Try another keyword or reset the filters.';

  @override
  String get adminResetFilters => 'Reset filters';

  @override
  String adminPager(int start, int end, int total) {
    return '$start–$end of $total';
  }

  @override
  String get adminPrev => 'Previous page';

  @override
  String get adminNext => 'Next page';

  @override
  String adminSortBy(String col) {
    return 'Sort by $col';
  }

  @override
  String get adminSpotsTitle => 'Spots';

  @override
  String adminSpotsSubtitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n spots listed',
      one: '1 spot listed',
      zero: 'No spot listed',
    );
    return '$_temp0';
  }

  @override
  String get adminSpotsSearch => 'Search by name, address, tag…';

  @override
  String get adminCatAll => 'All categories';

  @override
  String get adminEditTitle => 'Edit spot';

  @override
  String get adminEditNameHelp => '3 to 80 characters';

  @override
  String get adminWarnNameDup => 'Another spot already has this name';

  @override
  String get adminErrTag => 'Invalid tag: 30 characters max, no spaces';

  @override
  String get adminErrTagDup => 'This tag is already there';

  @override
  String get adminEditTagsHelp => 'Enter or comma to add; 10 tags max';

  @override
  String get adminEditTagPlaceholder => 'Add a tag…';

  @override
  String get adminEditMapHelp =>
      'Tap the map to move the spot. The circle shows the duplicate radius (50 m).';

  @override
  String adminEditMoved(int m) {
    return 'Moved by $m m';
  }

  @override
  String get adminEditNotMoved => 'Original position';

  @override
  String get adminEditResetPos => 'Initial position';

  @override
  String adminWarnNear(String name, int m) {
    return '“$name” is $m m away: possible duplicate';
  }

  @override
  String adminEditSaved(String name) {
    return '“$name” updated';
  }

  @override
  String get adminEditDiscardTitle => 'Discard changes?';

  @override
  String get adminEditDiscardBody => 'Unsaved changes will be lost.';

  @override
  String get adminEditDiscard => 'Discard';

  @override
  String get adminEditDanger => 'Danger zone';

  @override
  String adminEditCreatedBy(String name, String date) {
    return 'Created by $name on $date';
  }

  @override
  String adminEditDirty(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fields changed',
      one: '1 field changed',
      zero: 'No field changed',
    );
    return '$_temp0';
  }

  @override
  String get adminEditClean => 'No changes';

  @override
  String get adminEditInvalid => 'Fix the errors to save';

  @override
  String adminEditRemoveTag(String tag) {
    return 'Remove tag $tag';
  }

  @override
  String get adminEditMergeHelp =>
      'Moves every post to another spot, then marks this one as merged.';

  @override
  String get adminEditDeleteHelp => 'Deletes the spot and all its posts.';

  @override
  String get adminEditViewPosts => 'View its posts';

  @override
  String get adminEditGone => 'This spot no longer exists.';

  @override
  String adminDelTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String adminDelBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n posts',
      one: '1 post',
      zero: 'no post',
    );
    return 'This cannot be undone. Attached items will be deleted too: $_temp0, their comments and likes, the ratings and bookmarks.';
  }

  @override
  String get adminDelAck =>
      'I understand this spot\'s posts will be deleted in cascade';

  @override
  String adminDelDone(String name) {
    return '“$name” deleted';
  }

  @override
  String get adminMergeTitle => 'Merge duplicates';

  @override
  String get adminMergeSource => 'Duplicate (will be merged)';

  @override
  String get adminMergeTarget => 'Spot to keep';

  @override
  String get adminMergePick => 'Choose the spot to keep';

  @override
  String get adminMergeSearch => 'Search a spot by name…';

  @override
  String adminMergeNear(int m) {
    return 'Likely duplicates (under $m m)';
  }

  @override
  String adminMergeNoneNear(int m) {
    return 'No spot under $m m. Closest spots:';
  }

  @override
  String get adminMergeResults => 'Search results';

  @override
  String get adminMergeNoResults => 'No matching spot';

  @override
  String get adminMergeSwap => 'Swap';

  @override
  String get adminMergeChange => 'Change';

  @override
  String get adminMergeSummary => 'What will happen';

  @override
  String adminMergeSPosts(int n, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n posts moved to “$name”',
      one: '1 post moved to “$name”',
      zero: 'No post to move to “$name”',
    );
    return '$_temp0';
  }

  @override
  String adminMergeSRatings(int n, String rating) {
    return '$n reviews combined, rating recomputed (about $rating ★)';
  }

  @override
  String adminMergeSTags(String tags) {
    return 'Tags of the kept spot: $tags';
  }

  @override
  String adminMergeSDelete(String name) {
    return '“$name” will be marked as merged and redirect to the kept spot';
  }

  @override
  String adminMergeSReports(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n open reports on the duplicate will be resolved',
      one: '1 open report on the duplicate will be resolved',
      zero: 'No open report on the duplicate',
    );
    return '$_temp0';
  }

  @override
  String get adminMergeConfirm => 'Merge';

  @override
  String adminMergeDone(String from, String to, int n) {
    return '“$from” merged into “$to” ($n posts moved)';
  }

  @override
  String adminMergeDistance(int m) {
    return '$m m away';
  }

  @override
  String adminMergeFar(int m) {
    return 'The two spots are $m m apart (over 200 m): make sure they are the same place.';
  }

  @override
  String get adminPostsTitle => 'Posts';

  @override
  String adminPostsSubtitle(int n, int h) {
    return '$n posts · $h hidden';
  }

  @override
  String get adminPostsSearch => 'Search a caption, a spot, an author…';

  @override
  String get adminVisAll => 'All';

  @override
  String get adminVisVisible => 'Visible';

  @override
  String get adminVisHidden => 'Hidden';

  @override
  String get adminMediaAll => 'All media';

  @override
  String get adminMediaPhoto => 'Photos';

  @override
  String get adminMediaVideo => 'Videos';

  @override
  String get adminBadgeVisible => 'Visible';

  @override
  String get adminBadgeHidden => 'Hidden';

  @override
  String adminPreviewTitle(String handle) {
    return 'Post by @$handle';
  }

  @override
  String adminPreviewComments(int n) {
    return 'Comments ($n)';
  }

  @override
  String get adminPreviewNoComments => 'No comments';

  @override
  String adminSec(int n) {
    return '$n s';
  }

  @override
  String adminPreviewRulesOk(int n, int max, int s) {
    return '$n / $max media · videos ≤ $s s: compliant';
  }

  @override
  String adminPreviewRulesKo(int n, int max, int s) {
    return 'Outside current rules ($n / $max media, videos ≤ $s s)';
  }

  @override
  String get adminMediaPrev => 'Previous media';

  @override
  String get adminMediaNext => 'Next media';

  @override
  String get adminUsersTitle => 'Users';

  @override
  String adminUsersSubtitle(int n, int s) {
    return '$n accounts · $s suspended';
  }

  @override
  String get adminUsersSearch => 'Search by name or @handle…';

  @override
  String get adminRoleAll => 'All roles';

  @override
  String get adminStatusAll => 'All statuses';

  @override
  String get adminRoleLocked => 'Only an admin can change roles';

  @override
  String get adminRoleSelf => 'You cannot change your own role';

  @override
  String adminRoleTitle(String handle) {
    return 'Change @$handle\'s role?';
  }

  @override
  String adminRoleBody(String fromRole, String toRole, String name) {
    return '$fromRole → $toRole for $name. The change is immediate.';
  }

  @override
  String adminRoleDone(String handle, String role) {
    return '@$handle is now $role';
  }

  @override
  String adminSuspTitle(String handle) {
    return 'Suspend @$handle?';
  }

  @override
  String get adminSuspBody =>
      'The user will no longer be able to post, comment or suggest edits. Their content stays online.';

  @override
  String get adminSuspReason => 'Suspension reason';

  @override
  String adminReactTitle(String handle) {
    return 'Reactivate @$handle?';
  }

  @override
  String get adminReactBody =>
      'The user will regain full access to their account.';

  @override
  String get adminSuspSelf => 'You cannot suspend yourself';

  @override
  String get adminSuspMod =>
      'A moderator cannot suspend another moderator or an admin';

  @override
  String get adminUserDetails => 'User details';

  @override
  String adminUserJoined(String date) {
    return 'Joined on $date';
  }

  @override
  String get adminUserPosts => 'Posts';

  @override
  String get adminUserSpots => 'Spots created';

  @override
  String get adminUserLikes => 'Likes received';

  @override
  String get adminUserReportsAgainst => 'Reports';

  @override
  String get adminUserHistory => 'Moderation history';

  @override
  String get adminUserNoHistory => 'No moderation action about this user';

  @override
  String get adminUserNoPosts => 'No posts';

  @override
  String get adminUserRole => 'Role';

  @override
  String get adminUserSuggestions => 'Suggestions sent';

  @override
  String adminUserSugStats(int p, int a, int rj) {
    return '$p pending · $a approved · $rj rejected';
  }

  @override
  String get adminUserReportsList => 'Reports about this user';

  @override
  String get adminUserNoReports => 'No reports';

  @override
  String adminUserActionsDone(int n) {
    return 'Moderation actions performed: $n';
  }

  @override
  String adminUserSuspendedReason(String reason) {
    return 'Suspension reason: $reason';
  }

  @override
  String get adminAuditTitle => 'Audit log';

  @override
  String get adminAuditSubtitle =>
      'Who did what and when. Every action is added in real time.';

  @override
  String get adminAuditActorAll => 'All actors';

  @override
  String get adminAuditKindAll => 'All actions';

  @override
  String get adminAuditKindSuggestions => 'Suggestions';

  @override
  String get adminAuditKindReports => 'Reports';

  @override
  String get adminAuditKindContent => 'Posts and comments';

  @override
  String get adminAuditKindSpots => 'Spots';

  @override
  String get adminAuditKindUsers => 'Users';

  @override
  String get adminAuditKindSettings => 'Settings';

  @override
  String get adminAuditPeriodAll => 'All time';

  @override
  String get adminAuditPeriodToday => 'Today';

  @override
  String get adminAuditPeriodWeek => 'Last 7 days';

  @override
  String get adminAuditSearch => 'Search the log…';

  @override
  String get adminAuditExport => 'Copy as CSV';

  @override
  String adminAuditExported(int n) {
    return '$n entry(ies) copied as CSV to the clipboard';
  }

  @override
  String get adminAuditNew => 'This session';

  @override
  String adminAuditCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String get adminAuditEmpty => 'No entry matches the filters';

  @override
  String adminLogApproveEdit(String actor, String target) {
    return '$actor approved an edit of $target';
  }

  @override
  String adminLogRejectEdit(String actor, String target) {
    return '$actor rejected an edit of $target';
  }

  @override
  String adminLogHidePost(String actor, String target) {
    return '$actor hid $target';
  }

  @override
  String adminLogUnhidePost(String actor, String target) {
    return '$actor made $target visible';
  }

  @override
  String adminLogAutoHidePost(String actor, String target) {
    return '$actor: $target auto-hidden (threshold reached)';
  }

  @override
  String adminLogDeletePost(String actor, String target) {
    return '$actor deleted $target';
  }

  @override
  String adminLogDeleteComment(String actor, String target) {
    return '$actor deleted $target';
  }

  @override
  String adminLogSuspendUser(String actor, String target) {
    return '$actor suspended $target';
  }

  @override
  String adminLogReactivateUser(String actor, String target) {
    return '$actor reactivated $target';
  }

  @override
  String adminLogChangeRole(String actor, String target) {
    return '$actor changed the role of $target';
  }

  @override
  String adminLogDismissReport(String actor, String target) {
    return '$actor dismissed the reports on $target';
  }

  @override
  String adminLogResolveReport(String actor, String target) {
    return '$actor resolved the reports on $target';
  }

  @override
  String adminLogMergeSpots(String actor, String target, String into) {
    return '$actor merged $target into “$into”';
  }

  @override
  String adminLogEditSpot(String actor, String target) {
    return '$actor edited $target';
  }

  @override
  String adminLogDeleteSpot(String actor, String target) {
    return '$actor deleted the spot $target';
  }

  @override
  String adminLogUpdateSettings(String actor) {
    return '$actor updated the moderation settings';
  }

  @override
  String adminLogUnknown(String actor, String action, String target) {
    return '$actor: $action on $target';
  }

  @override
  String adminTgtPost(String handle) {
    return '@$handle\'s post';
  }

  @override
  String get adminTgtPostUnknown => 'a deleted post';

  @override
  String get adminTgtComment => 'a comment';

  @override
  String adminTgtSpot(String name) {
    return '“$name”';
  }

  @override
  String adminTgtUser(String handle) {
    return '@$handle';
  }

  @override
  String adminMetaReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String adminMetaFields(String fields) {
    return 'Fields: $fields';
  }

  @override
  String adminMetaRole(String fromRole, String toRole) {
    return '$fromRole → $toRole';
  }

  @override
  String adminMetaPosts(int n) {
    return '$n post(s) moved';
  }

  @override
  String adminMetaThreshold(int n) {
    return 'Auto-hide threshold: $n';
  }

  @override
  String adminMetaCount(int n) {
    return '$n report(s)';
  }

  @override
  String get adminSetTitle => 'Moderation settings';

  @override
  String get adminSetSubtitle =>
      'Rules enforced by the app and the back office';

  @override
  String get adminSetReports => 'Reports';

  @override
  String get adminSetThreshold => 'Auto-hide threshold';

  @override
  String get adminSetThresholdHelp =>
      'Distinct reporters before a post is hidden automatically (0 = off, 20 max)';

  @override
  String get adminSetUnitReports => 'reporters';

  @override
  String get adminSetCancel => 'Discard changes';

  @override
  String get adminSetDefaults => 'Defaults';

  @override
  String get adminSetSaved => 'Moderation settings saved';

  @override
  String get adminSetDirty => 'Unsaved changes';

  @override
  String get adminSetClean => 'Everything is saved';

  @override
  String adminSetErrRange(int min, int max) {
    return 'Expected: whole number between $min and $max';
  }

  @override
  String get adminSetImpact => 'Impact of the settings';

  @override
  String adminSetImpactHide(int n) {
    return '$n visible post(s) already reach this reporter threshold';
  }

  @override
  String get adminSetImpactNoneHide =>
      'No visible post reaches this report threshold';

  @override
  String get adminSetImpactOff =>
      'Auto-hide disabled: only moderators hide posts';

  @override
  String adminSetImpactPending(int n) {
    return '$n pending suggestion(s) to handle';
  }

  @override
  String get adminSetDefaultsApplied => 'Defaults loaded: save to apply them';

  @override
  String get adminSetReverted => 'Changes discarded';

  @override
  String adminSetCurrent(String v) {
    return 'Saved value: $v';
  }

  @override
  String get adminSetAdminOnly =>
      'Only an admin can change the moderation settings';

  @override
  String get adminSetRules => 'App rules';

  @override
  String get adminSetRulesHint => 'Set in the app and the API (read only)';

  @override
  String get adminSetMaxItems => 'Max media per post';

  @override
  String get adminSetMaxVideo => 'Max video length';

  @override
  String get adminSetMaxImageMb => 'Max photo size';

  @override
  String get adminSetMaxVideoMb => 'Max video size';

  @override
  String get adminSetDupRadius => 'Duplicate radius';

  @override
  String get adminSetDelay => 'Moderation delay';

  @override
  String get adminSetFarMerge => 'Distant merge warning';

  @override
  String adminSetValueItems(int n) {
    return '$n media';
  }

  @override
  String adminSetValueSeconds(int n) {
    return '$n s';
  }

  @override
  String adminSetValueMb(int n) {
    return '$n MB';
  }

  @override
  String adminSetValueMeters(int n) {
    return '$n m';
  }

  @override
  String adminSetValueHours(int n) {
    return '$n h';
  }

  @override
  String get systemChannelSocialName => 'Activity';

  @override
  String get systemChannelSocialDescription =>
      'Likes, comments, follows, ratings, mentions and moderation';

  @override
  String get systemChannelMessagesName => 'Messages';

  @override
  String get systemChannelMessagesDescription =>
      'New direct and group messages';

  @override
  String get systemChannelSyncName => 'Publishing';

  @override
  String get systemChannelSyncDescription =>
      'Posts sent in the background when the network is back';

  @override
  String get systemPostPublishedTitle => 'Your post is live';

  @override
  String get systemPostPublishedBody =>
      'It was sent as soon as the network came back. Tap to see it.';

  @override
  String get systemPushToggle => 'Push notifications';

  @override
  String get systemPushToggleSubtitle =>
      'Likes, comments, follows and messages on this device';

  @override
  String get systemPushBlocked =>
      'Notifications are blocked in the phone settings';

  @override
  String get systemPushUnsupported => 'No push notifications on this platform';
}
