// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Oniria';

  @override
  String get subtitle => 'Where words dream';

  @override
  String get login => 'Login';

  @override
  String get register => 'Create account';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get language => 'Language';

  @override
  String get name => 'Name';

  @override
  String get alreadyAccount => 'Already have an account?';

  @override
  String get home => 'Home';

  @override
  String get entries => 'Entries';

  @override
  String get stats => 'Stats';

  @override
  String get settings => 'Settings';

  @override
  String get welcome => 'Welcome';

  @override
  String get yourWrittenDreams => 'Your written dreams.';

  @override
  String get yourWritingRhythm => 'Your writing rhythm.';

  @override
  String get languageAndAccount => 'Language and account options.';

  @override
  String get logout => 'Logout';

  @override
  String get newEntry => 'New Entry';

  @override
  String get editEntry => 'Edit Entry';

  @override
  String get entry => 'Entry';

  @override
  String get title => 'Title';

  @override
  String get genre => 'Genre';

  @override
  String get tags => 'Tags';

  @override
  String get writeYourDream => 'Write your dream...';

  @override
  String get save => 'Save';

  @override
  String get update => 'Update';

  @override
  String get noEntries => 'No entries yet.';

  @override
  String get lastEntry => 'Last Entry';

  @override
  String get recentEntries => 'Recent Entries';

  @override
  String get favoriteGenre => 'Favorite Genre';

  @override
  String get words => 'Words';

  @override
  String get account => 'Account';

  @override
  String get nameLabel => 'Name';

  @override
  String get emailLabel => 'Email';

  @override
  String get favorites => 'Favorites';

  @override
  String get all => 'All';

  @override
  String get searchEntries => 'Search by title or text...';

  @override
  String get noEntriesFound => 'No entries found.';

  @override
  String get noneYet => 'None yet';

  @override
  String get retry => 'Retry';

  @override
  String get refresh => 'Refresh';

  @override
  String get loading => 'Loading...';

  @override
  String get networkError =>
      'The server could not be reached. Check your connection.';

  @override
  String get timeoutError => 'The request took too long. Please try again.';

  @override
  String get sessionExpired => 'Your session has expired. Please log in again.';

  @override
  String get invalidResponse => 'The server returned an invalid response.';

  @override
  String get serverError => 'The server returned an error.';

  @override
  String get genericError => 'An unexpected error occurred.';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get requiredField => 'This field is required.';

  @override
  String get passwordMinLength =>
      'The password must contain at least 8 characters.';

  @override
  String get nameMinLength => 'The name must contain at least 2 characters.';

  @override
  String get nameTooLong => 'The name cannot exceed 100 characters.';

  @override
  String get emailTooLong => 'The email address cannot exceed 254 characters.';

  @override
  String get passwordTooLong => 'The password cannot exceed 72 characters.';

  @override
  String get loginFailed => 'Could not log in.';

  @override
  String get registerSuccess => 'Account created. You can now log in.';

  @override
  String get registerFailed => 'Could not create the account.';

  @override
  String get noStatsAvailable => 'No statistics are available.';

  @override
  String get unknown => 'Unknown';

  @override
  String get poetry => 'Poetry';

  @override
  String get tale => 'Tale';

  @override
  String get thought => 'Thought';

  @override
  String get tagsHint => 'Tags separated by commas';

  @override
  String get entrySaved => 'Entry saved.';

  @override
  String get entryUpdated => 'Entry updated.';

  @override
  String get entryDeleted => 'Entry deleted.';

  @override
  String get errorSavingEntry => 'Could not save the entry.';

  @override
  String get errorDeletingEntry => 'Could not delete the entry.';

  @override
  String get deleteEntryQuestion => 'Delete entry?';

  @override
  String get deleteEntryWarning => 'This action cannot be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get chooseImage => 'Choose image';

  @override
  String get removeImage => 'Remove image';

  @override
  String get imageUploadFailed => 'The image could not be uploaded.';

  @override
  String get unsavedChanges => 'Discard unsaved changes?';

  @override
  String get unsavedChangesMessage => 'Your latest changes will be lost.';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get selectGenre => 'Select a genre';

  @override
  String get genresUnavailable => 'Genres could not be loaded.';

  @override
  String get imageTooLarge => 'The selected image is larger than 10 MB.';

  @override
  String get titleTooLong => 'The title cannot exceed 255 characters.';

  @override
  String get textTooLong => 'The text cannot exceed 100,000 characters.';

  @override
  String get tooManyTags => 'You can add up to 20 tags.';

  @override
  String get tagTooLong => 'Each tag can contain up to 50 characters.';

  @override
  String get draftRestored => 'Your saved draft was restored.';

  @override
  String get loadMore => 'Load more';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get configurationError => 'Configuration error';

  @override
  String get configurationMessage =>
      'The app cannot connect because API_BASE_URL is not configured correctly.';

  @override
  String get calendar => 'Calendar';

  @override
  String get entryCalendarSubtitle => 'Your entries organized by date.';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get selectMarkedDay => 'Select a marked day to see its entries.';

  @override
  String get noEntriesThisDay => 'No entries for this day.';

  @override
  String entriesForDate(String date) {
    return 'Entries for $date';
  }

  @override
  String get advancedFilters => 'Advanced filters';

  @override
  String get titleContains => 'Title contains';

  @override
  String get textContains => 'Text contains';

  @override
  String get tagContains => 'Tag';

  @override
  String get dateFrom => 'Start date';

  @override
  String get dateTo => 'End date';

  @override
  String get chooseDate => 'Choose date';

  @override
  String get clearDate => 'Clear date';

  @override
  String get applyFilters => 'Apply filters';

  @override
  String get export => 'Export';

  @override
  String get exportEntries => 'Export entries';

  @override
  String get exportScope => 'What to export';

  @override
  String get exportSelected => 'Selected entries';

  @override
  String get exportVisible => 'Visible entries';

  @override
  String get exportAll => 'Full history';

  @override
  String get exportFormat => 'Format';

  @override
  String get exportTxt => 'TXT';

  @override
  String get exportJson => 'JSON';

  @override
  String get exportPdf => 'PDF';

  @override
  String selectedEntriesCount(int count) {
    return '$count selected';
  }

  @override
  String get noEntriesToExport => 'There are no entries to export.';

  @override
  String get exportReady => 'Export ready.';

  @override
  String get exportFailed => 'Could not export.';

  @override
  String get savedDraftTitle => 'You have a saved draft';

  @override
  String get savedDraftMessage =>
      'You can keep editing where you left off or discard it to start fresh.';

  @override
  String get continueEditing => 'Continue editing';

  @override
  String get discardDraft => 'Discard draft';

  @override
  String get inspirationPrompt => 'Writing idea';

  @override
  String get anotherPrompt => 'Another question';

  @override
  String get reminders => 'Reminders';

  @override
  String get reminderDescription =>
      'Enable a daily reminder to write a new entry.';

  @override
  String get dailyReminder => 'Daily reminder';

  @override
  String get reminderDisabled => 'Disabled';

  @override
  String reminderAt(String time) {
    return 'I\'ll remind you at $time';
  }

  @override
  String get chooseReminderTime => 'Choose time';

  @override
  String get reminderPermissionDenied =>
      'Could not enable it. Check notification permissions.';

  @override
  String get reminderUpdated => 'Reminder updated.';

  @override
  String get reminderNotificationTitle => 'Oniria';

  @override
  String get reminderNotificationBody =>
      'This is a good moment to write in your journal.';

  @override
  String get remindersUnsupported =>
      'Local reminders are available on Android, iOS and macOS.';

  @override
  String get security => 'Security';

  @override
  String get appLockEnabled => 'PIN protection is enabled.';

  @override
  String get appLockDisabled => 'Enable a PIN to protect your private text.';

  @override
  String get enablePin => 'Enable PIN';

  @override
  String get changePin => 'Change PIN';

  @override
  String get disableAppLock => 'Disable app lock';

  @override
  String get disableAppLockMessage =>
      'The app will stop asking for PIN or biometrics when opened.';

  @override
  String get disable => 'Disable';

  @override
  String get biometricUnlock => 'Biometric unlock';

  @override
  String get biometricUnlockDescription =>
      'Use fingerprint or Face ID when supported by this device.';

  @override
  String get biometricUnavailable =>
      'Biometrics are not available on this device.';

  @override
  String get pinMustHaveFourDigits => 'The PIN must contain 4 digits.';

  @override
  String get pinsDoNotMatch => 'The PINs do not match.';

  @override
  String get createPin => 'Create PIN';

  @override
  String get enterPin => 'Enter your PIN';

  @override
  String get confirmPin => 'Confirm PIN';

  @override
  String get invalidPin => 'Incorrect PIN.';

  @override
  String get locked => 'Oniria locked';

  @override
  String get unlockToContinue => 'Unlock to continue.';

  @override
  String get unlock => 'Unlock';

  @override
  String get unlockWithBiometrics => 'Use biometrics';

  @override
  String get currentStreak => 'Current streak';

  @override
  String get maxStreak => 'Best streak';

  @override
  String get wordsThisWeek => 'Words this week';

  @override
  String get wordsThisMonth => 'Words this month';

  @override
  String get mostActiveWeekday => 'Most active day';

  @override
  String get mostUsedGenreInPeriod => 'Most used genre';

  @override
  String get averageWords => 'Average words';

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get period => 'Period';

  @override
  String get clearPeriod => 'Clear period';

  @override
  String get monday => 'Monday';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get wednesday => 'Wednesday';

  @override
  String get thursday => 'Thursday';

  @override
  String get friday => 'Friday';

  @override
  String get saturday => 'Saturday';

  @override
  String get sunday => 'Sunday';
}
