// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get betweenWallets => 'Between wallets';

  @override
  String get shoppingAfterAll => 'After all purchases';

  @override
  String get loanUsed => 'Used';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get bottomSheetClose => 'Close';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get homeButtonIncome => 'Income';

  @override
  String get homeButtonExpense => 'Expense';

  @override
  String get profileTitle => 'Settings';

  @override
  String get profileTheme => 'Theme';

  @override
  String get profileMainCurrency => 'Main currency';

  @override
  String get profileSupport => 'Support';

  @override
  String get profileEdit => 'Edit';

  @override
  String get settingWalletTitleAdd => 'Create a wallet';

  @override
  String get settingWalletTitleUpdate => 'Current wallet settings';

  @override
  String get settingWalletName => 'Name*';

  @override
  String get settingWalletDescription => 'Description';

  @override
  String get settingWalletCurrency => 'Currency*';

  @override
  String get settingWalletShowBalance => 'Show balance on home';

  @override
  String get settingWalletIsRoundUp => 'Round amounts to whole numbers';

  @override
  String get settingWalletButtonAdd => 'Add wallet';

  @override
  String get settingWalletButtonSave => 'Save';

  @override
  String get settingWalletErrorName => 'Enter the name';

  @override
  String get settingWalletErrorCurrency => 'Select a currency';

  @override
  String get walletItemName => 'name';

  @override
  String get walletItemDescription => 'description';

  @override
  String get currentWalletBottomTitle => 'Your wallets';

  @override
  String get tranItemToday => 'today';

  @override
  String get tranItemYesterday => 'yesterday';

  @override
  String get tranItemIncome => 'income from';

  @override
  String get tranItemExpense => 'expenses on';

  @override
  String get tranItemErrorAmount => 'Enter the amount';

  @override
  String get tranItemErrorCategory => 'Enter the category';

  @override
  String get dialogDeleteTitle => 'Confirm';

  @override
  String get dialogDeleteContent =>
      'Are you sure you wish to delete this item?';

  @override
  String get dialogDeleteDelete => 'Delete';

  @override
  String get dialogDeleteCancel => 'Cancel';

  @override
  String get analyticsTitle => 'Analytics';

  @override
  String get analyticsCategoryItemCount => 'transactions';

  @override
  String analyticsCategoryPeriod(String period) {
    return '$period';
  }

  @override
  String analyticsCategoryEmpty(String period) {
    return 'There are no analytics for the period $period';
  }

  @override
  String get analyticsCategoryEmptyDesc =>
      'Add transactions or select another period to see detailed analytics charts.';

  @override
  String get analyticsIncome => 'Income';

  @override
  String get analyticsExpenses => 'Expenses';

  @override
  String get analyticsTotal => 'Total';

  @override
  String get analyticsTurnover => 'Total inflows and outflows';

  @override
  String get analyticsTotalPeriod => 'Total';

  @override
  String get walletFieldEmpty => 'Choose a wallet';

  @override
  String get transferTitle => 'Transfer between wallets';

  @override
  String get transferAmount => 'Amount';

  @override
  String get transferExchangeRate => 'Exchange rate';

  @override
  String get transferTotal => 'Total';

  @override
  String get transferDone => 'Done';

  @override
  String get transferErrorWallet => 'Enter different wallets';

  @override
  String transferDescription(String from, String to, String rate) {
    return 'transfer from $from to $to, exchange rate $rate';
  }

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String get rfcSalary => 'Salary';

  @override
  String get rfcBonuses => 'Bonuses';

  @override
  String get rfcGifts => 'Gifts';

  @override
  String get rfcSales => 'Sales';

  @override
  String get rfcInvestments => 'Investments';

  @override
  String get rfcRent => 'Rent';

  @override
  String get rfcFreelance => 'Freelance';

  @override
  String get rfcDividends => 'Dividends';

  @override
  String get rfcTaxRefunds => 'Tax Refunds';

  @override
  String get rfcCashback => 'Cashback';

  @override
  String get rfcOtherIncome => 'Other Income';

  @override
  String get rfcFoodAndDrinks => 'Food & Drinks';

  @override
  String get rfcGroceries => 'Groceries';

  @override
  String get rfcRestaurantsAndCafes => 'Restaurants & Cafes';

  @override
  String get rfcTransport => 'Transport';

  @override
  String get rfcPublicTransport => 'Public Transport';

  @override
  String get rfcPrivateTransport => 'Private Transport';

  @override
  String get rfcFuel => 'Fuel';

  @override
  String get rfcParking => 'Parking';

  @override
  String get rfcHousing => 'Housing';

  @override
  String get rfcRentExpenses => 'Rent';

  @override
  String get rfcMortgage => 'Mortgage';

  @override
  String get rfcUtilities => 'Utilities';

  @override
  String get rfcRepairsAndMaintenance => 'Repairs & Maintenance';

  @override
  String get rfcClothingAndFootwear => 'Clothing & Footwear';

  @override
  String get rfcHealth => 'Health';

  @override
  String get rfcMedicine => 'Medicine';

  @override
  String get rfcInsurance => 'Insurance';

  @override
  String get rfcDoctorVisits => 'Doctor Visits';

  @override
  String get rfcEntertainment => 'Entertainment';

  @override
  String get rfcMoviesAndTheater => 'Movies & Theater';

  @override
  String get rfcTravelAndVacations => 'Travel & Vacations';

  @override
  String get rfcHobbies => 'Hobbies';

  @override
  String get rfcSportsAndFitness => 'Sports & Fitness';

  @override
  String get rfcGymMemberships => 'Gym Memberships';

  @override
  String get rfcSportsEvents => 'Sports Events';

  @override
  String get rfcEducation => 'Education';

  @override
  String get rfcCoursesAndTraining => 'Courses & Training';

  @override
  String get rfcLearningMaterials => 'Learning Materials';

  @override
  String get rfcLoansAndDebts => 'Loans & Debts';

  @override
  String get rfcLoanPayments => 'Loan Payments';

  @override
  String get rfcLoanInterest => 'Loan Interest';

  @override
  String get rfcPets => 'Pets';

  @override
  String get rfcFoodAndCare => 'Food & Care';

  @override
  String get rfcVeterinary => 'Veterinary';

  @override
  String get rfcGiftsAndCharity => 'Gifts & Charity';

  @override
  String get rfcInternetAndCommunication => 'Internet & Communication';

  @override
  String get rfcPersonalExpenses => 'Personal Expenses';

  @override
  String get rfcInvestmentsExpenses => 'Investments';

  @override
  String get rfcOtherExpenses => 'Other Expenses';

  @override
  String get rfcTransfer => 'Transfer';

  @override
  String get rfcAuto => 'Auto';

  @override
  String get rfcAutoFuel => 'Fuel';

  @override
  String get rfcAutoMaintenance => 'Maintenance';

  @override
  String get rfcAutoInsurance => 'Insurance';

  @override
  String get rfcAutoRepairs => 'Repairs';

  @override
  String get rfcAutoParking => 'Parking';

  @override
  String get rfcAutoCarTolls => 'Tolls';

  @override
  String get rfcAutoCarWash => 'Car Wash';

  @override
  String get rfcAutoTires => 'Tires';

  @override
  String get rfcAutoRegistration => 'Registration';

  @override
  String get settingTranTitle => 'Edit';

  @override
  String get settingTranTitleNew => 'New transaction';

  @override
  String get settingTranSave => 'Save';

  @override
  String get settingTranIncome => 'Income';

  @override
  String get settingTranExpenses => 'Expenses';

  @override
  String get settingTranDescription => 'Description';

  @override
  String get totalSum => 'Current balance';

  @override
  String get incomesSum => 'Incomes';

  @override
  String get expensesSum => 'Expenses';

  @override
  String get backupTitle => 'Backup & Restore';

  @override
  String get backupButton => 'Backup & restore';

  @override
  String get backupFilename => 'Filename';

  @override
  String get backupSize => 'Size';

  @override
  String get backupArchiving => 'Create backup';

  @override
  String get backupRecovery => 'Restore from backup';

  @override
  String get walletsTitle => 'My wallets';

  @override
  String get walletsButton => 'My wallets';

  @override
  String get transactionsTitle => 'Transactions';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get backupSavedSuccess => 'Backup successfully saved';

  @override
  String get backupRestoredSuccess => 'Data successfully restored';

  @override
  String get backupCancelled => 'Backup save cancelled';

  @override
  String get backupErrorMsg =>
      'The selected file is not a valid Pecunia backup';

  @override
  String get backupRestoreConfirmTitle => 'Restore data?';

  @override
  String get backupRestoreConfirmContent =>
      'Current data will be completely replaced by the selected backup file. This action cannot be undone.';

  @override
  String get appLockTitle => 'App locked';

  @override
  String get appLockSubtitle => 'Unlock to open your finances';

  @override
  String get appLockPinLabel => 'PIN';

  @override
  String get appLockPinError => 'Incorrect PIN';

  @override
  String get appLockUnlock => 'Unlock';

  @override
  String get appLockUseBiometric => 'Use biometrics';

  @override
  String get appLockBiometricReason => 'Unlock Pecunia';

  @override
  String get appLockEnable => 'App lock';

  @override
  String get appLockSetPinTitle => 'Set app lock PIN';

  @override
  String get appLockSetPinContent => 'Choose a PIN with at least 4 digits';

  @override
  String get appLockSavePin => 'Save PIN';

  @override
  String get appLockBiometricEnable => 'Unlock with biometrics';

  @override
  String get appLockChangePin => 'Change PIN';

  @override
  String get appLockChangePinTitle => 'Change app lock PIN';

  @override
  String get appLockBiometricError => 'Biometric authentication failed';

  @override
  String get labelSubcategory => 'Subcategory';

  @override
  String get startupErrorTitle => 'Failed to start the app';

  @override
  String get startupErrorRetry => 'Retry';

  @override
  String get dataLoadError => 'Failed to load data';

  @override
  String get routeErrorTitle => 'Page not found';

  @override
  String get routeErrorHome => 'Go to home';

  @override
  String get walletDeleteLastError => 'Cannot delete the last wallet';

  @override
  String get monthlySummary => 'Monthly summary';

  @override
  String get searchPlaceholder =>
      'Search by description, category, or amount...';

  @override
  String get emptySearchTitle => 'No results found';

  @override
  String get emptySearchDesc =>
      'Try changing your search query or clearing the filter.';

  @override
  String get emptyTransactionsTitle => 'No transactions';

  @override
  String get emptyTransactionsDesc =>
      'No operations found in this category for the selected period.';

  @override
  String get totalForPeriod => 'Total for period';

  @override
  String get dateToday => 'Today';

  @override
  String get dateTomorrow => 'Tomorrow';

  @override
  String get timeLabel => 'Time';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String get emptyHistoryTitle => 'History is empty';

  @override
  String get emptyHistoryDesc =>
      'Your recent transactions for this wallet will appear here.';

  @override
  String get profileDonate => 'Support project';

  @override
  String get donateTitle => 'Support Project';

  @override
  String get donateThanks => 'Thanks for using Pecunia!';

  @override
  String get donateDescription =>
      'If you like the app, you can support the author with a donation or send your feedback and suggestions via email.';

  @override
  String get donateContactAuthor => 'Contact the author';

  @override
  String get donateCrypto => 'Donate crypto';

  @override
  String get donateCopied => 'Address copied to clipboard';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesButton => 'Categories';

  @override
  String get categoriesCustomSection => 'Custom categories';

  @override
  String get categoriesBuiltInSection => 'Built-in categories';

  @override
  String get categoriesAdd => 'New category';

  @override
  String get categoriesAddSubcategory => 'New subcategory';

  @override
  String get categoriesEdit => 'Edit category';

  @override
  String get categoriesEditSubcategory => 'Edit subcategory';

  @override
  String get categoriesNameHint => 'Category name';

  @override
  String get categoriesNameEmptyError => 'Enter category name';

  @override
  String get categoriesIconLabel => 'Icon';

  @override
  String get categoriesArchive => 'Archive';

  @override
  String get categoriesRestore => 'Restore';

  @override
  String get categoriesArchivedBadge => 'Archived';

  @override
  String get categoriesShowArchived => 'Show archived';

  @override
  String get categoriesEmptyCustom => 'No custom categories yet';

  @override
  String get homeButtonTransfer => 'Transfer';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileAppearance => 'Appearance';

  @override
  String get profileManagement => 'Management';

  @override
  String get profileAbout => 'About';

  @override
  String get themeSystem => 'System';

  @override
  String get analyticsPeriodYear => 'Year';

  @override
  String get analyticsPeriodMonth => 'Month';

  @override
  String get analyticsPeriodDay => 'Day';

  @override
  String get analyticsPrevPeriod => 'Previous period';

  @override
  String get analyticsNextPeriod => 'Next period';

  @override
  String transactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '$count transaction',
    );
    return '$_temp0';
  }

  @override
  String get transferNeedTwoWallets =>
      'At least two wallets are required for a transfer';

  @override
  String get swapWallets => 'Swap wallets';

  @override
  String get transferRateDirection => 'Invert exchange rate direction';

  @override
  String get backupDescription =>
      'Save a copy of your database to your device or restore data from a .db file.';

  @override
  String get backupRestoreConfirmAction => 'Restore';

  @override
  String get balanceHidden => 'Hidden';

  @override
  String get categoryHide => 'Hide category';

  @override
  String get categoryShow => 'Show category';

  @override
  String get walletEdit => 'Edit wallet';

  @override
  String get searchClear => 'Clear search';

  @override
  String get navHome => 'Home';

  @override
  String get periodThisMonth => 'This Month';

  @override
  String get periodLastMonth => 'Last Month';

  @override
  String get periodCustom => 'Custom';

  @override
  String get categoryAddShort => 'Add category';

  @override
  String get transactionDeleted => 'Transaction deleted';

  @override
  String get undoAction => 'Undo';

  @override
  String analyticsVsPrevious(String delta) {
    return '$delta vs prev';
  }

  @override
  String get analyticsAllWallets => 'All wallets';

  @override
  String budgetDialogTitle(String category) {
    return 'Monthly limit: $category';
  }

  @override
  String get budgetMonthlyLimit => 'Monthly limit';

  @override
  String get budgetClear => 'Remove';

  @override
  String get backupWrongPassword => 'Incorrect backup password';

  @override
  String get backupPasswordCreateTitle => 'Protect backup';

  @override
  String get backupPasswordCreateHint =>
      'Enter a password. You will need it to restore this backup on another device or after reinstalling.';

  @override
  String get backupPasswordRestoreTitle => 'Enter backup password';

  @override
  String get backupPasswordRestoreHint =>
      'Enter the password you used when creating this backup.';

  @override
  String get backupPasswordLabel => 'Password';

  @override
  String get backupPasswordConfirmLabel => 'Confirm password';

  @override
  String get backupPasswordEmptyError => 'Enter a password';

  @override
  String get backupPasswordMismatchError => 'Passwords do not match';

  @override
  String get backupPasswordSubmit => 'Continue';

  @override
  String get tranRepeatLabel => 'Repeat';

  @override
  String get tranRepeatNone => 'Does not repeat';

  @override
  String get tranRepeatWeekly => 'Weekly';

  @override
  String get tranRepeatMonthly => 'Monthly';

  @override
  String budgetWarningAlert(String category, int percent) {
    return '$category budget reached $percent%';
  }

  @override
  String budgetExceededAlert(String category, int percent) {
    return '$category budget exceeded ($percent%)';
  }

  @override
  String get backupExportCsv => 'Export CSV';

  @override
  String get recurringTitle => 'Recurring transactions';

  @override
  String get recurringEmptyTitle => 'No recurring transactions';

  @override
  String get recurringEmptySubtitle =>
      'Add a schedule for subscriptions, rent, or salary';

  @override
  String get recurringAdd => 'New recurring rule';

  @override
  String get recurringEdit => 'Edit rule';

  @override
  String get recurringPause => 'Pause';

  @override
  String get recurringResume => 'Resume';

  @override
  String get recurringPaused => 'Paused';

  @override
  String recurringNextRun(String date) {
    return 'Next: $date';
  }

  @override
  String get currencyRatesTitle => 'Exchange rates';

  @override
  String get currencyRatesSubtitle =>
      'Used to convert wallet balances into your main currency';

  @override
  String currencyRatesBaseInfo(String currency) {
    return 'Base currency: $currency';
  }

  @override
  String get currencyRatesActiveSection => 'Wallet & custom currencies';

  @override
  String get currencyRatesOtherSection => 'Other currencies';

  @override
  String get currencyRatesCustomBadge => 'Custom';

  @override
  String currencyRatesEditTitle(String from, String to) {
    return 'Rate $from to $to';
  }

  @override
  String get currencyRatesUseDefault => 'Use default';

  @override
  String get currencyRatesResetAll => 'Reset all';

  @override
  String get currencyRatesResetConfirm =>
      'Reset all custom exchange rates to defaults?';

  @override
  String get currencyRatesAdd => 'Add currency';

  @override
  String get backupImportCsv => 'Import CSV';

  @override
  String get backupImportCsvAction => 'Import';

  @override
  String get backupCsvEmpty => 'No valid transactions found in CSV';

  @override
  String backupCsvPreviewCount(int count) {
    return 'Transactions to import: $count';
  }

  @override
  String backupCsvPreviewNewWallets(String wallets) {
    return 'New wallets to create: $wallets';
  }

  @override
  String backupCsvPreviewSkipped(int count) {
    return 'Skipped invalid rows: $count';
  }

  @override
  String backupCsvImported(int count) {
    return 'Imported $count transactions';
  }

  @override
  String get walletLabel => 'Wallet';

  @override
  String get currencyRatesSourceSection => 'Rate source';

  @override
  String get currencyRatesSourceFawaz => 'Fawaz Ahmed API';

  @override
  String get currencyRatesSourceFawazDesc =>
      'jsDelivr CDN · 150+ currencies, daily';

  @override
  String get currencyRatesSourceExchangeRate => 'ExchangeRate-API';

  @override
  String get currencyRatesSourceExchangeRateDesc =>
      'Open Access · 150+ currencies, daily';

  @override
  String get currencyRatesSourceManual => 'Manual (offline)';

  @override
  String get currencyRatesSourceManualDesc =>
      'No network requests, built-in & custom rates';

  @override
  String get currencyRatesUpdating => 'Updating rates...';

  @override
  String currencyRatesUpdatedAt(String date) {
    return 'Updated: $date';
  }

  @override
  String get currencyRatesNeverUpdated => 'Not updated yet';

  @override
  String get currencyRatesOfflineHint => 'Auto-update is disabled';

  @override
  String get currencyRatesUpdateNow => 'Update now';

  @override
  String get currencyRatesRetry => 'Retry';

  @override
  String get currencyRatesUpdateError =>
      'Could not update rates. Using cached values.';

  @override
  String currencyRatesFallbackNotice(String source) {
    return 'Updated via backup source ($source)';
  }

  @override
  String get currencyRatesApiBadge => 'API';

  @override
  String get currencyRatesAttribution => 'Rates by ExchangeRate-API';

  @override
  String currencyRatesMarketHint(String from, String rate, String to) {
    return 'Market rate: 1 $from = $rate $to';
  }

  @override
  String transferDescriptionSameCurrency(String from, String to) {
    return 'transfer from $from to $to';
  }

  @override
  String get currencyRatesUpdateErrorNoCache =>
      'Could not update rates. Using built-in rates.';

  @override
  String get currencyRatesInvalidError => 'Enter a valid positive rate';

  @override
  String get currencyRatesNoRateBadge => 'No rate';

  @override
  String currencyRatesDefaultHint(String from, String rate, String to) {
    return 'Built-in rate: 1 $from = $rate $to';
  }

  @override
  String get resetFilters => 'Reset filters';

  @override
  String get appLockDelay => 'Auto-lock delay';

  @override
  String get appLockDelayImmediate => 'Immediately';

  @override
  String appLockDelaySeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String appLockDelayMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get walletEditTooltip => 'Edit wallet';

  @override
  String get dateRangeLast7Days => 'Last 7 days';

  @override
  String get dateRangeLast30Days => 'Last 30 days';

  @override
  String get dateRangeThisYear => 'This year';

  @override
  String get datePickerSelectRange => 'Select period';

  @override
  String get datePickerSelectDate => 'Select date';

  @override
  String get datePickerApply => 'Apply';

  @override
  String get listsTitle => 'Lists';

  @override
  String get shoppingListsTitle => 'Shopping lists';

  @override
  String get listsPlaceholderSubtitle =>
      'Shopping lists will appear here soon.';

  @override
  String get shoppingListsActiveTab => 'Active';

  @override
  String get shoppingListsArchiveTab => 'Archive';

  @override
  String get shoppingListsEmptyTitle => 'No shopping lists yet';

  @override
  String get shoppingListsEmptySubtitle =>
      'Create a list to check off items, track a limit, and turn it into an expense.';

  @override
  String get shoppingListsArchiveEmptyTitle => 'Archive is empty';

  @override
  String get shoppingListsArchiveEmptySubtitle =>
      'Archived shopping lists will appear here.';

  @override
  String get shoppingListCreateTitle => 'New list';

  @override
  String get shoppingListEditTitle => 'Edit list';

  @override
  String get shoppingListNameLabel => 'List name';

  @override
  String get shoppingListNameHint => 'e.g. Groceries';

  @override
  String get shoppingListTitleRequired => 'Enter a list name';

  @override
  String get shoppingListLimitLabel => 'Budget limit';

  @override
  String get shoppingListLimitHint => 'Optional';

  @override
  String get shoppingListWalletLabel => 'Wallet';

  @override
  String shoppingListBoughtProgress(Object checked, Object total) {
    return 'Bought $checked of $total';
  }

  @override
  String get shoppingListEditAction => 'Edit';

  @override
  String get shoppingListArchiveAction => 'Archive';

  @override
  String get shoppingListRestoreAction => 'Restore';

  @override
  String get shoppingListLinkedBadge => 'In expenses';

  @override
  String shoppingProjectedOverage(Object amount) {
    return 'Projected overrun of $amount';
  }

  @override
  String shoppingListLimitExceededShort(Object amount) {
    return 'Over by $amount';
  }

  @override
  String shoppingListLimitWarningShort(Object percent) {
    return '$percent% of limit';
  }

  @override
  String get shoppingListArchivedToast => 'List moved to archive';

  @override
  String get shoppingListRestoredToast => 'List restored';

  @override
  String get shoppingListUndoAction => 'Undo';

  @override
  String get shoppingListNotFound => 'Shopping list not found';

  @override
  String get shoppingListCheckedTotalLabel => 'Bought';

  @override
  String get shoppingListPlannedTotalLabel => 'Total';

  @override
  String get shoppingListAddLimitButton => 'Set limit';

  @override
  String shoppingListTotalPlannedValue(Object amount) {
    return 'Total in list: $amount';
  }

  @override
  String shoppingListLimitExceededBanner(Object amount) {
    return 'Limit exceeded by $amount';
  }

  @override
  String shoppingListLimitWarningBanner(Object percent, Object remaining) {
    return '$percent% of limit used · $remaining left';
  }

  @override
  String shoppingListLimitRemainingText(Object amount) {
    return 'Remaining: $amount';
  }

  @override
  String get shoppingListTransferToExpense => 'Move to expense';

  @override
  String shoppingListTransferWithAmount(Object amount) {
    return 'Move to expense · $amount';
  }

  @override
  String get shoppingListTransferredPrompt => 'Expense saved and linked';

  @override
  String get shoppingListLinkedExpenseTitle => 'Linked to expense';

  @override
  String get shoppingListSyncAmountAction => 'Update expense amount';

  @override
  String get shoppingListLinkedAmountUpdated => 'Expense amount updated';

  @override
  String get shoppingListUnlinkAction => 'Unlink';

  @override
  String get shoppingListLinkExistingAction => 'Link existing expense';

  @override
  String get shoppingListNoExpensesToLink =>
      'No recent expenses found in this wallet';

  @override
  String get shoppingListEmptyItemsTitle => 'List is empty';

  @override
  String get shoppingListEmptyItemsSubtitle =>
      'Add items below — prices are optional.';

  @override
  String shoppingListCheckedSection(Object count) {
    return 'Bought ($count)';
  }

  @override
  String get shoppingItemAddHint => 'Add item...';

  @override
  String get shoppingItemPriceHint => 'Price';

  @override
  String get shoppingItemEditTitle => 'Edit item';

  @override
  String get shoppingItemNameLabel => 'Item name';

  @override
  String get shoppingItemNameRequired => 'Enter an item name';

  @override
  String get shoppingItemPriceLabel => 'Unit price';

  @override
  String get shoppingListDuplicateAction => 'Duplicate';

  @override
  String get shoppingListDuplicatedToast => 'List duplicated';

  @override
  String get shoppingListUncheckAllAction => 'Uncheck all';

  @override
  String get shoppingListClearCheckedAction => 'Clear bought';

  @override
  String get shoppingListArchivedBanner => 'Archived list — read-only';

  @override
  String get shoppingItemDeletedToast => 'Item removed';

  @override
  String get shoppingItemInvalidNumber => 'Enter a valid number';

  @override
  String get shoppingItemQuantityLabel => 'Qty';

  @override
  String shoppingItemLineTotal(Object amount) {
    return 'Total: $amount';
  }

  @override
  String get shoppingListLimitReachedText => 'Limit reached';

  @override
  String get searchListsHint => 'Search lists...';

  @override
  String get searchLoansHint => 'Search loans...';

  @override
  String get searchItemsHint => 'Search items...';

  @override
  String get searchNothingFound => 'Nothing found';

  @override
  String shoppingListCopyTitle(String title) {
    return '$title (copy)';
  }

  @override
  String get shoppingListDeletedToast => 'List deleted';

  @override
  String get shoppingListCheckedClearedToast => 'Checked items deleted';

  @override
  String get shoppingUnitPcs => 'pcs';

  @override
  String get shoppingUnitKg => 'kg';

  @override
  String get shoppingUnitG => 'g';

  @override
  String get shoppingUnitL => 'L';

  @override
  String get shoppingUnitMl => 'mL';

  @override
  String get shoppingUnitPack => 'pack';

  @override
  String get shoppingItemEditPriceHint => 'Edit price';

  @override
  String get shoppingItemUnitLabel => 'Unit';

  @override
  String get shoppingListLinkSearchHint => 'Search expenses...';

  @override
  String get shoppingItemReorderHint => 'Reorder item';

  @override
  String get loansTitle => 'Loans';

  @override
  String get loansEmptyTitle => 'No loans yet';

  @override
  String get loansEmptySubtitle =>
      'Track mortgages, car loans, credit cards, and personal debts with payment schedules.';

  @override
  String get loansEmptyFiltered => 'Nothing in this category';

  @override
  String get loansTotalDebt => 'Total debt';

  @override
  String loansActiveCount(int count) {
    return '$count active';
  }

  @override
  String get loanMonthlyPayment => 'Monthly payment';

  @override
  String get loanOwedToMe => 'Owed to me';

  @override
  String get loanIOwe => 'I owe';

  @override
  String loanUpcomingPayment(String name) {
    return 'Upcoming: $name';
  }

  @override
  String get loanDueToday => 'Payment due today';

  @override
  String loanDueInDays(int days) {
    return 'Due in $days d.';
  }

  @override
  String get loanFilterAll => 'All';

  @override
  String get loanFilterCredits => 'Credits';

  @override
  String get loanFilterCreditCards => 'Cards';

  @override
  String get loanFilterDebts => 'Debts';

  @override
  String get loanFilterClosed => 'Closed';

  @override
  String get loanFormNewTitle => 'New loan';

  @override
  String get loanFormEditTitle => 'Edit loan';

  @override
  String get loanTypeAnnuity => 'Annuity';

  @override
  String get loanTypeDifferentiated => 'Differentiated';

  @override
  String get loanTypeCreditCard => 'Credit card';

  @override
  String get loanTypePersonalDebt => 'Personal debt';

  @override
  String get loanFieldName => 'Title';

  @override
  String get loanFieldLender => 'Bank / Lender';

  @override
  String get loanFieldPerson => 'Person';

  @override
  String get loanFieldPrincipal => 'Loan amount';

  @override
  String get loanFieldCreditLimit => 'Credit limit';

  @override
  String get loanFieldRemaining => 'Remaining debt';

  @override
  String get loanFieldRate => 'Annual interest rate';

  @override
  String get loanReviewTerm =>
      'The original term is unavailable. Check the term with your lender after deletion.';

  @override
  String get loanFieldTermMonths => 'Term (months)';

  @override
  String get loanFieldPaymentDay => 'Payment day';

  @override
  String get loanFieldGraceEnd => 'Grace period end';

  @override
  String get loanFieldGraceDays => 'Grace period (days)';

  @override
  String get loanFieldNotes => 'Notes';

  @override
  String get loanValidationName => 'Enter a title';

  @override
  String get loanValidationAmount => 'Enter a valid amount';

  @override
  String get loanCreateAction => 'Add loan';

  @override
  String get loanPayAction => 'Pay';

  @override
  String get loanAvailableCredit => 'Available';

  @override
  String get loanClosedBadge => 'Closed';

  @override
  String get loanArchiveAction => 'Mark as closed';

  @override
  String get loanRestoreAction => 'Reopen';

  @override
  String get loanPaidLabel => 'Paid';

  @override
  String get loanOverpaymentRemaining => 'Remaining interest';

  @override
  String get loanNextPaymentDate => 'Next payment';

  @override
  String get loanPaymentRegular => 'Regular';

  @override
  String get loanPaymentEarly => 'Early';

  @override
  String get loanPrincipalPart => 'Principal';

  @override
  String get loanInterestPart => 'Interest';

  @override
  String get loanStrategyReduceTerm => 'Reduce term';

  @override
  String get loanStrategyReducePayment => 'Reduce payment';

  @override
  String get loanSavedInterest => 'Interest saved';

  @override
  String get loanMonthsSaved => 'Months saved';

  @override
  String get loanNewMonthlyPayment => 'New monthly payment';

  @override
  String get loanCreateTransaction => 'Create wallet transaction';

  @override
  String get loanScheduleTab => 'Schedule';

  @override
  String get loanHistoryTab => 'History';

  @override
  String get loanNoSchedule => 'No scheduled payments';

  @override
  String get loanNoPayments => 'No payments recorded yet';

  @override
  String get loanSaveAction => 'Save';

  @override
  String get loanEditAction => 'Edit';

  @override
  String get loanDeleteAction => 'Delete';

  @override
  String loanOverdueDays(int days) {
    return 'Overdue by $days d.';
  }

  @override
  String get loanNotFound => 'Loan not found';

  @override
  String get loanFieldStartDate => 'Start date';

  @override
  String get loanValidationRemainingExceedsPrincipal =>
      'Remaining cannot exceed principal';

  @override
  String get loanValidationTerm => 'Enter a term from 1 to 600 months';

  @override
  String get loanValidationRate => 'Enter a rate from 0 to 999%';

  @override
  String get loanPaymentExceedsBalance =>
      'Principal cannot exceed the remaining debt';

  @override
  String get loanAddCard => 'Add card';

  @override
  String get loanAddDebt => 'Add debt';

  @override
  String get loanDebtAmount => 'Debt amount';

  @override
  String get loanReceiveAction => 'Receive';

  @override
  String get transferFullBalance => 'Full balance';

  @override
  String get loanPaymentDate => 'Payment date';

  @override
  String loanWalletAmountHint(String amount) {
    return 'Wallet: $amount';
  }

  @override
  String get loanCategoryCredit => 'Loan';

  @override
  String get loanSchemeAnnuityHint => 'Equal monthly payments';

  @override
  String get loanSchemeDifferentiatedHint => 'Payments decrease each month';

  @override
  String get loanSectionMain => 'Basics';

  @override
  String get loanSectionTerms => 'Terms';

  @override
  String get loanSectionSchedule => 'Schedule & wallet';

  @override
  String get loanNotSet => 'Not set';

  @override
  String loanPaymentDayValue(int day) {
    return 'Day $day';
  }

  @override
  String get loanTotalInterest => 'Total interest';

  @override
  String get shoppingNoWallet => 'No wallet';

  @override
  String get loanFullPrincipal => 'Full principal';

  @override
  String get loanBalanceAfterPayment => 'Balance after payment';

  @override
  String get clearAmount => 'Clear amount';

  @override
  String get shopProduce => 'Fruit and vegetables';

  @override
  String get shopDairy => 'Dairy';

  @override
  String get shopMeat => 'Meat and fish';

  @override
  String get shopDrinks => 'Drinks';

  @override
  String get shopPantry => 'Pantry';

  @override
  String get shopHousehold => 'Household';

  @override
  String get shopOther => 'Other';

  @override
  String get shopAdd => 'Add';

  @override
  String get shopMilk => 'Milk';

  @override
  String get shopBread => 'Bread';

  @override
  String get shopEggs => 'Eggs';

  @override
  String get shopRice => 'Rice';

  @override
  String get shopPasta => 'Pasta';

  @override
  String get shopOil => 'Oil';

  @override
  String get shopSoap => 'Soap';

  @override
  String get shopDetergent => 'Detergent';

  @override
  String get shopBags => 'Trash bags';

  @override
  String get shopWater => 'Water';

  @override
  String get shopSnacks => 'Snacks';

  @override
  String get shopWipes => 'Wet wipes';

  @override
  String get undoDeleted => 'Deleted';

  @override
  String get undoArchived => 'Archived';

  @override
  String get undoRestored => 'Restored';

  @override
  String get shopBulk => 'Add multiple items';

  @override
  String get shopLiteral => 'Keep names as typed';

  @override
  String get shopMerge => 'Increase quantity';

  @override
  String get shopMissing => 'No price';

  @override
  String get shopPlan => 'Plan';

  @override
  String get shopForecast => 'Vs plan';

  @override
  String get shopActual => 'Actual unit price';

  @override
  String get shopMode => 'Shopping mode';

  @override
  String get shopFinish => 'Finish shopping';

  @override
  String get shopMove => 'Move remaining items to a new list';

  @override
  String get shopTemplate => 'Template';

  @override
  String get shopRefresh => 'Update prices';

  @override
  String get shopHistory => 'Price history';

  @override
  String get shopPin => 'Favorite';

  @override
  String get shopClear => 'Clear suggestions and favorites';

  @override
  String get shopBarcode => 'Barcode';

  @override
  String get shopReceipt => 'Receipt';

  @override
  String get shopScanError => 'Could not read the photo';

  @override
  String get shopManual => 'Manual order';

  @override
  String get shopRecent => 'Recent';

  @override
  String get shopFrequent => 'Frequent';

  @override
  String get periodLastYear => 'Last year';

  @override
  String get profileCurrencyAndRates => 'Currency & rates';

  @override
  String get profileSecurity => 'Security';

  @override
  String get shopCamera => 'Camera';

  @override
  String get shopGallery => 'File';

  @override
  String get planFree => 'Available this month';

  @override
  String get planDaily => 'Per day';

  @override
  String get planGoals => 'Savings goals';

  @override
  String get planTarget => 'Target amount';

  @override
  String get planDeposit => 'Set aside';

  @override
  String get planRelease => 'Release';

  @override
  String get planDue => 'Target date';

  @override
  String get planNote =>
      'Estimate for this wallet only. Excludes future income. Check scheduled expenses and same-currency loans for duplicates.';

  @override
  String get planRemove => 'Delete the goal and release its savings?';

  @override
  String get planPin => 'Pin template';

  @override
  String get planUnpin => 'Unpin template';

  @override
  String get planChange => 'Change vs previous period';

  @override
  String get planLargest => 'Largest change';

  @override
  String get planLeft => 'Remaining';

  @override
  String get uxMore => 'More';

  @override
  String get uxNav => 'Bottom navigation';

  @override
  String get uxHow => 'How is this calculated?';

  @override
  String get uxShort => 'Shortfall';

  @override
  String get uxOver => 'Over budget by';

  @override
  String get uxCreate => 'Create goal';

  @override
  String get uxLimit => 'Available to move';

  @override
  String get uxExtra => 'This exceeds the available balance. Continue?';

  @override
  String get uxAgain => 'Save and add another';

  @override
  String get uxDraft => 'Restore draft?';

  @override
  String get uxOpening => 'Opening balance';

  @override
  String get uxSkip => 'Skip';

  @override
  String get uxBackup => 'Last backup';

  @override
  String get uxLargest => 'Largest expense';

  @override
  String get uxHint =>
      'Hold + for shortcuts. Swipe right to repeat a transaction.';

  @override
  String get uxAfter => 'After purchase';

  @override
  String get uxTrack => 'What do you want to track?';

  @override
  String get uxFail => 'Could not save changes. Please try again.';

  @override
  String get uxFinish => 'Goal reached!';

  @override
  String get uxNew => 'New this period';

  @override
  String get uxGoalsEmpty =>
      'Choose a goal and set money aside. Your wallet balance stays the same.';

  @override
  String get uxChart => 'Change chart';

  @override
  String get uxSaved => 'Transaction saved';

  @override
  String get uxRise => 'Spending increased by';

  @override
  String get uxFall => 'Spending decreased by';

  @override
  String get uxNoBackup => 'No backups yet';

  @override
  String get walletCurrencyLocked =>
      'This wallet already has data. To use another currency, create a wallet and transfer money to it.';

  @override
  String get monthPlanTitle => 'Monthly plan';

  @override
  String get missedTransactions => 'Missed transactions';

  @override
  String get hideKeypad => 'Hide keyboard';
}
