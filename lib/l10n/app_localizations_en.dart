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
}
