import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
  ];

  /// No description provided for @useSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Use soon'**
  String get useSoonTitle;

  /// No description provided for @wholePantry.
  ///
  /// In en, this message translates to:
  /// **'The whole pantry'**
  String get wholePantry;

  /// No description provided for @showcaseEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to use up soon'**
  String get showcaseEmpty;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @inDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in 1 day} other{in {count} days}}'**
  String inDays(int count);

  /// No description provided for @noDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get noDate;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search a product…'**
  String get searchHint;

  /// No description provided for @actionUsedUp.
  ///
  /// In en, this message translates to:
  /// **'Used up'**
  String get actionUsedUp;

  /// No description provided for @actionUseSome.
  ///
  /// In en, this message translates to:
  /// **'Use some'**
  String get actionUseSome;

  /// No description provided for @actionThrownAway.
  ///
  /// In en, this message translates to:
  /// **'Thrown away'**
  String get actionThrownAway;

  /// No description provided for @actionMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get actionMove;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get searchNoResults;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'The pantry and the expiry dates, under control.'**
  String get welcomeTagline;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @registrationClosed.
  ///
  /// In en, this message translates to:
  /// **'Registration is closed on this server.'**
  String get registrationClosed;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Sign in again.'**
  String get sessionExpired;

  /// No description provided for @signInLead.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and password.'**
  String get signInLead;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password'**
  String get invalidCredentials;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotPassword;

  /// No description provided for @twoFactorTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-in code'**
  String get twoFactorTitle;

  /// No description provided for @twoFactorLead.
  ///
  /// In en, this message translates to:
  /// **'Enter the code shown by your authenticator app.'**
  String get twoFactorLead;

  /// No description provided for @twoFactorAppCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Authenticator app code'**
  String get twoFactorAppCodeLabel;

  /// No description provided for @twoFactorRecoveryCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get twoFactorRecoveryCodeLabel;

  /// No description provided for @useRecoveryCode.
  ///
  /// In en, this message translates to:
  /// **'Use a recovery code'**
  String get useRecoveryCode;

  /// No description provided for @useAppCode.
  ///
  /// In en, this message translates to:
  /// **'Use the app code'**
  String get useAppCode;

  /// No description provided for @invalidTwoFactorCode.
  ///
  /// In en, this message translates to:
  /// **'Wrong code'**
  String get invalidTwoFactorCode;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @registerLead.
  ///
  /// In en, this message translates to:
  /// **'Enter your details to create an account.'**
  String get registerLead;

  /// No description provided for @registerNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a name of up to 255 characters.'**
  String get registerNameInvalid;

  /// No description provided for @registerEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Email address not valid or already used by another account.'**
  String get registerEmailInvalid;

  /// No description provided for @registerPasswordInvalid.
  ///
  /// In en, this message translates to:
  /// **'Password too weak. Use at least 12 characters, with upper and lower case letters, numbers and symbols, and not one found in a data breach.'**
  String get registerPasswordInvalid;

  /// No description provided for @registerInvalid.
  ///
  /// In en, this message translates to:
  /// **'The details could not be accepted. Check them and try again.'**
  String get registerInvalid;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @haveAccountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get haveAccountSignIn;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// No description provided for @noConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again.'**
  String get noConnection;

  /// No description provided for @linkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'The page could not be opened.'**
  String get linkOpenFailed;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts, try again shortly.'**
  String get tooManyAttempts;

  /// No description provided for @householdInUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get householdInUse;

  /// No description provided for @serverUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server.'**
  String get serverUnreachable;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @chooseHousehold.
  ///
  /// In en, this message translates to:
  /// **'Choose the household'**
  String get chooseHousehold;

  /// No description provided for @chooseHouseholdLead.
  ///
  /// In en, this message translates to:
  /// **'Each household has its own pantry. You can change it whenever you like.'**
  String get chooseHouseholdLead;

  /// No description provided for @changeHousehold.
  ///
  /// In en, this message translates to:
  /// **'Change household'**
  String get changeHousehold;

  /// No description provided for @householdGone.
  ///
  /// In en, this message translates to:
  /// **'You are no longer a member of {name}.'**
  String householdGone(String name);

  /// No description provided for @householdGoneUnnamed.
  ///
  /// In en, this message translates to:
  /// **'You are no longer a member of one of your households.'**
  String get householdGoneUnnamed;

  /// No description provided for @pantryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The pantry could not be read.'**
  String get pantryLoadFailed;

  /// No description provided for @unnamedProduct.
  ///
  /// In en, this message translates to:
  /// **'No name'**
  String get unnamedProduct;

  /// No description provided for @noHouseholds.
  ///
  /// In en, this message translates to:
  /// **'You are not part of any household yet.'**
  String get noHouseholds;

  /// No description provided for @noHouseholdsLead.
  ///
  /// In en, this message translates to:
  /// **'Create a household here, or open the invitation link a member sent you.'**
  String get noHouseholdsLead;

  /// No description provided for @itemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pack} other{{count} packs}}'**
  String itemCount(int count);

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutQuestion;

  /// No description provided for @signOutLead.
  ///
  /// In en, this message translates to:
  /// **'Everything Comelo keeps on this phone will be deleted, including changes not sent yet. Your pantry stays on the server.'**
  String get signOutLead;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @noticeInsufficientCount.
  ///
  /// In en, this message translates to:
  /// **'Fewer packages were left than that: the others had already been taken.'**
  String get noticeInsufficientCount;

  /// No description provided for @noticeItemGone.
  ///
  /// In en, this message translates to:
  /// **'This product is no longer in the pantry.'**
  String get noticeItemGone;

  /// No description provided for @noticeUnknownProduct.
  ///
  /// In en, this message translates to:
  /// **'This product no longer exists.'**
  String get noticeUnknownProduct;

  /// No description provided for @noticeUnknownPlace.
  ///
  /// In en, this message translates to:
  /// **'That place no longer exists.'**
  String get noticeUnknownPlace;

  /// No description provided for @noticePlaceDeleted.
  ///
  /// In en, this message translates to:
  /// **'That place has been deleted.'**
  String get noticePlaceDeleted;

  /// No description provided for @noticePlaceNotEmpty.
  ///
  /// In en, this message translates to:
  /// **'This place still has products: move or use them first.'**
  String get noticePlaceNotEmpty;

  /// No description provided for @noticeIdConflict.
  ///
  /// In en, this message translates to:
  /// **'That place already exists.'**
  String get noticeIdConflict;

  /// No description provided for @noticeSamePlace.
  ///
  /// In en, this message translates to:
  /// **'It is already in that place.'**
  String get noticeSamePlace;

  /// No description provided for @noticeTargetMismatch.
  ///
  /// In en, this message translates to:
  /// **'That place changed in the meantime. Try again.'**
  String get noticeTargetMismatch;

  /// No description provided for @noticeAlreadyOpened.
  ///
  /// In en, this message translates to:
  /// **'This package is already open.'**
  String get noticeAlreadyOpened;

  /// No description provided for @noticeNotOpened.
  ///
  /// In en, this message translates to:
  /// **'This package is not open.'**
  String get noticeNotOpened;

  /// No description provided for @noticeOpenedOnRequired.
  ///
  /// In en, this message translates to:
  /// **'The opening date is needed.'**
  String get noticeOpenedOnRequired;

  /// No description provided for @noticeInvalidBarcode.
  ///
  /// In en, this message translates to:
  /// **'This barcode is not valid.'**
  String get noticeInvalidBarcode;

  /// No description provided for @noticeBarcodeInUse.
  ///
  /// In en, this message translates to:
  /// **'Another product already has this barcode.'**
  String get noticeBarcodeInUse;

  /// No description provided for @noticeInvalidData.
  ///
  /// In en, this message translates to:
  /// **'A product needs a name or a barcode.'**
  String get noticeInvalidData;

  /// No description provided for @noticeNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The change was not saved. Try again.'**
  String get noticeNotSaved;

  /// No description provided for @notSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced'**
  String get notSynced;

  /// No description provided for @notSyncedFor.
  ///
  /// In en, this message translates to:
  /// **'Not synced · {age}'**
  String notSyncedFor(String age);

  /// No description provided for @syncAgeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String syncAgeMinutes(int count);

  /// No description provided for @syncAgeHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String syncAgeHours(int count);

  /// No description provided for @syncAgeDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String syncAgeDays(int count);

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @packages.
  ///
  /// In en, this message translates to:
  /// **'Packs'**
  String get packages;

  /// No description provided for @countOfMax.
  ///
  /// In en, this message translates to:
  /// **'of {max}'**
  String countOfMax(int max);

  /// No description provided for @countLess.
  ///
  /// In en, this message translates to:
  /// **'One less'**
  String get countLess;

  /// No description provided for @countMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get countMore;

  /// No description provided for @countLessOf.
  ///
  /// In en, this message translates to:
  /// **'One less: {label}'**
  String countLessOf(String label);

  /// No description provided for @countMoreOf.
  ///
  /// In en, this message translates to:
  /// **'One more: {label}'**
  String countMoreOf(String label);

  /// No description provided for @countAppliesTo.
  ///
  /// In en, this message translates to:
  /// **'Applies to Used up, Thrown away, Move and Delete'**
  String get countAppliesTo;

  /// No description provided for @inPantry.
  ///
  /// In en, this message translates to:
  /// **'In pantry: {quantity}'**
  String inPantry(String quantity);

  /// No description provided for @addOnePack.
  ///
  /// In en, this message translates to:
  /// **'Add one pack'**
  String get addOnePack;

  /// No description provided for @removeOnePack.
  ///
  /// In en, this message translates to:
  /// **'Remove one pack'**
  String get removeOnePack;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete (added by mistake)'**
  String get actionDelete;

  /// No description provided for @discardQuestion.
  ///
  /// In en, this message translates to:
  /// **'Throw this product away?'**
  String get discardQuestion;

  /// No description provided for @discardLead.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Mark {count} package of {name} as thrown away.} other{Mark {count} packages of {name} as thrown away.}}'**
  String discardLead(int count, String name);

  /// No description provided for @discardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Throw away'**
  String get discardConfirm;

  /// No description provided for @deleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this product?'**
  String get deleteQuestion;

  /// No description provided for @deleteLead.
  ///
  /// In en, this message translates to:
  /// **'Delete {name} only if you added it by mistake. This cannot be undone.'**
  String deleteLead(String name);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @useSomeLead.
  ///
  /// In en, this message translates to:
  /// **'One package will be marked as open. How many days does it keep once opened?'**
  String get useSomeLead;

  /// No description provided for @openedShelfLifeLabel.
  ///
  /// In en, this message translates to:
  /// **'Days once opened'**
  String get openedShelfLifeLabel;

  /// No description provided for @shelfLifeDaysRange.
  ///
  /// In en, this message translates to:
  /// **'From 1 to {max} days.'**
  String shelfLifeDaysRange(int max);

  /// No description provided for @openIt.
  ///
  /// In en, this message translates to:
  /// **'Open it'**
  String get openIt;

  /// No description provided for @openedOnDay.
  ///
  /// In en, this message translates to:
  /// **'Opened on {date}'**
  String openedOnDay(String date, String day);

  /// No description provided for @openedKeeps.
  ///
  /// In en, this message translates to:
  /// **'Keeps {days, plural, =1{1 day} other{{days} days}} once opened: expires on {date}.'**
  String openedKeeps(int days, String date, String day);

  /// No description provided for @openedKeepsPrinted.
  ///
  /// In en, this message translates to:
  /// **'Keeps {days, plural, =1{1 day} other{{days} days}} once opened: expires on {date} (unopened: {printed}).'**
  String openedKeepsPrinted(
    int days,
    String date,
    String day,
    String printed,
    String printedDay,
  );

  /// No description provided for @moveNowIn.
  ///
  /// In en, this message translates to:
  /// **'now in {place}'**
  String moveNowIn(String place);

  /// No description provided for @moveWhere.
  ///
  /// In en, this message translates to:
  /// **'Which place?'**
  String get moveWhere;

  /// No description provided for @moveHint.
  ///
  /// In en, this message translates to:
  /// **'Tapping a place moves the packs and closes the sheet.'**
  String get moveHint;

  /// No description provided for @moveNoOtherPlace.
  ///
  /// In en, this message translates to:
  /// **'There is no other place to move it to.'**
  String get moveNoOtherPlace;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @expiryLabel.
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get expiryLabel;

  /// No description provided for @expiryModeDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get expiryModeDay;

  /// No description provided for @expiryModeMonth.
  ///
  /// In en, this message translates to:
  /// **'Month only'**
  String get expiryModeMonth;

  /// No description provided for @expiryModeNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get expiryModeNone;

  /// No description provided for @expiryMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'Month and year'**
  String get expiryMonthLabel;

  /// No description provided for @dateDayLetters.
  ///
  /// In en, this message translates to:
  /// **'DD'**
  String get dateDayLetters;

  /// No description provided for @dateMonthLetters.
  ///
  /// In en, this message translates to:
  /// **'MM'**
  String get dateMonthLetters;

  /// No description provided for @dateYearLetters.
  ///
  /// In en, this message translates to:
  /// **'YYYY'**
  String get dateYearLetters;

  /// No description provided for @expiryValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String expiryValidUntil(String date);

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// No description provided for @dateDoesNotExist.
  ///
  /// In en, this message translates to:
  /// **'There is no such date.'**
  String get dateDoesNotExist;

  /// No description provided for @dayFormatHint.
  ///
  /// In en, this message translates to:
  /// **'Write the date as {pattern}.'**
  String dayFormatHint(String pattern);

  /// No description provided for @monthFormatHint.
  ///
  /// In en, this message translates to:
  /// **'Write the month as {pattern}.'**
  String monthFormatHint(String pattern);

  /// No description provided for @editItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit the pack'**
  String get editItemTitle;

  /// No description provided for @openedTag.
  ///
  /// In en, this message translates to:
  /// **'opened'**
  String get openedTag;

  /// No description provided for @openedPackage.
  ///
  /// In en, this message translates to:
  /// **'Opened package'**
  String get openedPackage;

  /// No description provided for @openedOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Opened on'**
  String get openedOnLabel;

  /// No description provided for @openedKeepsDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Keeps opened (days)'**
  String get openedKeepsDaysLabel;

  /// No description provided for @openedExpiresOn.
  ///
  /// In en, this message translates to:
  /// **'Once opened it expires on {date}'**
  String openedExpiresOn(String date, String day);

  /// No description provided for @editProductLink.
  ///
  /// In en, this message translates to:
  /// **'Edit the product (name, brand, shape…)'**
  String get editProductLink;

  /// No description provided for @editProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit the product'**
  String get editProductTitle;

  /// No description provided for @editProductLead.
  ///
  /// In en, this message translates to:
  /// **'Applies to every pack of {name}'**
  String editProductLead(String name);

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get productName;

  /// No description provided for @productBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get productBrand;

  /// No description provided for @productPackage.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get productPackage;

  /// No description provided for @productPackagePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. 500 g'**
  String get productPackagePlaceholder;

  /// No description provided for @productBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get productBarcode;

  /// No description provided for @keepsClosedDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Keeps closed (days)'**
  String get keepsClosedDaysLabel;

  /// No description provided for @keepsOpenedDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Keeps opened (days)'**
  String get keepsOpenedDaysLabel;

  /// No description provided for @packageShape.
  ///
  /// In en, this message translates to:
  /// **'Package shape'**
  String get packageShape;

  /// No description provided for @shapeJar.
  ///
  /// In en, this message translates to:
  /// **'Jar'**
  String get shapeJar;

  /// No description provided for @shapeBottle.
  ///
  /// In en, this message translates to:
  /// **'Bottle'**
  String get shapeBottle;

  /// No description provided for @shapeCan.
  ///
  /// In en, this message translates to:
  /// **'Can'**
  String get shapeCan;

  /// No description provided for @shapeBox.
  ///
  /// In en, this message translates to:
  /// **'Box'**
  String get shapeBox;

  /// No description provided for @shapeCarton.
  ///
  /// In en, this message translates to:
  /// **'Carton'**
  String get shapeCarton;

  /// No description provided for @shapeBag.
  ///
  /// In en, this message translates to:
  /// **'Bag'**
  String get shapeBag;

  /// No description provided for @shapeTray.
  ///
  /// In en, this message translates to:
  /// **'Tray'**
  String get shapeTray;

  /// No description provided for @shapeEggCarton.
  ///
  /// In en, this message translates to:
  /// **'Eggs'**
  String get shapeEggCarton;

  /// No description provided for @shapeGeneric.
  ///
  /// In en, this message translates to:
  /// **'Generic'**
  String get shapeGeneric;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get nameRequired;

  /// No description provided for @textTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long.'**
  String get textTooLong;

  /// No description provided for @barcodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'A barcode has 8, 12 or 13 digits.'**
  String get barcodeInvalid;

  /// No description provided for @barcodeRestricted.
  ///
  /// In en, this message translates to:
  /// **'This is a store code: it does not identify a product.'**
  String get barcodeRestricted;

  /// No description provided for @addButton.
  ///
  /// In en, this message translates to:
  /// **'+ Add'**
  String get addButton;

  /// No description provided for @addProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a product'**
  String get addProductTitle;

  /// No description provided for @addSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Name or barcode'**
  String get addSearchHint;

  /// No description provided for @addCatalogHeader.
  ///
  /// In en, this message translates to:
  /// **'Already at home'**
  String get addCatalogHeader;

  /// No description provided for @addSearchOff.
  ///
  /// In en, this message translates to:
  /// **'Search Open Food Facts'**
  String get addSearchOff;

  /// No description provided for @addOffSource.
  ///
  /// In en, this message translates to:
  /// **'Data from Open Food Facts (ODbL)'**
  String get addOffSource;

  /// No description provided for @addOffUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Open Food Facts cannot be reached right now'**
  String get addOffUnavailable;

  /// No description provided for @addOffNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing found on Open Food Facts.'**
  String get addOffNothing;

  /// No description provided for @addOffTooShort.
  ///
  /// In en, this message translates to:
  /// **'Type at least 3 letters to search Open Food Facts too.'**
  String get addOffTooShort;

  /// No description provided for @addSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching Open Food Facts…'**
  String get addSearching;

  /// No description provided for @addBarcodeHeader.
  ///
  /// In en, this message translates to:
  /// **'Barcode {code}'**
  String addBarcodeHeader(String code);

  /// No description provided for @addBarcodeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Open Food Facts does not know this barcode.'**
  String get addBarcodeNotFound;

  /// No description provided for @addNewByHand.
  ///
  /// In en, this message translates to:
  /// **'+ New product by hand'**
  String get addNewByHand;

  /// No description provided for @addNewProduct.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get addNewProduct;

  /// No description provided for @addHowMany.
  ///
  /// In en, this message translates to:
  /// **'How many packs'**
  String get addHowMany;

  /// No description provided for @placeLabel.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get placeLabel;

  /// No description provided for @addPlaceProposed.
  ///
  /// In en, this message translates to:
  /// **'Proposed: where you put it last time'**
  String get addPlaceProposed;

  /// No description provided for @addNoPlace.
  ///
  /// In en, this message translates to:
  /// **'There is no place to put it yet: add a place first.'**
  String get addNoPlace;

  /// No description provided for @addAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addAction;

  /// No description provided for @scanAction.
  ///
  /// In en, this message translates to:
  /// **'Scan a barcode'**
  String get scanAction;

  /// No description provided for @scannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan the code'**
  String get scannerTitle;

  /// No description provided for @scannerHint.
  ///
  /// In en, this message translates to:
  /// **'Frame the barcode'**
  String get scannerHint;

  /// No description provided for @scannerCodeRead.
  ///
  /// In en, this message translates to:
  /// **'Code read'**
  String get scannerCodeRead;

  /// No description provided for @scannerOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening the add page…'**
  String get scannerOpening;

  /// No description provided for @scannerByHand.
  ///
  /// In en, this message translates to:
  /// **'Type the code by hand'**
  String get scannerByHand;

  /// No description provided for @scannerTorch.
  ///
  /// In en, this message translates to:
  /// **'Torch'**
  String get scannerTorch;

  /// No description provided for @scannerDenied.
  ///
  /// In en, this message translates to:
  /// **'Comelo cannot use the camera. Allow it in the phone settings, or type the code by hand.'**
  String get scannerDenied;

  /// No description provided for @scannerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera cannot be used right now. Type the code by hand.'**
  String get scannerUnavailable;

  /// No description provided for @placesTitle.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get placesTitle;

  /// No description provided for @placesReorderBefore.
  ///
  /// In en, this message translates to:
  /// **'Drag'**
  String get placesReorderBefore;

  /// No description provided for @placesReorderAfter.
  ///
  /// In en, this message translates to:
  /// **'to change the order of the pad.'**
  String get placesReorderAfter;

  /// No description provided for @placeProductCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{empty} =1{1 product} other{{count} products}}'**
  String placeProductCount(int count);

  /// No description provided for @placeMove.
  ///
  /// In en, this message translates to:
  /// **'Move {name}'**
  String placeMove(String name);

  /// No description provided for @placeEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String placeEdit(String name);

  /// No description provided for @placeNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get placeNameLabel;

  /// No description provided for @placeTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get placeTypeLabel;

  /// No description provided for @placeTypeFridge.
  ///
  /// In en, this message translates to:
  /// **'Fridge'**
  String get placeTypeFridge;

  /// No description provided for @placeTypeFreezer.
  ///
  /// In en, this message translates to:
  /// **'Freezer'**
  String get placeTypeFreezer;

  /// No description provided for @placeTypePantry.
  ///
  /// In en, this message translates to:
  /// **'Pantry'**
  String get placeTypePantry;

  /// No description provided for @placeTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get placeTypeOther;

  /// No description provided for @placeNew.
  ///
  /// In en, this message translates to:
  /// **'+ New place'**
  String get placeNew;

  /// No description provided for @placeDeleteEmpty.
  ///
  /// In en, this message translates to:
  /// **'Only an empty place can be deleted: {name} has no products.'**
  String placeDeleteEmpty(String name);

  /// No description provided for @placeDeleteNotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Only an empty place can be deleted: first move or use the products in {name}.'**
  String placeDeleteNotEmpty(String name);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurity;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferences;

  /// No description provided for @settingsHouseholds.
  ///
  /// In en, this message translates to:
  /// **'Households'**
  String get settingsHouseholds;

  /// No description provided for @settingsSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'{name} · {email}'**
  String settingsSignedInAs(String name, String email);

  /// No description provided for @settingsSecuritySummary.
  ///
  /// In en, this message translates to:
  /// **'Password and two-factor authentication'**
  String get settingsSecuritySummary;

  /// No description provided for @settingsPreferencesSummary.
  ///
  /// In en, this message translates to:
  /// **'{language}, notifications at {time}'**
  String settingsPreferencesSummary(String language, String time);

  /// No description provided for @settingsPreferencesSummaryOff.
  ///
  /// In en, this message translates to:
  /// **'{language}, notifications off'**
  String settingsPreferencesSummaryOff(String language);

  /// No description provided for @settingsHouseholdsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No households} =1{1 household: {names}} other{{count} households: {names}}}'**
  String settingsHouseholdsSummary(int count, String names);

  /// No description provided for @settingsNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'The settings are not on this phone yet. Connect to the internet and open this page again.'**
  String get settingsNotLoaded;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get settingsSaved;

  /// No description provided for @settingsOffline.
  ///
  /// In en, this message translates to:
  /// **'Saving needs a connection. What you wrote is still here: try again when you are online.'**
  String get settingsOffline;

  /// No description provided for @settingsFailed.
  ///
  /// In en, this message translates to:
  /// **'The change was not saved. Try again.'**
  String get settingsFailed;

  /// No description provided for @settingsErrorName.
  ///
  /// In en, this message translates to:
  /// **'The name is not valid.'**
  String get settingsErrorName;

  /// No description provided for @settingsErrorEmail.
  ///
  /// In en, this message translates to:
  /// **'The email is not valid, or another account uses it.'**
  String get settingsErrorEmail;

  /// No description provided for @settingsErrorTimezone.
  ///
  /// In en, this message translates to:
  /// **'Choose a time zone from the list.'**
  String get settingsErrorTimezone;

  /// No description provided for @settingsErrorThreshold.
  ///
  /// In en, this message translates to:
  /// **'Choose a number of days from 1 to 30.'**
  String get settingsErrorThreshold;

  /// No description provided for @settingsErrorTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a time such as 08:00.'**
  String get settingsErrorTime;

  /// No description provided for @settingsErrorField.
  ///
  /// In en, this message translates to:
  /// **'This value is not valid.'**
  String get settingsErrorField;

  /// No description provided for @settingsProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsProfile;

  /// No description provided for @settingsEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get settingsEmail;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteAccountLead.
  ///
  /// In en, this message translates to:
  /// **'Delete your account and all of its resources. It is done on the Comelo website, which opens in the browser and asks for your password.'**
  String get settingsDeleteAccountLead;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacyLead.
  ///
  /// In en, this message translates to:
  /// **'How Comelo handles your data. The privacy policy opens in the browser.'**
  String get settingsPrivacyLead;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get settingsPassword;

  /// No description provided for @settingsPasswordLead.
  ///
  /// In en, this message translates to:
  /// **'Ensure your account is using a long, random password to stay secure.'**
  String get settingsPasswordLead;

  /// No description provided for @settingsChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get settingsChangePassword;

  /// No description provided for @settingsTwoFactor.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication'**
  String get settingsTwoFactor;

  /// No description provided for @settingsTwoFactorLead.
  ///
  /// In en, this message translates to:
  /// **'You will be prompted for a secure, random pin during login, which you can retrieve from the TOTP-supported application on your phone. It is turned on and managed on the website.'**
  String get settingsTwoFactorLead;

  /// No description provided for @settingsOpensInBrowser.
  ///
  /// In en, this message translates to:
  /// **'These pages open in the browser, on your server: {host}.'**
  String settingsOpensInBrowser(String host);

  /// No description provided for @settingsDayOrEvening.
  ///
  /// In en, this message translates to:
  /// **'Day or evening'**
  String get settingsDayOrEvening;

  /// No description provided for @settingsDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get settingsDay;

  /// No description provided for @settingsEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get settingsEvening;

  /// No description provided for @settingsAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get settingsAutomatic;

  /// No description provided for @settingsAppearanceLead.
  ///
  /// In en, this message translates to:
  /// **'Automatic follows the light or dark mode of your phone. The choice is saved on your account, is the same on the website and changes at once, without \"Save\".'**
  String get settingsAppearanceLead;

  /// No description provided for @settingsLanguageAndTime.
  ///
  /// In en, this message translates to:
  /// **'Language and time'**
  String get settingsLanguageAndTime;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageItalian.
  ///
  /// In en, this message translates to:
  /// **'Italiano'**
  String get settingsLanguageItalian;

  /// No description provided for @settingsTimezone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get settingsTimezone;

  /// No description provided for @settingsTimezoneHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to search, for example Europe/Rome. Today is worked out in this time zone.'**
  String get settingsTimezoneHint;

  /// No description provided for @settingsTimezoneSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get settingsTimezoneSearch;

  /// No description provided for @settingsTimezoneNone.
  ///
  /// In en, this message translates to:
  /// **'No time zone matches.'**
  String get settingsTimezoneNone;

  /// No description provided for @settingsTimezoneMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more: keep typing to narrow the list.} other{{count} more: keep typing to narrow the list.}}'**
  String settingsTimezoneMore(int count);

  /// No description provided for @settingsShowcase.
  ///
  /// In en, this message translates to:
  /// **'Showcase'**
  String get settingsShowcase;

  /// No description provided for @settingsShowcaseDays.
  ///
  /// In en, this message translates to:
  /// **'Days before the showcase'**
  String get settingsShowcaseDays;

  /// No description provided for @settingsShowcaseHint.
  ///
  /// In en, this message translates to:
  /// **'Items expiring within this many days (1 to 30) appear in the showcase.'**
  String get settingsShowcaseHint;

  /// No description provided for @settingsDaysUnit.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get settingsDaysUnit;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsLead.
  ///
  /// In en, this message translates to:
  /// **'Every morning, one notification for each household with what is expiring.'**
  String get settingsNotificationsLead;

  /// No description provided for @settingsDailyNotification.
  ///
  /// In en, this message translates to:
  /// **'Daily notification'**
  String get settingsDailyNotification;

  /// No description provided for @settingsNotificationTime.
  ///
  /// In en, this message translates to:
  /// **'Notification time'**
  String get settingsNotificationTime;

  /// No description provided for @settingsNotificationTimeHint.
  ///
  /// In en, this message translates to:
  /// **'In your time zone.'**
  String get settingsNotificationTimeHint;

  /// No description provided for @settingsNotificationScope.
  ///
  /// In en, this message translates to:
  /// **'What to notify about'**
  String get settingsNotificationScope;

  /// No description provided for @settingsScopeDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Expired, and expiring today or tomorrow'**
  String get settingsScopeDueSoon;

  /// No description provided for @settingsScopeThreshold.
  ///
  /// In en, this message translates to:
  /// **'Everything within the showcase days'**
  String get settingsScopeThreshold;

  /// No description provided for @settingsNotificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for Comelo in the settings of the phone.'**
  String get settingsNotificationsDenied;

  /// No description provided for @settingsOpenSystemSettings.
  ///
  /// In en, this message translates to:
  /// **'Open the phone settings'**
  String get settingsOpenSystemSettings;

  /// No description provided for @notificationChannelName.
  ///
  /// In en, this message translates to:
  /// **'Expiry reminders'**
  String get notificationChannelName;

  /// No description provided for @notificationExpired.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 expired} other{{count} expired}}'**
  String notificationExpired(int count);

  /// No description provided for @notificationToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 today} other{{count} today}}'**
  String notificationToday(int count);

  /// No description provided for @notificationTomorrow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 tomorrow} other{{count} tomorrow}}'**
  String notificationTomorrow(int count);

  /// No description provided for @notificationLater.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 later} other{{count} later}}'**
  String notificationLater(int count);

  /// No description provided for @notificationSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get notificationSeparator;

  /// No description provided for @householdsYours.
  ///
  /// In en, this message translates to:
  /// **'Your households'**
  String get householdsYours;

  /// No description provided for @householdsLead.
  ///
  /// In en, this message translates to:
  /// **'Tap a household to see its members, invitations and notifications.'**
  String get householdsLead;

  /// No description provided for @householdsNone.
  ///
  /// In en, this message translates to:
  /// **'You do not belong to any household yet. Create one below, or open an invitation link.'**
  String get householdsNone;

  /// No description provided for @householdsNew.
  ///
  /// In en, this message translates to:
  /// **'+ New household'**
  String get householdsNew;

  /// No description provided for @householdsJoinHint.
  ///
  /// In en, this message translates to:
  /// **'To join someone else\'s household, open the invitation link they sent you.'**
  String get householdsJoinHint;

  /// No description provided for @householdRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get householdRoleOwner;

  /// No description provided for @householdRoleMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get householdRoleMember;

  /// No description provided for @householdMemberCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String householdMemberCount(int count);

  /// No description provided for @householdSummary.
  ///
  /// In en, this message translates to:
  /// **'{role} · {members}'**
  String householdSummary(String role, String members);

  /// No description provided for @householdNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New household'**
  String get householdNewTitle;

  /// No description provided for @householdName.
  ///
  /// In en, this message translates to:
  /// **'Household name'**
  String get householdName;

  /// No description provided for @householdCreate.
  ///
  /// In en, this message translates to:
  /// **'Create the household'**
  String get householdCreate;

  /// No description provided for @householdCreateFirst.
  ///
  /// In en, this message translates to:
  /// **'Create your first household'**
  String get householdCreateFirst;

  /// No description provided for @householdNameSection.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get householdNameSection;

  /// No description provided for @householdMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get householdMembers;

  /// No description provided for @householdYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get householdYou;

  /// No description provided for @householdMemberSince.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String householdMemberSince(String date);

  /// No description provided for @householdOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the owner can rename the household, invite and remove members.'**
  String get householdOwnerOnly;

  /// No description provided for @householdMakeOwner.
  ///
  /// In en, this message translates to:
  /// **'Make owner'**
  String get householdMakeOwner;

  /// No description provided for @householdRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get householdRemove;

  /// No description provided for @householdInvitations.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get householdInvitations;

  /// No description provided for @householdInvitationsLead.
  ///
  /// In en, this message translates to:
  /// **'Create a link and send it to the person you want to invite: it works once and expires after 7 days.'**
  String get householdInvitationsLead;

  /// No description provided for @householdInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite someone'**
  String get householdInvite;

  /// No description provided for @householdInviteText.
  ///
  /// In en, this message translates to:
  /// **'Join {household} on Comelo: {url}'**
  String householdInviteText(String household, String url);

  /// No description provided for @householdPendingInvitation.
  ///
  /// In en, this message translates to:
  /// **'Pending invitation'**
  String get householdPendingInvitation;

  /// No description provided for @householdInvitationExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires on {date} at {time}'**
  String householdInvitationExpires(String date, String time);

  /// No description provided for @householdCancelInvitation.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get householdCancelInvitation;

  /// No description provided for @householdMute.
  ///
  /// In en, this message translates to:
  /// **'Mute notifications for this household'**
  String get householdMute;

  /// No description provided for @householdMuteHint.
  ///
  /// In en, this message translates to:
  /// **'Only you are affected; the other members keep theirs.'**
  String get householdMuteHint;

  /// No description provided for @householdLeaveOrDelete.
  ///
  /// In en, this message translates to:
  /// **'Leave or delete'**
  String get householdLeaveOrDelete;

  /// No description provided for @householdLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave household'**
  String get householdLeave;

  /// No description provided for @householdDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete household'**
  String get householdDelete;

  /// No description provided for @householdDeleteLast.
  ///
  /// In en, this message translates to:
  /// **'Delete the household'**
  String get householdDeleteLast;

  /// No description provided for @householdLastMember.
  ///
  /// In en, this message translates to:
  /// **'You are the only member, so you cannot leave. Use \"Delete the household\" instead.'**
  String get householdLastMember;

  /// No description provided for @householdMemberLeaveLead.
  ///
  /// In en, this message translates to:
  /// **'You lose access to everything in it. To come back you need a new invitation.'**
  String get householdMemberLeaveLead;

  /// No description provided for @householdNextOwner.
  ///
  /// In en, this message translates to:
  /// **'If you leave, the new owner will be: {name}.'**
  String householdNextOwner(String name);

  /// No description provided for @householdLeaveQuestion.
  ///
  /// In en, this message translates to:
  /// **'Leave this household?'**
  String get householdLeaveQuestion;

  /// No description provided for @householdLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Leave {household}? You lose access to everything in it.'**
  String householdLeaveBody(String household);

  /// No description provided for @householdLeaveBodyOwner.
  ///
  /// In en, this message translates to:
  /// **'Leave {household}? You lose access to everything in it. {name} becomes the owner.'**
  String householdLeaveBodyOwner(String household, String name);

  /// No description provided for @householdDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this household?'**
  String get householdDeleteQuestion;

  /// No description provided for @householdDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Delete {household}? All its members lose access and everything in it is deleted. This cannot be undone.'**
  String householdDeleteBody(String household);

  /// No description provided for @householdRemoveQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove this member?'**
  String get householdRemoveQuestion;

  /// No description provided for @householdRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from {household}? They lose access to everything in it.'**
  String householdRemoveBody(String name, String household);

  /// No description provided for @householdMakeOwnerQuestion.
  ///
  /// In en, this message translates to:
  /// **'Make this person the owner?'**
  String get householdMakeOwnerQuestion;

  /// No description provided for @householdMakeOwnerBody.
  ///
  /// In en, this message translates to:
  /// **'Make {name} the owner of {household}? You become a regular member and cannot undo it yourself.'**
  String householdMakeOwnerBody(String name, String household);

  /// No description provided for @householdOffline.
  ///
  /// In en, this message translates to:
  /// **'This needs a connection. Nothing has changed: try again when you are online.'**
  String get householdOffline;

  /// No description provided for @householdFailed.
  ///
  /// In en, this message translates to:
  /// **'It did not work, and nothing has changed. Try again.'**
  String get householdFailed;

  /// No description provided for @householdLoadOffline.
  ///
  /// In en, this message translates to:
  /// **'The members can be seen only with a connection.'**
  String get householdLoadOffline;

  /// No description provided for @householdNotMember.
  ///
  /// In en, this message translates to:
  /// **'You are no longer a member of this household.'**
  String get householdNotMember;

  /// No description provided for @householdForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only the owner of the household can do this.'**
  String get householdForbidden;

  /// No description provided for @householdErrorName.
  ///
  /// In en, this message translates to:
  /// **'The name is not valid.'**
  String get householdErrorName;

  /// No description provided for @householdInvitationGone.
  ///
  /// In en, this message translates to:
  /// **'This invitation is no longer valid.'**
  String get householdInvitationGone;

  /// No description provided for @householdMemberGone.
  ///
  /// In en, this message translates to:
  /// **'This person is no longer a member of the household.'**
  String get householdMemberGone;

  /// No description provided for @householdNoLongerOwner.
  ///
  /// In en, this message translates to:
  /// **'You are no longer the owner of this household.'**
  String get householdNoLongerOwner;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @inviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation'**
  String get inviteTitle;

  /// No description provided for @inviteFrom.
  ///
  /// In en, this message translates to:
  /// **'{inviter} invited you to join {household}.'**
  String inviteFrom(String inviter, String household);

  /// No description provided for @inviteToJoin.
  ///
  /// In en, this message translates to:
  /// **'You are invited to join {household}.'**
  String inviteToJoin(String household);

  /// No description provided for @inviteJoin.
  ///
  /// In en, this message translates to:
  /// **'Join the household'**
  String get inviteJoin;

  /// No description provided for @inviteNeedsAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in, or create an account, to join.'**
  String get inviteNeedsAccount;

  /// No description provided for @inviteInvalid.
  ///
  /// In en, this message translates to:
  /// **'This invitation has expired or is no longer valid.'**
  String get inviteInvalid;

  /// No description provided for @inviteAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'You are already a member of this household.'**
  String get inviteAlreadyMember;

  /// No description provided for @inviteOffline.
  ///
  /// In en, this message translates to:
  /// **'Opening an invitation needs a connection. Try again when you are online.'**
  String get inviteOffline;

  /// No description provided for @pieceJar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{jar} other{jars}}'**
  String pieceJar(int count);

  /// No description provided for @pieceBottle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{bottle} other{bottles}}'**
  String pieceBottle(int count);

  /// No description provided for @pieceCan.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{can} other{cans}}'**
  String pieceCan(int count);

  /// No description provided for @piecePiece.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{piece} other{pieces}}'**
  String piecePiece(int count);

  /// No description provided for @pieceAmountOf.
  ///
  /// In en, this message translates to:
  /// **'{amount} of {quantity}'**
  String pieceAmountOf(String amount, String quantity);

  /// No description provided for @addPackages.
  ///
  /// In en, this message translates to:
  /// **'Packs'**
  String get addPackages;

  /// No description provided for @unitsInEach.
  ///
  /// In en, this message translates to:
  /// **'{pieces} in each'**
  String unitsInEach(String pieces);

  /// No description provided for @addTotal.
  ///
  /// In en, this message translates to:
  /// **'Adds {amount}'**
  String addTotal(String amount);

  /// No description provided for @addIsMultipack.
  ///
  /// In en, this message translates to:
  /// **'Is it a multipack?'**
  String get addIsMultipack;

  /// No description provided for @piecesPerPack.
  ///
  /// In en, this message translates to:
  /// **'{pieces} per pack'**
  String piecesPerPack(String pieces);

  /// No description provided for @piecesPerPackageEditHint.
  ///
  /// In en, this message translates to:
  /// **'Applies to what you add or split from now on; what is already in the pantry stays as it is.'**
  String get piecesPerPackageEditHint;

  /// No description provided for @countsPacksOf.
  ///
  /// In en, this message translates to:
  /// **'Counts packs (of {count} {pieces})'**
  String countsPacksOf(int count, String pieces);

  /// No description provided for @splitInto.
  ///
  /// In en, this message translates to:
  /// **'Split into {pieces}'**
  String splitInto(String pieces);

  /// No description provided for @splitQuestion.
  ///
  /// In en, this message translates to:
  /// **'Split into {pieces}?'**
  String splitQuestion(String pieces);

  /// No description provided for @splitLead.
  ///
  /// In en, this message translates to:
  /// **'Each package of {name} becomes {count} {pieces}. This cannot be undone.'**
  String splitLead(String name, int count, String pieces);

  /// No description provided for @splitLeadOpened.
  ///
  /// In en, this message translates to:
  /// **'The open package of {name} becomes {count} {pieces}: 1 in use and {rest} still closed.'**
  String splitLeadOpened(String name, int count, String pieces, int rest);

  /// No description provided for @splitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get splitConfirm;

  /// No description provided for @discardLeadPieces.
  ///
  /// In en, this message translates to:
  /// **'Throw away {amount} of {name}.'**
  String discardLeadPieces(String amount, String name);

  /// No description provided for @noticeAlreadySplit.
  ///
  /// In en, this message translates to:
  /// **'This was already split.'**
  String get noticeAlreadySplit;

  /// No description provided for @noticeInsufficientPieces.
  ///
  /// In en, this message translates to:
  /// **'Fewer {pieces} were left than that: the rest had already been taken.'**
  String noticeInsufficientPieces(String pieces);

  /// No description provided for @noticeAlreadyOpenedPieces.
  ///
  /// In en, this message translates to:
  /// **'This product is already open.'**
  String get noticeAlreadyOpenedPieces;

  /// No description provided for @noticeNotOpenedPieces.
  ///
  /// In en, this message translates to:
  /// **'This product is not open.'**
  String get noticeNotOpenedPieces;

  /// No description provided for @editItemPiecesTitle.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get editItemPiecesTitle;

  /// No description provided for @saveDates.
  ///
  /// In en, this message translates to:
  /// **'Save the dates'**
  String get saveDates;

  /// No description provided for @openedProduct.
  ///
  /// In en, this message translates to:
  /// **'Opened product'**
  String get openedProduct;

  /// No description provided for @useSomeLeadPieces.
  ///
  /// In en, this message translates to:
  /// **'The product will be marked as open. How many days does it keep once opened?'**
  String get useSomeLeadPieces;

  /// No description provided for @moveHintPieces.
  ///
  /// In en, this message translates to:
  /// **'Tapping a place moves the product and closes the sheet.'**
  String get moveHintPieces;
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
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
