// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get useSoonTitle => 'Use soon';

  @override
  String get wholePantry => 'The whole pantry';

  @override
  String get showcaseEmpty => 'Nothing to use up soon';

  @override
  String get expired => 'Expired';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String get noDate => 'No date';

  @override
  String get searchHint => 'Search a product…';

  @override
  String get actionUsedUp => 'Used up';

  @override
  String get actionUseSome => 'Use some';

  @override
  String get actionThrownAway => 'Thrown away';

  @override
  String get actionMove => 'Move';

  @override
  String get actionEdit => 'Edit';

  @override
  String get searchNoResults => 'No products found';

  @override
  String get welcomeTagline =>
      'The pantry and the expiry dates, under control.';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get registrationClosed => 'Registration is closed on this server.';

  @override
  String get sessionExpired => 'Your session has ended. Sign in again.';

  @override
  String get signInLead => 'Enter your email and password.';

  @override
  String get emailLabel => 'Email address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get invalidCredentials => 'Wrong email or password';

  @override
  String get forgotPassword => 'Forgot your password?';

  @override
  String get twoFactorTitle => 'Sign-in code';

  @override
  String get twoFactorLead => 'Enter the code shown by your authenticator app.';

  @override
  String get twoFactorAppCodeLabel => 'Authenticator app code';

  @override
  String get twoFactorRecoveryCodeLabel => 'Recovery code';

  @override
  String get useRecoveryCode => 'Use a recovery code';

  @override
  String get useAppCode => 'Use the app code';

  @override
  String get invalidTwoFactorCode => 'Wrong code';

  @override
  String get confirm => 'Confirm';

  @override
  String get registerLead => 'Enter your details to create an account.';

  @override
  String get nameLabel => 'Name';

  @override
  String get haveAccountSignIn => 'Already have an account? Sign in';

  @override
  String get sourceCode => 'Source code';

  @override
  String get noConnection => 'No connection. Try again.';

  @override
  String get linkOpenFailed => 'The page could not be opened.';

  @override
  String get tooManyAttempts => 'Too many attempts, try again shortly.';

  @override
  String get householdInUse => 'In use';

  @override
  String get serverUnreachable => 'Could not reach the server.';

  @override
  String get retry => 'Try again';

  @override
  String get chooseHousehold => 'Choose the household';

  @override
  String get chooseHouseholdLead =>
      'Each household has its own pantry. You can change it whenever you like.';

  @override
  String get changeHousehold => 'Change household';

  @override
  String householdGone(String name) {
    return 'You are no longer a member of $name.';
  }

  @override
  String get householdGoneUnnamed =>
      'You are no longer a member of one of your households.';

  @override
  String get pantryLoadFailed => 'The pantry could not be read.';

  @override
  String get unnamedProduct => 'No name';

  @override
  String get noHouseholds => 'You are not part of any household yet.';

  @override
  String get noHouseholdsLead =>
      'When you join one, its pantry will show up here.';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count packs',
      one: '1 pack',
    );
    return '$_temp0';
  }

  @override
  String get menu => 'Menu';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutQuestion => 'Sign out?';

  @override
  String get signOutLead =>
      'Everything Comelo keeps on this phone will be deleted, including changes not sent yet. Your pantry stays on the server.';

  @override
  String get cancel => 'Cancel';

  @override
  String get noticeInsufficientCount =>
      'Fewer packages were left than that: the others had already been taken.';

  @override
  String get noticeItemGone => 'This product is no longer in the pantry.';

  @override
  String get noticeUnknownProduct => 'This product no longer exists.';

  @override
  String get noticeUnknownPlace => 'That place no longer exists.';

  @override
  String get noticePlaceDeleted => 'That place has been deleted.';

  @override
  String get noticePlaceNotEmpty =>
      'This place still has products: move or use them first.';

  @override
  String get noticeIdConflict => 'That place already exists.';

  @override
  String get noticeSamePlace => 'It is already in that place.';

  @override
  String get noticeTargetMismatch =>
      'That place changed in the meantime. Try again.';

  @override
  String get noticeAlreadyOpened => 'This package is already open.';

  @override
  String get noticeNotOpened => 'This package is not open.';

  @override
  String get noticeOpenedOnRequired => 'The opening date is needed.';

  @override
  String get noticeInvalidBarcode => 'This barcode is not valid.';

  @override
  String get noticeBarcodeInUse => 'Another product already has this barcode.';

  @override
  String get noticeInvalidData => 'A product needs a name or a barcode.';

  @override
  String get noticeNotSaved => 'The change was not saved. Try again.';

  @override
  String get notSynced => 'Not synced';

  @override
  String notSyncedFor(String age) {
    return 'Not synced · $age';
  }

  @override
  String syncAgeMinutes(int count) {
    return '$count min ago';
  }

  @override
  String syncAgeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String syncAgeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'Sync now';

  @override
  String get packages => 'Packs';

  @override
  String countOfMax(int max) {
    return 'of $max';
  }

  @override
  String get countLess => 'One less';

  @override
  String get countMore => 'One more';

  @override
  String get countAppliesTo =>
      'Applies to Used up, Thrown away, Move and Delete';

  @override
  String get actionDelete => 'Delete (added by mistake)';

  @override
  String deleteQuestion(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count packs of $name?',
      one: 'Delete $name?',
    );
    return '$_temp0';
  }

  @override
  String get deleteLead =>
      'Only for what was added by mistake: it counts neither as used up nor as thrown away.';

  @override
  String get delete => 'Delete';

  @override
  String get useSomeLead =>
      'One package will be marked as open. How many days does it keep once opened?';

  @override
  String get openedShelfLifeLabel => 'Days once opened';

  @override
  String shelfLifeDaysRange(int max) {
    return 'From 1 to $max days.';
  }

  @override
  String get openIt => 'Open it';

  @override
  String openedOnDay(String date, String day) {
    return 'Opened on $date';
  }

  @override
  String openedKeeps(int days, String date, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Keeps $_temp0 once opened: expires on $date.';
  }

  @override
  String openedKeepsPrinted(
    int days,
    String date,
    String day,
    String printed,
    String printedDay,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Keeps $_temp0 once opened: expires on $date (unopened: $printed).';
  }

  @override
  String moveNowIn(String place) {
    return 'now in $place';
  }

  @override
  String get moveWhere => 'Which place?';

  @override
  String get moveHint =>
      'Tapping a place moves the packs and closes the sheet.';

  @override
  String get moveNoOtherPlace => 'There is no other place to move it to.';

  @override
  String get save => 'Save';

  @override
  String get expiryLabel => 'Expiry';

  @override
  String get expiryModeDay => 'Day';

  @override
  String get expiryModeMonth => 'Month only';

  @override
  String get expiryModeNone => 'None';

  @override
  String get expiryMonthLabel => 'Month and year';

  @override
  String get dateDayLetters => 'DD';

  @override
  String get dateMonthLetters => 'MM';

  @override
  String get dateYearLetters => 'YYYY';

  @override
  String expiryValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get pickDate => 'Pick a date';

  @override
  String get dateDoesNotExist => 'There is no such date.';

  @override
  String dayFormatHint(String pattern) {
    return 'Write the date as $pattern.';
  }

  @override
  String monthFormatHint(String pattern) {
    return 'Write the month as $pattern.';
  }

  @override
  String get editItemTitle => 'Edit the pack';

  @override
  String get openedTag => 'opened';

  @override
  String get openedPackage => 'Opened package';

  @override
  String get openedOnLabel => 'Opened on';

  @override
  String get openedKeepsDaysLabel => 'Keeps opened (days)';

  @override
  String openedExpiresOn(String date, String day) {
    return 'Once opened it expires on $date';
  }

  @override
  String get editProductLink => 'Edit the product (name, brand, shape…)';

  @override
  String get editProductTitle => 'Edit the product';

  @override
  String editProductLead(String name) {
    return 'Applies to every pack of $name';
  }

  @override
  String get productName => 'Name';

  @override
  String get productBrand => 'Brand';

  @override
  String get productPackage => 'Package';

  @override
  String get productPackagePlaceholder => 'e.g. 500 g';

  @override
  String get productBarcode => 'Barcode';

  @override
  String get keepsClosedDaysLabel => 'Keeps closed (days)';

  @override
  String get keepsOpenedDaysLabel => 'Keeps opened (days)';

  @override
  String get packageShape => 'Package shape';

  @override
  String get shapeJar => 'Jar';

  @override
  String get shapeBottle => 'Bottle';

  @override
  String get shapeCan => 'Can';

  @override
  String get shapeBox => 'Box';

  @override
  String get shapeCarton => 'Carton';

  @override
  String get shapeBag => 'Bag';

  @override
  String get shapeTray => 'Tray';

  @override
  String get shapeEggCarton => 'Eggs';

  @override
  String get shapeGeneric => 'Generic';

  @override
  String get nameRequired => 'Enter a name.';

  @override
  String get textTooLong => 'Too long.';

  @override
  String get barcodeInvalid => 'A barcode has 8, 12 or 13 digits.';

  @override
  String get barcodeRestricted =>
      'This is a store code: it does not identify a product.';

  @override
  String get addButton => '+ Add';

  @override
  String get addProductTitle => 'Add a product';

  @override
  String get addSearchHint => 'Name or barcode';

  @override
  String get addCatalogHeader => 'Already at home';

  @override
  String get addSearchOff => 'Search Open Food Facts';

  @override
  String get addOffSource => 'Data from Open Food Facts (ODbL)';

  @override
  String get addOffUnavailable => 'Open Food Facts cannot be reached right now';

  @override
  String get addOffNothing => 'Nothing found on Open Food Facts.';

  @override
  String get addOffTooShort =>
      'Type at least 3 letters to search Open Food Facts too.';

  @override
  String get addSearching => 'Searching Open Food Facts…';

  @override
  String addBarcodeHeader(String code) {
    return 'Barcode $code';
  }

  @override
  String get addBarcodeNotFound =>
      'Open Food Facts does not know this barcode.';

  @override
  String get addNewByHand => '+ New product by hand';

  @override
  String get addNewProduct => 'New product';

  @override
  String get addHowMany => 'How many packs';

  @override
  String get placeLabel => 'Place';

  @override
  String get addPlaceProposed => 'Proposed: where you put it last time';

  @override
  String get addNoPlace =>
      'There is no place to put it yet: add a place first.';

  @override
  String get addAction => 'Add';

  @override
  String get scanAction => 'Scan a barcode';

  @override
  String get scannerTitle => 'Scan the code';

  @override
  String get scannerHint => 'Frame the barcode';

  @override
  String get scannerCodeRead => 'Code read';

  @override
  String get scannerOpening => 'Opening the add page…';

  @override
  String get scannerByHand => 'Type the code by hand';

  @override
  String get scannerTorch => 'Torch';

  @override
  String get scannerDenied =>
      'Comelo cannot use the camera. Allow it in the phone settings, or type the code by hand.';

  @override
  String get scannerUnavailable =>
      'The camera cannot be used right now. Type the code by hand.';

  @override
  String get placesTitle => 'Places';

  @override
  String get placesReorderBefore => 'Drag';

  @override
  String get placesReorderAfter => 'to change the order of the pad.';

  @override
  String placeProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
      zero: 'empty',
    );
    return '$_temp0';
  }

  @override
  String placeMove(String name) {
    return 'Move $name';
  }

  @override
  String placeEdit(String name) {
    return 'Edit $name';
  }

  @override
  String get placeNameLabel => 'Name';

  @override
  String get placeTypeLabel => 'Type';

  @override
  String get placeTypeFridge => 'Fridge';

  @override
  String get placeTypeFreezer => 'Freezer';

  @override
  String get placeTypePantry => 'Pantry';

  @override
  String get placeTypeOther => 'Other';

  @override
  String get placeNew => '+ New place';

  @override
  String placeDeleteEmpty(String name) {
    return 'Only an empty place can be deleted: $name has no products.';
  }

  @override
  String placeDeleteNotEmpty(String name) {
    return 'Only an empty place can be deleted: first move or use the products in $name.';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsSecurity => 'Security';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsHouseholds => 'Households';

  @override
  String settingsSignedInAs(String name, String email) {
    return '$name · $email';
  }

  @override
  String get settingsSecuritySummary =>
      'Password and two-factor authentication';

  @override
  String settingsPreferencesSummary(String language, String time) {
    return '$language, notifications at $time';
  }

  @override
  String settingsPreferencesSummaryOff(String language) {
    return '$language, notifications off';
  }

  @override
  String settingsHouseholdsSummary(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count households: $names',
      one: '1 household: $names',
      zero: 'No households',
    );
    return '$_temp0';
  }

  @override
  String get settingsNotLoaded =>
      'The settings are not on this phone yet. Connect to the internet and open this page again.';

  @override
  String get settingsSaved => 'Saved.';

  @override
  String get settingsOffline =>
      'Saving needs a connection. What you wrote is still here: try again when you are online.';

  @override
  String get settingsFailed => 'The change was not saved. Try again.';

  @override
  String get settingsErrorName => 'The name is not valid.';

  @override
  String get settingsErrorEmail =>
      'The email is not valid, or another account uses it.';

  @override
  String get settingsErrorTimezone => 'Choose a time zone from the list.';

  @override
  String get settingsErrorThreshold => 'Choose a number of days from 1 to 30.';

  @override
  String get settingsErrorTime => 'Choose a time such as 08:00.';

  @override
  String get settingsErrorField => 'This value is not valid.';

  @override
  String get settingsProfile => 'Profile';

  @override
  String get settingsEmail => 'Email';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteAccountLead =>
      'Delete your account and all of its resources. It is done on the Comelo website, which opens in the browser and asks for your password.';

  @override
  String get settingsPassword => 'Password';

  @override
  String get settingsPasswordLead =>
      'Ensure your account is using a long, random password to stay secure.';

  @override
  String get settingsChangePassword => 'Update password';

  @override
  String get settingsTwoFactor => 'Two-factor authentication';

  @override
  String get settingsTwoFactorLead =>
      'You will be prompted for a secure, random pin during login, which you can retrieve from the TOTP-supported application on your phone. It is turned on and managed on the website.';

  @override
  String settingsOpensInBrowser(String host) {
    return 'These pages open in the browser, on your server: $host.';
  }

  @override
  String get settingsDayOrEvening => 'Day or evening';

  @override
  String get settingsDay => 'Day';

  @override
  String get settingsEvening => 'Evening';

  @override
  String get settingsAutomatic => 'Automatic';

  @override
  String get settingsAppearanceLead =>
      'Automatic follows the light or dark mode of your phone. The choice is saved on your account, is the same on the website and changes at once, without \"Save\".';

  @override
  String get settingsLanguageAndTime => 'Language and time';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageItalian => 'Italiano';

  @override
  String get settingsTimezone => 'Time zone';

  @override
  String get settingsTimezoneHint =>
      'Tap to search, for example Europe/Rome. Today is worked out in this time zone.';

  @override
  String get settingsTimezoneSearch => 'Search';

  @override
  String get settingsTimezoneNone => 'No time zone matches.';

  @override
  String settingsTimezoneMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more: keep typing to narrow the list.',
      one: '1 more: keep typing to narrow the list.',
    );
    return '$_temp0';
  }

  @override
  String get settingsShowcase => 'Showcase';

  @override
  String get settingsShowcaseDays => 'Days before the showcase';

  @override
  String get settingsShowcaseHint =>
      'Items expiring within this many days (1 to 30) appear in the showcase.';

  @override
  String get settingsDaysUnit => 'days';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsLead =>
      'Every morning, one notification for each household with what is expiring.';

  @override
  String get settingsDailyNotification => 'Daily notification';

  @override
  String get settingsNotificationTime => 'Notification time';

  @override
  String get settingsNotificationTimeHint => 'In your time zone.';

  @override
  String get settingsNotificationScope => 'What to notify about';

  @override
  String get settingsScopeDueSoon => 'Expired, and expiring today or tomorrow';

  @override
  String get settingsScopeThreshold => 'Everything within the showcase days';
}
