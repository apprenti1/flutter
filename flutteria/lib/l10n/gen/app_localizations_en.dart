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
}
