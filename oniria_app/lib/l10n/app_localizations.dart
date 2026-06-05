import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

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
    Locale('es'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Oniria'**
  String get appName;

  /// No description provided for @subtitle.
  ///
  /// In en, this message translates to:
  /// **'Where words dream'**
  String get subtitle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get register;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @alreadyAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyAccount;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @entries.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get entries;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @yourWrittenDreams.
  ///
  /// In en, this message translates to:
  /// **'Your written dreams.'**
  String get yourWrittenDreams;

  /// No description provided for @yourWritingRhythm.
  ///
  /// In en, this message translates to:
  /// **'Your writing rhythm.'**
  String get yourWritingRhythm;

  /// No description provided for @languageAndAccount.
  ///
  /// In en, this message translates to:
  /// **'Language and account options.'**
  String get languageAndAccount;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @newEntry.
  ///
  /// In en, this message translates to:
  /// **'New Entry'**
  String get newEntry;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit Entry'**
  String get editEntry;

  /// No description provided for @entry.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get entry;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @genre.
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get genre;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @writeYourDream.
  ///
  /// In en, this message translates to:
  /// **'Write your dream...'**
  String get writeYourDream;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @noEntries.
  ///
  /// In en, this message translates to:
  /// **'No entries yet.'**
  String get noEntries;

  /// No description provided for @lastEntry.
  ///
  /// In en, this message translates to:
  /// **'Last Entry'**
  String get lastEntry;

  /// No description provided for @recentEntries.
  ///
  /// In en, this message translates to:
  /// **'Recent Entries'**
  String get recentEntries;

  /// No description provided for @favoriteGenre.
  ///
  /// In en, this message translates to:
  /// **'Favorite Genre'**
  String get favoriteGenre;

  /// No description provided for @words.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get words;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @searchEntries.
  ///
  /// In en, this message translates to:
  /// **'Search by title or text...'**
  String get searchEntries;

  /// No description provided for @noEntriesFound.
  ///
  /// In en, this message translates to:
  /// **'No entries found.'**
  String get noEntriesFound;

  /// No description provided for @noneYet.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get noneYet;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'The server could not be reached. Check your connection.'**
  String get networkError;

  /// No description provided for @timeoutError.
  ///
  /// In en, this message translates to:
  /// **'The request took too long. Please try again.'**
  String get timeoutError;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get sessionExpired;

  /// No description provided for @invalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The server returned an invalid response.'**
  String get invalidResponse;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'The server returned an error.'**
  String get serverError;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred.'**
  String get genericError;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get requiredField;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'The password must contain at least 8 characters.'**
  String get passwordMinLength;

  /// No description provided for @nameMinLength.
  ///
  /// In en, this message translates to:
  /// **'The name must contain at least 2 characters.'**
  String get nameMinLength;

  /// No description provided for @nameTooLong.
  ///
  /// In en, this message translates to:
  /// **'The name cannot exceed 100 characters.'**
  String get nameTooLong;

  /// No description provided for @emailTooLong.
  ///
  /// In en, this message translates to:
  /// **'The email address cannot exceed 254 characters.'**
  String get emailTooLong;

  /// No description provided for @passwordTooLong.
  ///
  /// In en, this message translates to:
  /// **'The password cannot exceed 72 characters.'**
  String get passwordTooLong;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not log in.'**
  String get loginFailed;

  /// No description provided for @registerSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account created. You can now log in.'**
  String get registerSuccess;

  /// No description provided for @registerFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the account.'**
  String get registerFailed;

  /// No description provided for @noStatsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No statistics are available.'**
  String get noStatsAvailable;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @poetry.
  ///
  /// In en, this message translates to:
  /// **'Poetry'**
  String get poetry;

  /// No description provided for @tale.
  ///
  /// In en, this message translates to:
  /// **'Tale'**
  String get tale;

  /// No description provided for @thought.
  ///
  /// In en, this message translates to:
  /// **'Thought'**
  String get thought;

  /// No description provided for @tagsHint.
  ///
  /// In en, this message translates to:
  /// **'Tags separated by commas'**
  String get tagsHint;

  /// No description provided for @entrySaved.
  ///
  /// In en, this message translates to:
  /// **'Entry saved.'**
  String get entrySaved;

  /// No description provided for @entryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Entry updated.'**
  String get entryUpdated;

  /// No description provided for @entryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted.'**
  String get entryDeleted;

  /// No description provided for @errorSavingEntry.
  ///
  /// In en, this message translates to:
  /// **'Could not save the entry.'**
  String get errorSavingEntry;

  /// No description provided for @errorDeletingEntry.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the entry.'**
  String get errorDeletingEntry;

  /// No description provided for @deleteEntryQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete entry?'**
  String get deleteEntryQuestion;

  /// No description provided for @deleteEntryWarning.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get deleteEntryWarning;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @chooseImage.
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get chooseImage;

  /// No description provided for @removeImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get removeImage;

  /// No description provided for @imageUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'The image could not be uploaded.'**
  String get imageUploadFailed;

  /// No description provided for @unsavedChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved changes?'**
  String get unsavedChanges;

  /// No description provided for @unsavedChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'Your latest changes will be lost.'**
  String get unsavedChangesMessage;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @selectGenre.
  ///
  /// In en, this message translates to:
  /// **'Select a genre'**
  String get selectGenre;

  /// No description provided for @genresUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Genres could not be loaded.'**
  String get genresUnavailable;

  /// No description provided for @imageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The selected image is larger than 10 MB.'**
  String get imageTooLarge;

  /// No description provided for @titleTooLong.
  ///
  /// In en, this message translates to:
  /// **'The title cannot exceed 255 characters.'**
  String get titleTooLong;

  /// No description provided for @textTooLong.
  ///
  /// In en, this message translates to:
  /// **'The text cannot exceed 100,000 characters.'**
  String get textTooLong;

  /// No description provided for @tooManyTags.
  ///
  /// In en, this message translates to:
  /// **'You can add up to 20 tags.'**
  String get tooManyTags;

  /// No description provided for @tagTooLong.
  ///
  /// In en, this message translates to:
  /// **'Each tag can contain up to 50 characters.'**
  String get tagTooLong;

  /// No description provided for @draftRestored.
  ///
  /// In en, this message translates to:
  /// **'Your saved draft was restored.'**
  String get draftRestored;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @configurationError.
  ///
  /// In en, this message translates to:
  /// **'Configuration error'**
  String get configurationError;

  /// No description provided for @configurationMessage.
  ///
  /// In en, this message translates to:
  /// **'The app cannot connect because API_BASE_URL is not configured correctly.'**
  String get configurationMessage;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @entryCalendarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your entries organized by date.'**
  String get entryCalendarSubtitle;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @selectMarkedDay.
  ///
  /// In en, this message translates to:
  /// **'Select a marked day to see its entries.'**
  String get selectMarkedDay;

  /// No description provided for @noEntriesThisDay.
  ///
  /// In en, this message translates to:
  /// **'No entries for this day.'**
  String get noEntriesThisDay;

  /// No description provided for @entriesForDate.
  ///
  /// In en, this message translates to:
  /// **'Entries for {date}'**
  String entriesForDate(String date);

  /// No description provided for @advancedFilters.
  ///
  /// In en, this message translates to:
  /// **'Advanced filters'**
  String get advancedFilters;

  /// No description provided for @titleContains.
  ///
  /// In en, this message translates to:
  /// **'Title contains'**
  String get titleContains;

  /// No description provided for @textContains.
  ///
  /// In en, this message translates to:
  /// **'Text contains'**
  String get textContains;

  /// No description provided for @tagContains.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get tagContains;

  /// No description provided for @dateFrom.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get dateFrom;

  /// No description provided for @dateTo.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get dateTo;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get chooseDate;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get applyFilters;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @exportEntries.
  ///
  /// In en, this message translates to:
  /// **'Export entries'**
  String get exportEntries;

  /// No description provided for @exportScope.
  ///
  /// In en, this message translates to:
  /// **'What to export'**
  String get exportScope;

  /// No description provided for @exportSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected entries'**
  String get exportSelected;

  /// No description provided for @exportVisible.
  ///
  /// In en, this message translates to:
  /// **'Visible entries'**
  String get exportVisible;

  /// No description provided for @exportAll.
  ///
  /// In en, this message translates to:
  /// **'Full history'**
  String get exportAll;

  /// No description provided for @exportFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get exportFormat;

  /// No description provided for @exportTxt.
  ///
  /// In en, this message translates to:
  /// **'TXT'**
  String get exportTxt;

  /// No description provided for @exportJson.
  ///
  /// In en, this message translates to:
  /// **'JSON'**
  String get exportJson;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get exportPdf;

  /// No description provided for @selectedEntriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedEntriesCount(int count);

  /// No description provided for @noEntriesToExport.
  ///
  /// In en, this message translates to:
  /// **'There are no entries to export.'**
  String get noEntriesToExport;

  /// No description provided for @exportReady.
  ///
  /// In en, this message translates to:
  /// **'Export ready.'**
  String get exportReady;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export.'**
  String get exportFailed;

  /// No description provided for @savedDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'You have a saved draft'**
  String get savedDraftTitle;

  /// No description provided for @savedDraftMessage.
  ///
  /// In en, this message translates to:
  /// **'You can keep editing where you left off or discard it to start fresh.'**
  String get savedDraftMessage;

  /// No description provided for @continueEditing.
  ///
  /// In en, this message translates to:
  /// **'Continue editing'**
  String get continueEditing;

  /// No description provided for @discardDraft.
  ///
  /// In en, this message translates to:
  /// **'Discard draft'**
  String get discardDraft;

  /// No description provided for @inspirationPrompt.
  ///
  /// In en, this message translates to:
  /// **'Writing idea'**
  String get inspirationPrompt;

  /// No description provided for @anotherPrompt.
  ///
  /// In en, this message translates to:
  /// **'Another question'**
  String get anotherPrompt;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @reminderDescription.
  ///
  /// In en, this message translates to:
  /// **'Enable a daily reminder to write a new entry.'**
  String get reminderDescription;

  /// No description provided for @dailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get dailyReminder;

  /// No description provided for @reminderDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get reminderDisabled;

  /// No description provided for @reminderAt.
  ///
  /// In en, this message translates to:
  /// **'I\'ll remind you at {time}'**
  String reminderAt(String time);

  /// No description provided for @chooseReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Choose time'**
  String get chooseReminderTime;

  /// No description provided for @reminderPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Could not enable it. Check notification permissions.'**
  String get reminderPermissionDenied;

  /// No description provided for @reminderUpdated.
  ///
  /// In en, this message translates to:
  /// **'Reminder updated.'**
  String get reminderUpdated;

  /// No description provided for @reminderNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Oniria'**
  String get reminderNotificationTitle;

  /// No description provided for @reminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'This is a good moment to write in your journal.'**
  String get reminderNotificationBody;

  /// No description provided for @remindersUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Local reminders are available on Android, iOS and macOS.'**
  String get remindersUnsupported;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @appLockEnabled.
  ///
  /// In en, this message translates to:
  /// **'PIN protection is enabled.'**
  String get appLockEnabled;

  /// No description provided for @appLockDisabled.
  ///
  /// In en, this message translates to:
  /// **'Enable a PIN to protect your private text.'**
  String get appLockDisabled;

  /// No description provided for @enablePin.
  ///
  /// In en, this message translates to:
  /// **'Enable PIN'**
  String get enablePin;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @disableAppLock.
  ///
  /// In en, this message translates to:
  /// **'Disable app lock'**
  String get disableAppLock;

  /// No description provided for @disableAppLockMessage.
  ///
  /// In en, this message translates to:
  /// **'The app will stop asking for PIN or biometrics when opened.'**
  String get disableAppLockMessage;

  /// No description provided for @disable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get disable;

  /// No description provided for @biometricUnlock.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock'**
  String get biometricUnlock;

  /// No description provided for @biometricUnlockDescription.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint or Face ID when supported by this device.'**
  String get biometricUnlockDescription;

  /// No description provided for @biometricUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Biometrics are not available on this device.'**
  String get biometricUnavailable;

  /// No description provided for @pinMustHaveFourDigits.
  ///
  /// In en, this message translates to:
  /// **'The PIN must contain 4 digits.'**
  String get pinMustHaveFourDigits;

  /// No description provided for @pinsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs do not match.'**
  String get pinsDoNotMatch;

  /// No description provided for @createPin.
  ///
  /// In en, this message translates to:
  /// **'Create PIN'**
  String get createPin;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get enterPin;

  /// No description provided for @confirmPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get confirmPin;

  /// No description provided for @invalidPin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN.'**
  String get invalidPin;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Oniria locked'**
  String get locked;

  /// No description provided for @unlockToContinue.
  ///
  /// In en, this message translates to:
  /// **'Unlock to continue.'**
  String get unlockToContinue;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @unlockWithBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Use biometrics'**
  String get unlockWithBiometrics;

  /// No description provided for @currentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get currentStreak;

  /// No description provided for @maxStreak.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get maxStreak;

  /// No description provided for @wordsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Words this week'**
  String get wordsThisWeek;

  /// No description provided for @wordsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Words this month'**
  String get wordsThisMonth;

  /// No description provided for @mostActiveWeekday.
  ///
  /// In en, this message translates to:
  /// **'Most active day'**
  String get mostActiveWeekday;

  /// No description provided for @mostUsedGenreInPeriod.
  ///
  /// In en, this message translates to:
  /// **'Most used genre'**
  String get mostUsedGenreInPeriod;

  /// No description provided for @averageWords.
  ///
  /// In en, this message translates to:
  /// **'Average words'**
  String get averageWords;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get period;

  /// No description provided for @clearPeriod.
  ///
  /// In en, this message translates to:
  /// **'Clear period'**
  String get clearPeriod;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;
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
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
