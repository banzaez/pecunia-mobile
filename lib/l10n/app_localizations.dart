import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_zh.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('es'),
    Locale('fr'),
    Locale('pl'),
    Locale('uk'),
    Locale('de'),
    Locale('pt'),
    Locale('it'),
    Locale('tr'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh'),
    Locale('ar'),
  ];

  /// No description provided for @betweenWallets.
  ///
  /// In en, this message translates to:
  /// **'Between wallets'**
  String get betweenWallets;

  /// No description provided for @shoppingAfterAll.
  ///
  /// In en, this message translates to:
  /// **'After all purchases'**
  String get shoppingAfterAll;

  /// No description provided for @loanUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get loanUsed;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @bottomSheetClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get bottomSheetClose;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @homeButtonIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get homeButtonIncome;

  /// No description provided for @homeButtonExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get homeButtonExpense;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileTitle;

  /// No description provided for @profileTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get profileTheme;

  /// No description provided for @profileMainCurrency.
  ///
  /// In en, this message translates to:
  /// **'Main currency'**
  String get profileMainCurrency;

  /// No description provided for @profileSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get profileSupport;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get profileEdit;

  /// No description provided for @settingWalletTitleAdd.
  ///
  /// In en, this message translates to:
  /// **'Create a wallet'**
  String get settingWalletTitleAdd;

  /// No description provided for @settingWalletTitleUpdate.
  ///
  /// In en, this message translates to:
  /// **'Current wallet settings'**
  String get settingWalletTitleUpdate;

  /// No description provided for @settingWalletName.
  ///
  /// In en, this message translates to:
  /// **'Name*'**
  String get settingWalletName;

  /// No description provided for @settingWalletDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get settingWalletDescription;

  /// No description provided for @settingWalletCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency*'**
  String get settingWalletCurrency;

  /// No description provided for @settingWalletShowBalance.
  ///
  /// In en, this message translates to:
  /// **'Show balance on home'**
  String get settingWalletShowBalance;

  /// No description provided for @settingWalletIsRoundUp.
  ///
  /// In en, this message translates to:
  /// **'Round amounts to whole numbers'**
  String get settingWalletIsRoundUp;

  /// No description provided for @settingWalletButtonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add wallet'**
  String get settingWalletButtonAdd;

  /// No description provided for @settingWalletButtonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get settingWalletButtonSave;

  /// No description provided for @settingWalletErrorName.
  ///
  /// In en, this message translates to:
  /// **'Enter the name'**
  String get settingWalletErrorName;

  /// No description provided for @settingWalletErrorCurrency.
  ///
  /// In en, this message translates to:
  /// **'Select a currency'**
  String get settingWalletErrorCurrency;

  /// No description provided for @walletItemName.
  ///
  /// In en, this message translates to:
  /// **'name'**
  String get walletItemName;

  /// No description provided for @walletItemDescription.
  ///
  /// In en, this message translates to:
  /// **'description'**
  String get walletItemDescription;

  /// No description provided for @currentWalletBottomTitle.
  ///
  /// In en, this message translates to:
  /// **'Your wallets'**
  String get currentWalletBottomTitle;

  /// No description provided for @tranItemToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get tranItemToday;

  /// No description provided for @tranItemYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get tranItemYesterday;

  /// No description provided for @tranItemIncome.
  ///
  /// In en, this message translates to:
  /// **'income from'**
  String get tranItemIncome;

  /// No description provided for @tranItemExpense.
  ///
  /// In en, this message translates to:
  /// **'expenses on'**
  String get tranItemExpense;

  /// No description provided for @tranItemErrorAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount'**
  String get tranItemErrorAmount;

  /// No description provided for @tranItemErrorCategory.
  ///
  /// In en, this message translates to:
  /// **'Enter the category'**
  String get tranItemErrorCategory;

  /// No description provided for @dialogDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get dialogDeleteTitle;

  /// No description provided for @dialogDeleteContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you wish to delete this item?'**
  String get dialogDeleteContent;

  /// No description provided for @dialogDeleteDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get dialogDeleteDelete;

  /// No description provided for @dialogDeleteCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dialogDeleteCancel;

  /// No description provided for @analyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsTitle;

  /// No description provided for @analyticsCategoryItemCount.
  ///
  /// In en, this message translates to:
  /// **'transactions'**
  String get analyticsCategoryItemCount;

  /// No description provided for @analyticsCategoryPeriod.
  ///
  /// In en, this message translates to:
  /// **'{period}'**
  String analyticsCategoryPeriod(String period);

  /// No description provided for @analyticsCategoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no analytics for the period {period}'**
  String analyticsCategoryEmpty(String period);

  /// No description provided for @analyticsCategoryEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Add transactions or select another period to see detailed analytics charts.'**
  String get analyticsCategoryEmptyDesc;

  /// No description provided for @analyticsIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get analyticsIncome;

  /// No description provided for @analyticsExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get analyticsExpenses;

  /// No description provided for @analyticsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get analyticsTotal;

  /// No description provided for @analyticsTurnover.
  ///
  /// In en, this message translates to:
  /// **'Total inflows and outflows'**
  String get analyticsTurnover;

  /// No description provided for @analyticsTotalPeriod.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get analyticsTotalPeriod;

  /// No description provided for @walletFieldEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose a wallet'**
  String get walletFieldEmpty;

  /// No description provided for @transferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer between wallets'**
  String get transferTitle;

  /// No description provided for @transferAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get transferAmount;

  /// No description provided for @transferExchangeRate.
  ///
  /// In en, this message translates to:
  /// **'Exchange rate'**
  String get transferExchangeRate;

  /// No description provided for @transferTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get transferTotal;

  /// No description provided for @transferDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get transferDone;

  /// No description provided for @transferErrorWallet.
  ///
  /// In en, this message translates to:
  /// **'Enter different wallets'**
  String get transferErrorWallet;

  /// No description provided for @transferDescription.
  ///
  /// In en, this message translates to:
  /// **'transfer from {from} to {to}, exchange rate {rate}'**
  String transferDescription(String from, String to, String rate);

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @rfcSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get rfcSalary;

  /// No description provided for @rfcBonuses.
  ///
  /// In en, this message translates to:
  /// **'Bonuses'**
  String get rfcBonuses;

  /// No description provided for @rfcGifts.
  ///
  /// In en, this message translates to:
  /// **'Gifts'**
  String get rfcGifts;

  /// No description provided for @rfcSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get rfcSales;

  /// No description provided for @rfcInvestments.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get rfcInvestments;

  /// No description provided for @rfcRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get rfcRent;

  /// No description provided for @rfcFreelance.
  ///
  /// In en, this message translates to:
  /// **'Freelance'**
  String get rfcFreelance;

  /// No description provided for @rfcDividends.
  ///
  /// In en, this message translates to:
  /// **'Dividends'**
  String get rfcDividends;

  /// No description provided for @rfcTaxRefunds.
  ///
  /// In en, this message translates to:
  /// **'Tax Refunds'**
  String get rfcTaxRefunds;

  /// No description provided for @rfcCashback.
  ///
  /// In en, this message translates to:
  /// **'Cashback'**
  String get rfcCashback;

  /// No description provided for @rfcOtherIncome.
  ///
  /// In en, this message translates to:
  /// **'Other Income'**
  String get rfcOtherIncome;

  /// No description provided for @rfcFoodAndDrinks.
  ///
  /// In en, this message translates to:
  /// **'Food & Drinks'**
  String get rfcFoodAndDrinks;

  /// No description provided for @rfcGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get rfcGroceries;

  /// No description provided for @rfcRestaurantsAndCafes.
  ///
  /// In en, this message translates to:
  /// **'Restaurants & Cafes'**
  String get rfcRestaurantsAndCafes;

  /// No description provided for @rfcTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get rfcTransport;

  /// No description provided for @rfcPublicTransport.
  ///
  /// In en, this message translates to:
  /// **'Public Transport'**
  String get rfcPublicTransport;

  /// No description provided for @rfcPrivateTransport.
  ///
  /// In en, this message translates to:
  /// **'Private Transport'**
  String get rfcPrivateTransport;

  /// No description provided for @rfcFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get rfcFuel;

  /// No description provided for @rfcParking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get rfcParking;

  /// No description provided for @rfcHousing.
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get rfcHousing;

  /// No description provided for @rfcRentExpenses.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get rfcRentExpenses;

  /// No description provided for @rfcMortgage.
  ///
  /// In en, this message translates to:
  /// **'Mortgage'**
  String get rfcMortgage;

  /// No description provided for @rfcUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get rfcUtilities;

  /// No description provided for @rfcRepairsAndMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Repairs & Maintenance'**
  String get rfcRepairsAndMaintenance;

  /// No description provided for @rfcClothingAndFootwear.
  ///
  /// In en, this message translates to:
  /// **'Clothing & Footwear'**
  String get rfcClothingAndFootwear;

  /// No description provided for @rfcHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get rfcHealth;

  /// No description provided for @rfcMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get rfcMedicine;

  /// No description provided for @rfcInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get rfcInsurance;

  /// No description provided for @rfcDoctorVisits.
  ///
  /// In en, this message translates to:
  /// **'Doctor Visits'**
  String get rfcDoctorVisits;

  /// No description provided for @rfcEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get rfcEntertainment;

  /// No description provided for @rfcMoviesAndTheater.
  ///
  /// In en, this message translates to:
  /// **'Movies & Theater'**
  String get rfcMoviesAndTheater;

  /// No description provided for @rfcTravelAndVacations.
  ///
  /// In en, this message translates to:
  /// **'Travel & Vacations'**
  String get rfcTravelAndVacations;

  /// No description provided for @rfcHobbies.
  ///
  /// In en, this message translates to:
  /// **'Hobbies'**
  String get rfcHobbies;

  /// No description provided for @rfcSportsAndFitness.
  ///
  /// In en, this message translates to:
  /// **'Sports & Fitness'**
  String get rfcSportsAndFitness;

  /// No description provided for @rfcGymMemberships.
  ///
  /// In en, this message translates to:
  /// **'Gym Memberships'**
  String get rfcGymMemberships;

  /// No description provided for @rfcSportsEvents.
  ///
  /// In en, this message translates to:
  /// **'Sports Events'**
  String get rfcSportsEvents;

  /// No description provided for @rfcEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get rfcEducation;

  /// No description provided for @rfcCoursesAndTraining.
  ///
  /// In en, this message translates to:
  /// **'Courses & Training'**
  String get rfcCoursesAndTraining;

  /// No description provided for @rfcLearningMaterials.
  ///
  /// In en, this message translates to:
  /// **'Learning Materials'**
  String get rfcLearningMaterials;

  /// No description provided for @rfcLoansAndDebts.
  ///
  /// In en, this message translates to:
  /// **'Loans & Debts'**
  String get rfcLoansAndDebts;

  /// No description provided for @rfcLoanPayments.
  ///
  /// In en, this message translates to:
  /// **'Loan Payments'**
  String get rfcLoanPayments;

  /// No description provided for @rfcLoanInterest.
  ///
  /// In en, this message translates to:
  /// **'Loan Interest'**
  String get rfcLoanInterest;

  /// No description provided for @rfcPets.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get rfcPets;

  /// No description provided for @rfcFoodAndCare.
  ///
  /// In en, this message translates to:
  /// **'Food & Care'**
  String get rfcFoodAndCare;

  /// No description provided for @rfcVeterinary.
  ///
  /// In en, this message translates to:
  /// **'Veterinary'**
  String get rfcVeterinary;

  /// No description provided for @rfcGiftsAndCharity.
  ///
  /// In en, this message translates to:
  /// **'Gifts & Charity'**
  String get rfcGiftsAndCharity;

  /// No description provided for @rfcInternetAndCommunication.
  ///
  /// In en, this message translates to:
  /// **'Internet & Communication'**
  String get rfcInternetAndCommunication;

  /// No description provided for @rfcPersonalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Personal Expenses'**
  String get rfcPersonalExpenses;

  /// No description provided for @rfcInvestmentsExpenses.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get rfcInvestmentsExpenses;

  /// No description provided for @rfcOtherExpenses.
  ///
  /// In en, this message translates to:
  /// **'Other Expenses'**
  String get rfcOtherExpenses;

  /// No description provided for @rfcTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get rfcTransfer;

  /// No description provided for @rfcAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get rfcAuto;

  /// No description provided for @rfcAutoFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get rfcAutoFuel;

  /// No description provided for @rfcAutoMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get rfcAutoMaintenance;

  /// No description provided for @rfcAutoInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get rfcAutoInsurance;

  /// No description provided for @rfcAutoRepairs.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get rfcAutoRepairs;

  /// No description provided for @rfcAutoParking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get rfcAutoParking;

  /// No description provided for @rfcAutoCarTolls.
  ///
  /// In en, this message translates to:
  /// **'Tolls'**
  String get rfcAutoCarTolls;

  /// No description provided for @rfcAutoCarWash.
  ///
  /// In en, this message translates to:
  /// **'Car Wash'**
  String get rfcAutoCarWash;

  /// No description provided for @rfcAutoTires.
  ///
  /// In en, this message translates to:
  /// **'Tires'**
  String get rfcAutoTires;

  /// No description provided for @rfcAutoRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get rfcAutoRegistration;

  /// No description provided for @settingTranTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get settingTranTitle;

  /// No description provided for @settingTranTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get settingTranTitleNew;

  /// No description provided for @settingTranSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get settingTranSave;

  /// No description provided for @settingTranIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get settingTranIncome;

  /// No description provided for @settingTranExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get settingTranExpenses;

  /// No description provided for @settingTranDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get settingTranDescription;

  /// No description provided for @totalSum.
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get totalSum;

  /// No description provided for @incomesSum.
  ///
  /// In en, this message translates to:
  /// **'Incomes'**
  String get incomesSum;

  /// No description provided for @expensesSum.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesSum;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backupTitle;

  /// No description provided for @backupButton.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get backupButton;

  /// No description provided for @backupFilename.
  ///
  /// In en, this message translates to:
  /// **'Filename'**
  String get backupFilename;

  /// No description provided for @backupSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get backupSize;

  /// No description provided for @backupArchiving.
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get backupArchiving;

  /// No description provided for @backupRecovery.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get backupRecovery;

  /// No description provided for @walletsTitle.
  ///
  /// In en, this message translates to:
  /// **'My wallets'**
  String get walletsTitle;

  /// No description provided for @walletsButton.
  ///
  /// In en, this message translates to:
  /// **'My wallets'**
  String get walletsButton;

  /// No description provided for @transactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactionsTitle;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @backupSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup successfully saved'**
  String get backupSavedSuccess;

  /// No description provided for @backupRestoredSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data successfully restored'**
  String get backupRestoredSuccess;

  /// No description provided for @backupCancelled.
  ///
  /// In en, this message translates to:
  /// **'Backup save cancelled'**
  String get backupCancelled;

  /// No description provided for @backupErrorMsg.
  ///
  /// In en, this message translates to:
  /// **'The selected file is not a valid Pecunia backup'**
  String get backupErrorMsg;

  /// No description provided for @backupRestoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore data?'**
  String get backupRestoreConfirmTitle;

  /// No description provided for @backupRestoreConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'Current data will be completely replaced by the selected backup file. This action cannot be undone.'**
  String get backupRestoreConfirmContent;

  /// No description provided for @appLockTitle.
  ///
  /// In en, this message translates to:
  /// **'App locked'**
  String get appLockTitle;

  /// No description provided for @appLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock to open your finances'**
  String get appLockSubtitle;

  /// No description provided for @appLockPinLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get appLockPinLabel;

  /// No description provided for @appLockPinError.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN'**
  String get appLockPinError;

  /// No description provided for @appLockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get appLockUnlock;

  /// No description provided for @appLockUseBiometric.
  ///
  /// In en, this message translates to:
  /// **'Use biometrics'**
  String get appLockUseBiometric;

  /// No description provided for @appLockBiometricReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Pecunia'**
  String get appLockBiometricReason;

  /// No description provided for @appLockEnable.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLockEnable;

  /// No description provided for @appLockSetPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Set app lock PIN'**
  String get appLockSetPinTitle;

  /// No description provided for @appLockSetPinContent.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN with at least 4 digits'**
  String get appLockSetPinContent;

  /// No description provided for @appLockSavePin.
  ///
  /// In en, this message translates to:
  /// **'Save PIN'**
  String get appLockSavePin;

  /// No description provided for @appLockBiometricEnable.
  ///
  /// In en, this message translates to:
  /// **'Unlock with biometrics'**
  String get appLockBiometricEnable;

  /// No description provided for @appLockChangePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get appLockChangePin;

  /// No description provided for @appLockChangePinTitle.
  ///
  /// In en, this message translates to:
  /// **'Change app lock PIN'**
  String get appLockChangePinTitle;

  /// No description provided for @appLockBiometricError.
  ///
  /// In en, this message translates to:
  /// **'Biometric authentication failed'**
  String get appLockBiometricError;

  /// No description provided for @labelSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Subcategory'**
  String get labelSubcategory;

  /// No description provided for @startupErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Failed to start the app'**
  String get startupErrorTitle;

  /// No description provided for @startupErrorRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get startupErrorRetry;

  /// No description provided for @dataLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load data'**
  String get dataLoadError;

  /// No description provided for @routeErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get routeErrorTitle;

  /// No description provided for @routeErrorHome.
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get routeErrorHome;

  /// No description provided for @walletDeleteLastError.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete the last wallet'**
  String get walletDeleteLastError;

  /// No description provided for @monthlySummary.
  ///
  /// In en, this message translates to:
  /// **'Monthly summary'**
  String get monthlySummary;

  /// No description provided for @searchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search by description, category, or amount...'**
  String get searchPlaceholder;

  /// No description provided for @emptySearchTitle.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get emptySearchTitle;

  /// No description provided for @emptySearchDesc.
  ///
  /// In en, this message translates to:
  /// **'Try changing your search query or clearing the filter.'**
  String get emptySearchDesc;

  /// No description provided for @emptyTransactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No transactions'**
  String get emptyTransactionsTitle;

  /// No description provided for @emptyTransactionsDesc.
  ///
  /// In en, this message translates to:
  /// **'No operations found in this category for the selected period.'**
  String get emptyTransactionsDesc;

  /// No description provided for @totalForPeriod.
  ///
  /// In en, this message translates to:
  /// **'Total for period'**
  String get totalForPeriod;

  /// No description provided for @dateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateToday;

  /// No description provided for @dateTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dateTomorrow;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @dateYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dateYesterday;

  /// No description provided for @emptyHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'History is empty'**
  String get emptyHistoryTitle;

  /// No description provided for @emptyHistoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Your recent transactions for this wallet will appear here.'**
  String get emptyHistoryDesc;

  /// No description provided for @profileDonate.
  ///
  /// In en, this message translates to:
  /// **'Support project'**
  String get profileDonate;

  /// No description provided for @donateTitle.
  ///
  /// In en, this message translates to:
  /// **'Support Project'**
  String get donateTitle;

  /// No description provided for @donateThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks for using Pecunia!'**
  String get donateThanks;

  /// No description provided for @donateDescription.
  ///
  /// In en, this message translates to:
  /// **'If you like the app, you can support the author with a donation or send your feedback and suggestions via email.'**
  String get donateDescription;

  /// No description provided for @donateContactAuthor.
  ///
  /// In en, this message translates to:
  /// **'Contact the author'**
  String get donateContactAuthor;

  /// No description provided for @donateCrypto.
  ///
  /// In en, this message translates to:
  /// **'Donate crypto'**
  String get donateCrypto;

  /// No description provided for @donateCopied.
  ///
  /// In en, this message translates to:
  /// **'Address copied to clipboard'**
  String get donateCopied;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesButton.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesButton;

  /// No description provided for @categoriesCustomSection.
  ///
  /// In en, this message translates to:
  /// **'Custom categories'**
  String get categoriesCustomSection;

  /// No description provided for @categoriesBuiltInSection.
  ///
  /// In en, this message translates to:
  /// **'Built-in categories'**
  String get categoriesBuiltInSection;

  /// No description provided for @categoriesAdd.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoriesAdd;

  /// No description provided for @categoriesAddSubcategory.
  ///
  /// In en, this message translates to:
  /// **'New subcategory'**
  String get categoriesAddSubcategory;

  /// No description provided for @categoriesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get categoriesEdit;

  /// No description provided for @categoriesEditSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Edit subcategory'**
  String get categoriesEditSubcategory;

  /// No description provided for @categoriesNameHint.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoriesNameHint;

  /// No description provided for @categoriesNameEmptyError.
  ///
  /// In en, this message translates to:
  /// **'Enter category name'**
  String get categoriesNameEmptyError;

  /// No description provided for @categoriesIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get categoriesIconLabel;

  /// No description provided for @categoriesArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get categoriesArchive;

  /// No description provided for @categoriesRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get categoriesRestore;

  /// No description provided for @categoriesArchivedBadge.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get categoriesArchivedBadge;

  /// No description provided for @categoriesShowArchived.
  ///
  /// In en, this message translates to:
  /// **'Show archived'**
  String get categoriesShowArchived;

  /// No description provided for @categoriesEmptyCustom.
  ///
  /// In en, this message translates to:
  /// **'No custom categories yet'**
  String get categoriesEmptyCustom;

  /// No description provided for @homeButtonTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get homeButtonTransfer;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profileAppearance;

  /// No description provided for @profileManagement.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get profileManagement;

  /// No description provided for @profileAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get profileAbout;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @analyticsPeriodYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get analyticsPeriodYear;

  /// No description provided for @analyticsPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get analyticsPeriodMonth;

  /// No description provided for @analyticsPeriodDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get analyticsPeriodDay;

  /// No description provided for @analyticsPrevPeriod.
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get analyticsPrevPeriod;

  /// No description provided for @analyticsNextPeriod.
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get analyticsNextPeriod;

  /// No description provided for @transactionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} transaction} other{{count} transactions}}'**
  String transactionsCount(int count);

  /// No description provided for @transferNeedTwoWallets.
  ///
  /// In en, this message translates to:
  /// **'At least two wallets are required for a transfer'**
  String get transferNeedTwoWallets;

  /// No description provided for @swapWallets.
  ///
  /// In en, this message translates to:
  /// **'Swap wallets'**
  String get swapWallets;

  /// No description provided for @transferRateDirection.
  ///
  /// In en, this message translates to:
  /// **'Invert exchange rate direction'**
  String get transferRateDirection;

  /// No description provided for @backupDescription.
  ///
  /// In en, this message translates to:
  /// **'Save a copy of your database to your device or restore data from a .db file.'**
  String get backupDescription;

  /// No description provided for @backupRestoreConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestoreConfirmAction;

  /// No description provided for @balanceHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get balanceHidden;

  /// No description provided for @categoryHide.
  ///
  /// In en, this message translates to:
  /// **'Hide category'**
  String get categoryHide;

  /// No description provided for @categoryShow.
  ///
  /// In en, this message translates to:
  /// **'Show category'**
  String get categoryShow;

  /// No description provided for @walletEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit wallet'**
  String get walletEdit;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get periodThisMonth;

  /// No description provided for @periodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last Month'**
  String get periodLastMonth;

  /// No description provided for @periodCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get periodCustom;

  /// No description provided for @categoryAddShort.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get categoryAddShort;

  /// No description provided for @transactionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get transactionDeleted;

  /// No description provided for @undoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// No description provided for @analyticsVsPrevious.
  ///
  /// In en, this message translates to:
  /// **'{delta} vs prev'**
  String analyticsVsPrevious(String delta);

  /// No description provided for @analyticsAllWallets.
  ///
  /// In en, this message translates to:
  /// **'All wallets'**
  String get analyticsAllWallets;

  /// No description provided for @budgetDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit: {category}'**
  String budgetDialogTitle(String category);

  /// No description provided for @budgetMonthlyLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get budgetMonthlyLimit;

  /// No description provided for @budgetClear.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get budgetClear;

  /// No description provided for @backupWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect backup password'**
  String get backupWrongPassword;

  /// No description provided for @backupPasswordCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect backup'**
  String get backupPasswordCreateTitle;

  /// No description provided for @backupPasswordCreateHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a password. You will need it to restore this backup on another device or after reinstalling.'**
  String get backupPasswordCreateHint;

  /// No description provided for @backupPasswordRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter backup password'**
  String get backupPasswordRestoreTitle;

  /// No description provided for @backupPasswordRestoreHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the password you used when creating this backup.'**
  String get backupPasswordRestoreHint;

  /// No description provided for @backupPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get backupPasswordLabel;

  /// No description provided for @backupPasswordConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get backupPasswordConfirmLabel;

  /// No description provided for @backupPasswordEmptyError.
  ///
  /// In en, this message translates to:
  /// **'Enter a password'**
  String get backupPasswordEmptyError;

  /// No description provided for @backupPasswordMismatchError.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get backupPasswordMismatchError;

  /// No description provided for @backupPasswordSubmit.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get backupPasswordSubmit;

  /// No description provided for @tranRepeatLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get tranRepeatLabel;

  /// No description provided for @tranRepeatNone.
  ///
  /// In en, this message translates to:
  /// **'Does not repeat'**
  String get tranRepeatNone;

  /// No description provided for @tranRepeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get tranRepeatWeekly;

  /// No description provided for @tranRepeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get tranRepeatMonthly;

  /// No description provided for @budgetWarningAlert.
  ///
  /// In en, this message translates to:
  /// **'{category} budget reached {percent}%'**
  String budgetWarningAlert(String category, int percent);

  /// No description provided for @budgetExceededAlert.
  ///
  /// In en, this message translates to:
  /// **'{category} budget exceeded ({percent}%)'**
  String budgetExceededAlert(String category, int percent);

  /// No description provided for @backupExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get backupExportCsv;

  /// No description provided for @recurringTitle.
  ///
  /// In en, this message translates to:
  /// **'Recurring transactions'**
  String get recurringTitle;

  /// No description provided for @recurringEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No recurring transactions'**
  String get recurringEmptyTitle;

  /// No description provided for @recurringEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add a schedule for subscriptions, rent, or salary'**
  String get recurringEmptySubtitle;

  /// No description provided for @recurringAdd.
  ///
  /// In en, this message translates to:
  /// **'New recurring rule'**
  String get recurringAdd;

  /// No description provided for @recurringEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit rule'**
  String get recurringEdit;

  /// No description provided for @recurringPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get recurringPause;

  /// No description provided for @recurringResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get recurringResume;

  /// No description provided for @recurringPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get recurringPaused;

  /// No description provided for @recurringNextRun.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String recurringNextRun(String date);

  /// No description provided for @currencyRatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchange rates'**
  String get currencyRatesTitle;

  /// No description provided for @currencyRatesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Used to convert wallet balances into your main currency'**
  String get currencyRatesSubtitle;

  /// No description provided for @currencyRatesBaseInfo.
  ///
  /// In en, this message translates to:
  /// **'Base currency: {currency}'**
  String currencyRatesBaseInfo(String currency);

  /// No description provided for @currencyRatesActiveSection.
  ///
  /// In en, this message translates to:
  /// **'Wallet & custom currencies'**
  String get currencyRatesActiveSection;

  /// No description provided for @currencyRatesOtherSection.
  ///
  /// In en, this message translates to:
  /// **'Other currencies'**
  String get currencyRatesOtherSection;

  /// No description provided for @currencyRatesCustomBadge.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get currencyRatesCustomBadge;

  /// No description provided for @currencyRatesEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate {from} to {to}'**
  String currencyRatesEditTitle(String from, String to);

  /// No description provided for @currencyRatesUseDefault.
  ///
  /// In en, this message translates to:
  /// **'Use default'**
  String get currencyRatesUseDefault;

  /// No description provided for @currencyRatesResetAll.
  ///
  /// In en, this message translates to:
  /// **'Reset all'**
  String get currencyRatesResetAll;

  /// No description provided for @currencyRatesResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset all custom exchange rates to defaults?'**
  String get currencyRatesResetConfirm;

  /// No description provided for @currencyRatesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add currency'**
  String get currencyRatesAdd;

  /// No description provided for @backupImportCsv.
  ///
  /// In en, this message translates to:
  /// **'Import CSV'**
  String get backupImportCsv;

  /// No description provided for @backupImportCsvAction.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get backupImportCsvAction;

  /// No description provided for @backupCsvEmpty.
  ///
  /// In en, this message translates to:
  /// **'No valid transactions found in CSV'**
  String get backupCsvEmpty;

  /// No description provided for @backupCsvPreviewCount.
  ///
  /// In en, this message translates to:
  /// **'Transactions to import: {count}'**
  String backupCsvPreviewCount(int count);

  /// No description provided for @backupCsvPreviewNewWallets.
  ///
  /// In en, this message translates to:
  /// **'New wallets to create: {wallets}'**
  String backupCsvPreviewNewWallets(String wallets);

  /// No description provided for @backupCsvPreviewSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped invalid rows: {count}'**
  String backupCsvPreviewSkipped(int count);

  /// No description provided for @backupCsvImported.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} transactions'**
  String backupCsvImported(int count);

  /// No description provided for @walletLabel.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get walletLabel;

  /// No description provided for @currencyRatesSourceSection.
  ///
  /// In en, this message translates to:
  /// **'Rate source'**
  String get currencyRatesSourceSection;

  /// No description provided for @currencyRatesSourceFawaz.
  ///
  /// In en, this message translates to:
  /// **'Fawaz Ahmed API'**
  String get currencyRatesSourceFawaz;

  /// No description provided for @currencyRatesSourceFawazDesc.
  ///
  /// In en, this message translates to:
  /// **'jsDelivr CDN · 150+ currencies, daily'**
  String get currencyRatesSourceFawazDesc;

  /// No description provided for @currencyRatesSourceExchangeRate.
  ///
  /// In en, this message translates to:
  /// **'ExchangeRate-API'**
  String get currencyRatesSourceExchangeRate;

  /// No description provided for @currencyRatesSourceExchangeRateDesc.
  ///
  /// In en, this message translates to:
  /// **'Open Access · 150+ currencies, daily'**
  String get currencyRatesSourceExchangeRateDesc;

  /// No description provided for @currencyRatesSourceManual.
  ///
  /// In en, this message translates to:
  /// **'Manual (offline)'**
  String get currencyRatesSourceManual;

  /// No description provided for @currencyRatesSourceManualDesc.
  ///
  /// In en, this message translates to:
  /// **'No network requests, built-in & custom rates'**
  String get currencyRatesSourceManualDesc;

  /// No description provided for @currencyRatesUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating rates...'**
  String get currencyRatesUpdating;

  /// No description provided for @currencyRatesUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated: {date}'**
  String currencyRatesUpdatedAt(String date);

  /// No description provided for @currencyRatesNeverUpdated.
  ///
  /// In en, this message translates to:
  /// **'Not updated yet'**
  String get currencyRatesNeverUpdated;

  /// No description provided for @currencyRatesOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'Auto-update is disabled'**
  String get currencyRatesOfflineHint;

  /// No description provided for @currencyRatesUpdateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get currencyRatesUpdateNow;

  /// No description provided for @currencyRatesRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get currencyRatesRetry;

  /// No description provided for @currencyRatesUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Could not update rates. Using cached values.'**
  String get currencyRatesUpdateError;

  /// No description provided for @currencyRatesFallbackNotice.
  ///
  /// In en, this message translates to:
  /// **'Updated via backup source ({source})'**
  String currencyRatesFallbackNotice(String source);

  /// No description provided for @currencyRatesApiBadge.
  ///
  /// In en, this message translates to:
  /// **'API'**
  String get currencyRatesApiBadge;

  /// No description provided for @currencyRatesAttribution.
  ///
  /// In en, this message translates to:
  /// **'Rates by ExchangeRate-API'**
  String get currencyRatesAttribution;

  /// No description provided for @currencyRatesMarketHint.
  ///
  /// In en, this message translates to:
  /// **'Market rate: 1 {from} = {rate} {to}'**
  String currencyRatesMarketHint(String from, String rate, String to);

  /// No description provided for @transferDescriptionSameCurrency.
  ///
  /// In en, this message translates to:
  /// **'transfer from {from} to {to}'**
  String transferDescriptionSameCurrency(String from, String to);

  /// No description provided for @currencyRatesUpdateErrorNoCache.
  ///
  /// In en, this message translates to:
  /// **'Could not update rates. Using built-in rates.'**
  String get currencyRatesUpdateErrorNoCache;

  /// No description provided for @currencyRatesInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid positive rate'**
  String get currencyRatesInvalidError;

  /// No description provided for @currencyRatesNoRateBadge.
  ///
  /// In en, this message translates to:
  /// **'No rate'**
  String get currencyRatesNoRateBadge;

  /// No description provided for @currencyRatesDefaultHint.
  ///
  /// In en, this message translates to:
  /// **'Built-in rate: 1 {from} = {rate} {to}'**
  String currencyRatesDefaultHint(String from, String rate, String to);

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get resetFilters;

  /// No description provided for @appLockDelay.
  ///
  /// In en, this message translates to:
  /// **'Auto-lock delay'**
  String get appLockDelay;

  /// No description provided for @appLockDelayImmediate.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get appLockDelayImmediate;

  /// No description provided for @appLockDelaySeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String appLockDelaySeconds(int seconds);

  /// No description provided for @appLockDelayMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String appLockDelayMinutes(int minutes);

  /// No description provided for @walletEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit wallet'**
  String get walletEditTooltip;

  /// No description provided for @dateRangeLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get dateRangeLast7Days;

  /// No description provided for @dateRangeLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get dateRangeLast30Days;

  /// No description provided for @dateRangeThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get dateRangeThisYear;

  /// No description provided for @datePickerSelectRange.
  ///
  /// In en, this message translates to:
  /// **'Select period'**
  String get datePickerSelectRange;

  /// No description provided for @datePickerSelectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get datePickerSelectDate;

  /// No description provided for @datePickerApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get datePickerApply;

  /// No description provided for @listsTitle.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get listsTitle;

  /// No description provided for @shoppingListsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping lists'**
  String get shoppingListsTitle;

  /// No description provided for @listsPlaceholderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping lists will appear here soon.'**
  String get listsPlaceholderSubtitle;

  /// No description provided for @shoppingListsActiveTab.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get shoppingListsActiveTab;

  /// No description provided for @shoppingListsArchiveTab.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get shoppingListsArchiveTab;

  /// No description provided for @shoppingListsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No shopping lists yet'**
  String get shoppingListsEmptyTitle;

  /// No description provided for @shoppingListsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a list to check off items, track a limit, and turn it into an expense.'**
  String get shoppingListsEmptySubtitle;

  /// No description provided for @shoppingListsArchiveEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive is empty'**
  String get shoppingListsArchiveEmptyTitle;

  /// No description provided for @shoppingListsArchiveEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Archived shopping lists will appear here.'**
  String get shoppingListsArchiveEmptySubtitle;

  /// No description provided for @shoppingListCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New list'**
  String get shoppingListCreateTitle;

  /// No description provided for @shoppingListEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit list'**
  String get shoppingListEditTitle;

  /// No description provided for @shoppingListNameLabel.
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get shoppingListNameLabel;

  /// No description provided for @shoppingListNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Groceries'**
  String get shoppingListNameHint;

  /// No description provided for @shoppingListTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a list name'**
  String get shoppingListTitleRequired;

  /// No description provided for @shoppingListLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Budget limit'**
  String get shoppingListLimitLabel;

  /// No description provided for @shoppingListLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get shoppingListLimitHint;

  /// No description provided for @shoppingListWalletLabel.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get shoppingListWalletLabel;

  /// No description provided for @shoppingListBoughtProgress.
  ///
  /// In en, this message translates to:
  /// **'Bought {checked} of {total}'**
  String shoppingListBoughtProgress(Object checked, Object total);

  /// No description provided for @shoppingListEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get shoppingListEditAction;

  /// No description provided for @shoppingListArchiveAction.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get shoppingListArchiveAction;

  /// No description provided for @shoppingListRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get shoppingListRestoreAction;

  /// No description provided for @shoppingListLinkedBadge.
  ///
  /// In en, this message translates to:
  /// **'In expenses'**
  String get shoppingListLinkedBadge;

  /// No description provided for @shoppingProjectedOverage.
  ///
  /// In en, this message translates to:
  /// **'Projected overrun of {amount}'**
  String shoppingProjectedOverage(Object amount);

  /// No description provided for @shoppingListLimitExceededShort.
  ///
  /// In en, this message translates to:
  /// **'Over by {amount}'**
  String shoppingListLimitExceededShort(Object amount);

  /// No description provided for @shoppingListLimitWarningShort.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of limit'**
  String shoppingListLimitWarningShort(Object percent);

  /// No description provided for @shoppingListArchivedToast.
  ///
  /// In en, this message translates to:
  /// **'List moved to archive'**
  String get shoppingListArchivedToast;

  /// No description provided for @shoppingListRestoredToast.
  ///
  /// In en, this message translates to:
  /// **'List restored'**
  String get shoppingListRestoredToast;

  /// No description provided for @shoppingListUndoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get shoppingListUndoAction;

  /// No description provided for @shoppingListNotFound.
  ///
  /// In en, this message translates to:
  /// **'Shopping list not found'**
  String get shoppingListNotFound;

  /// No description provided for @shoppingListCheckedTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Bought'**
  String get shoppingListCheckedTotalLabel;

  /// No description provided for @shoppingListPlannedTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get shoppingListPlannedTotalLabel;

  /// No description provided for @shoppingListAddLimitButton.
  ///
  /// In en, this message translates to:
  /// **'Set limit'**
  String get shoppingListAddLimitButton;

  /// No description provided for @shoppingListTotalPlannedValue.
  ///
  /// In en, this message translates to:
  /// **'Total in list: {amount}'**
  String shoppingListTotalPlannedValue(Object amount);

  /// No description provided for @shoppingListLimitExceededBanner.
  ///
  /// In en, this message translates to:
  /// **'Limit exceeded by {amount}'**
  String shoppingListLimitExceededBanner(Object amount);

  /// No description provided for @shoppingListLimitWarningBanner.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of limit used · {remaining} left'**
  String shoppingListLimitWarningBanner(Object percent, Object remaining);

  /// No description provided for @shoppingListLimitRemainingText.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {amount}'**
  String shoppingListLimitRemainingText(Object amount);

  /// No description provided for @shoppingListTransferToExpense.
  ///
  /// In en, this message translates to:
  /// **'Move to expense'**
  String get shoppingListTransferToExpense;

  /// No description provided for @shoppingListTransferWithAmount.
  ///
  /// In en, this message translates to:
  /// **'Move to expense · {amount}'**
  String shoppingListTransferWithAmount(Object amount);

  /// No description provided for @shoppingListTransferredPrompt.
  ///
  /// In en, this message translates to:
  /// **'Expense saved and linked'**
  String get shoppingListTransferredPrompt;

  /// No description provided for @shoppingListLinkedExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Linked to expense'**
  String get shoppingListLinkedExpenseTitle;

  /// No description provided for @shoppingListSyncAmountAction.
  ///
  /// In en, this message translates to:
  /// **'Update expense amount'**
  String get shoppingListSyncAmountAction;

  /// No description provided for @shoppingListLinkedAmountUpdated.
  ///
  /// In en, this message translates to:
  /// **'Expense amount updated'**
  String get shoppingListLinkedAmountUpdated;

  /// No description provided for @shoppingListUnlinkAction.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get shoppingListUnlinkAction;

  /// No description provided for @shoppingListLinkExistingAction.
  ///
  /// In en, this message translates to:
  /// **'Link existing expense'**
  String get shoppingListLinkExistingAction;

  /// No description provided for @shoppingListNoExpensesToLink.
  ///
  /// In en, this message translates to:
  /// **'No recent expenses found in this wallet'**
  String get shoppingListNoExpensesToLink;

  /// No description provided for @shoppingListEmptyItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'List is empty'**
  String get shoppingListEmptyItemsTitle;

  /// No description provided for @shoppingListEmptyItemsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add items below — prices are optional.'**
  String get shoppingListEmptyItemsSubtitle;

  /// No description provided for @shoppingListCheckedSection.
  ///
  /// In en, this message translates to:
  /// **'Bought ({count})'**
  String shoppingListCheckedSection(Object count);

  /// No description provided for @shoppingItemAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add item...'**
  String get shoppingItemAddHint;

  /// No description provided for @shoppingItemPriceHint.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get shoppingItemPriceHint;

  /// No description provided for @shoppingItemEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get shoppingItemEditTitle;

  /// No description provided for @shoppingItemNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get shoppingItemNameLabel;

  /// No description provided for @shoppingItemNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an item name'**
  String get shoppingItemNameRequired;

  /// No description provided for @shoppingItemPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get shoppingItemPriceLabel;

  /// No description provided for @shoppingListDuplicateAction.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get shoppingListDuplicateAction;

  /// No description provided for @shoppingListDuplicatedToast.
  ///
  /// In en, this message translates to:
  /// **'List duplicated'**
  String get shoppingListDuplicatedToast;

  /// No description provided for @shoppingListUncheckAllAction.
  ///
  /// In en, this message translates to:
  /// **'Uncheck all'**
  String get shoppingListUncheckAllAction;

  /// No description provided for @shoppingListClearCheckedAction.
  ///
  /// In en, this message translates to:
  /// **'Clear bought'**
  String get shoppingListClearCheckedAction;

  /// No description provided for @shoppingListArchivedBanner.
  ///
  /// In en, this message translates to:
  /// **'Archived list — read-only'**
  String get shoppingListArchivedBanner;

  /// No description provided for @shoppingItemDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Item removed'**
  String get shoppingItemDeletedToast;

  /// No description provided for @shoppingItemInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get shoppingItemInvalidNumber;

  /// No description provided for @shoppingItemQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get shoppingItemQuantityLabel;

  /// No description provided for @shoppingItemLineTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {amount}'**
  String shoppingItemLineTotal(Object amount);

  /// No description provided for @shoppingListLimitReachedText.
  ///
  /// In en, this message translates to:
  /// **'Limit reached'**
  String get shoppingListLimitReachedText;

  /// No description provided for @searchListsHint.
  ///
  /// In en, this message translates to:
  /// **'Search lists...'**
  String get searchListsHint;

  /// No description provided for @searchLoansHint.
  ///
  /// In en, this message translates to:
  /// **'Search loans...'**
  String get searchLoansHint;

  /// No description provided for @searchItemsHint.
  ///
  /// In en, this message translates to:
  /// **'Search items...'**
  String get searchItemsHint;

  /// No description provided for @searchNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get searchNothingFound;

  /// No description provided for @shoppingListCopyTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} (copy)'**
  String shoppingListCopyTitle(String title);

  /// No description provided for @shoppingListDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'List deleted'**
  String get shoppingListDeletedToast;

  /// No description provided for @shoppingListCheckedClearedToast.
  ///
  /// In en, this message translates to:
  /// **'Checked items deleted'**
  String get shoppingListCheckedClearedToast;

  /// No description provided for @shoppingUnitPcs.
  ///
  /// In en, this message translates to:
  /// **'pcs'**
  String get shoppingUnitPcs;

  /// No description provided for @shoppingUnitKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get shoppingUnitKg;

  /// No description provided for @shoppingUnitG.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get shoppingUnitG;

  /// No description provided for @shoppingUnitL.
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get shoppingUnitL;

  /// No description provided for @shoppingUnitMl.
  ///
  /// In en, this message translates to:
  /// **'mL'**
  String get shoppingUnitMl;

  /// No description provided for @shoppingUnitPack.
  ///
  /// In en, this message translates to:
  /// **'pack'**
  String get shoppingUnitPack;

  /// No description provided for @shoppingItemEditPriceHint.
  ///
  /// In en, this message translates to:
  /// **'Edit price'**
  String get shoppingItemEditPriceHint;

  /// No description provided for @shoppingItemUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get shoppingItemUnitLabel;

  /// No description provided for @shoppingListLinkSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search expenses...'**
  String get shoppingListLinkSearchHint;

  /// No description provided for @shoppingItemReorderHint.
  ///
  /// In en, this message translates to:
  /// **'Reorder item'**
  String get shoppingItemReorderHint;

  /// No description provided for @loansTitle.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get loansTitle;

  /// No description provided for @loansEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No loans yet'**
  String get loansEmptyTitle;

  /// No description provided for @loansEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track mortgages, car loans, credit cards, and personal debts with payment schedules.'**
  String get loansEmptySubtitle;

  /// No description provided for @loansEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this category'**
  String get loansEmptyFiltered;

  /// No description provided for @loansTotalDebt.
  ///
  /// In en, this message translates to:
  /// **'Total debt'**
  String get loansTotalDebt;

  /// No description provided for @loansActiveCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String loansActiveCount(int count);

  /// No description provided for @loanMonthlyPayment.
  ///
  /// In en, this message translates to:
  /// **'Monthly payment'**
  String get loanMonthlyPayment;

  /// No description provided for @loanOwedToMe.
  ///
  /// In en, this message translates to:
  /// **'Owed to me'**
  String get loanOwedToMe;

  /// No description provided for @loanIOwe.
  ///
  /// In en, this message translates to:
  /// **'I owe'**
  String get loanIOwe;

  /// No description provided for @loanUpcomingPayment.
  ///
  /// In en, this message translates to:
  /// **'Upcoming: {name}'**
  String loanUpcomingPayment(String name);

  /// No description provided for @loanDueToday.
  ///
  /// In en, this message translates to:
  /// **'Payment due today'**
  String get loanDueToday;

  /// No description provided for @loanDueInDays.
  ///
  /// In en, this message translates to:
  /// **'Due in {days} d.'**
  String loanDueInDays(int days);

  /// No description provided for @loanFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get loanFilterAll;

  /// No description provided for @loanFilterCredits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get loanFilterCredits;

  /// No description provided for @loanFilterCreditCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get loanFilterCreditCards;

  /// No description provided for @loanFilterDebts.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get loanFilterDebts;

  /// No description provided for @loanFilterClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get loanFilterClosed;

  /// No description provided for @loanFormNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New loan'**
  String get loanFormNewTitle;

  /// No description provided for @loanFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit loan'**
  String get loanFormEditTitle;

  /// No description provided for @loanTypeAnnuity.
  ///
  /// In en, this message translates to:
  /// **'Annuity'**
  String get loanTypeAnnuity;

  /// No description provided for @loanTypeDifferentiated.
  ///
  /// In en, this message translates to:
  /// **'Differentiated'**
  String get loanTypeDifferentiated;

  /// No description provided for @loanTypeCreditCard.
  ///
  /// In en, this message translates to:
  /// **'Credit card'**
  String get loanTypeCreditCard;

  /// No description provided for @loanTypePersonalDebt.
  ///
  /// In en, this message translates to:
  /// **'Personal debt'**
  String get loanTypePersonalDebt;

  /// No description provided for @loanFieldName.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get loanFieldName;

  /// No description provided for @loanFieldLender.
  ///
  /// In en, this message translates to:
  /// **'Bank / Lender'**
  String get loanFieldLender;

  /// No description provided for @loanFieldPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get loanFieldPerson;

  /// No description provided for @loanFieldPrincipal.
  ///
  /// In en, this message translates to:
  /// **'Loan amount'**
  String get loanFieldPrincipal;

  /// No description provided for @loanFieldCreditLimit.
  ///
  /// In en, this message translates to:
  /// **'Credit limit'**
  String get loanFieldCreditLimit;

  /// No description provided for @loanFieldRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining debt'**
  String get loanFieldRemaining;

  /// No description provided for @loanFieldRate.
  ///
  /// In en, this message translates to:
  /// **'Annual interest rate'**
  String get loanFieldRate;

  /// No description provided for @loanReviewTerm.
  ///
  /// In en, this message translates to:
  /// **'The original term is unavailable. Check the term with your lender after deletion.'**
  String get loanReviewTerm;

  /// No description provided for @loanFieldTermMonths.
  ///
  /// In en, this message translates to:
  /// **'Term (months)'**
  String get loanFieldTermMonths;

  /// No description provided for @loanFieldPaymentDay.
  ///
  /// In en, this message translates to:
  /// **'Payment day'**
  String get loanFieldPaymentDay;

  /// No description provided for @loanFieldGraceEnd.
  ///
  /// In en, this message translates to:
  /// **'Grace period end'**
  String get loanFieldGraceEnd;

  /// No description provided for @loanFieldGraceDays.
  ///
  /// In en, this message translates to:
  /// **'Grace period (days)'**
  String get loanFieldGraceDays;

  /// No description provided for @loanFieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get loanFieldNotes;

  /// No description provided for @loanValidationName.
  ///
  /// In en, this message translates to:
  /// **'Enter a title'**
  String get loanValidationName;

  /// No description provided for @loanValidationAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get loanValidationAmount;

  /// No description provided for @loanCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Add loan'**
  String get loanCreateAction;

  /// No description provided for @loanPayAction.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get loanPayAction;

  /// No description provided for @loanAvailableCredit.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get loanAvailableCredit;

  /// No description provided for @loanClosedBadge.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get loanClosedBadge;

  /// No description provided for @loanArchiveAction.
  ///
  /// In en, this message translates to:
  /// **'Mark as closed'**
  String get loanArchiveAction;

  /// No description provided for @loanRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get loanRestoreAction;

  /// No description provided for @loanPaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get loanPaidLabel;

  /// No description provided for @loanOverpaymentRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining interest'**
  String get loanOverpaymentRemaining;

  /// No description provided for @loanNextPaymentDate.
  ///
  /// In en, this message translates to:
  /// **'Next payment'**
  String get loanNextPaymentDate;

  /// No description provided for @loanPaymentRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get loanPaymentRegular;

  /// No description provided for @loanPaymentEarly.
  ///
  /// In en, this message translates to:
  /// **'Early'**
  String get loanPaymentEarly;

  /// No description provided for @loanPrincipalPart.
  ///
  /// In en, this message translates to:
  /// **'Principal'**
  String get loanPrincipalPart;

  /// No description provided for @loanInterestPart.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get loanInterestPart;

  /// No description provided for @loanStrategyReduceTerm.
  ///
  /// In en, this message translates to:
  /// **'Reduce term'**
  String get loanStrategyReduceTerm;

  /// No description provided for @loanStrategyReducePayment.
  ///
  /// In en, this message translates to:
  /// **'Reduce payment'**
  String get loanStrategyReducePayment;

  /// No description provided for @loanSavedInterest.
  ///
  /// In en, this message translates to:
  /// **'Interest saved'**
  String get loanSavedInterest;

  /// No description provided for @loanMonthsSaved.
  ///
  /// In en, this message translates to:
  /// **'Months saved'**
  String get loanMonthsSaved;

  /// No description provided for @loanNewMonthlyPayment.
  ///
  /// In en, this message translates to:
  /// **'New monthly payment'**
  String get loanNewMonthlyPayment;

  /// No description provided for @loanCreateTransaction.
  ///
  /// In en, this message translates to:
  /// **'Create wallet transaction'**
  String get loanCreateTransaction;

  /// No description provided for @loanScheduleTab.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get loanScheduleTab;

  /// No description provided for @loanHistoryTab.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get loanHistoryTab;

  /// No description provided for @loanNoSchedule.
  ///
  /// In en, this message translates to:
  /// **'No scheduled payments'**
  String get loanNoSchedule;

  /// No description provided for @loanNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments recorded yet'**
  String get loanNoPayments;

  /// No description provided for @loanSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get loanSaveAction;

  /// No description provided for @loanEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get loanEditAction;

  /// No description provided for @loanDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get loanDeleteAction;

  /// No description provided for @loanOverdueDays.
  ///
  /// In en, this message translates to:
  /// **'Overdue by {days} d.'**
  String loanOverdueDays(int days);

  /// No description provided for @loanNotFound.
  ///
  /// In en, this message translates to:
  /// **'Loan not found'**
  String get loanNotFound;

  /// No description provided for @loanFieldStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get loanFieldStartDate;

  /// No description provided for @loanValidationRemainingExceedsPrincipal.
  ///
  /// In en, this message translates to:
  /// **'Remaining cannot exceed principal'**
  String get loanValidationRemainingExceedsPrincipal;

  /// No description provided for @loanValidationTerm.
  ///
  /// In en, this message translates to:
  /// **'Enter a term from 1 to 600 months'**
  String get loanValidationTerm;

  /// No description provided for @loanValidationRate.
  ///
  /// In en, this message translates to:
  /// **'Enter a rate from 0 to 999%'**
  String get loanValidationRate;

  /// No description provided for @loanPaymentExceedsBalance.
  ///
  /// In en, this message translates to:
  /// **'Principal cannot exceed the remaining debt'**
  String get loanPaymentExceedsBalance;

  /// No description provided for @loanAddCard.
  ///
  /// In en, this message translates to:
  /// **'Add card'**
  String get loanAddCard;

  /// No description provided for @loanAddDebt.
  ///
  /// In en, this message translates to:
  /// **'Add debt'**
  String get loanAddDebt;

  /// No description provided for @loanDebtAmount.
  ///
  /// In en, this message translates to:
  /// **'Debt amount'**
  String get loanDebtAmount;

  /// No description provided for @loanReceiveAction.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get loanReceiveAction;

  /// No description provided for @transferFullBalance.
  ///
  /// In en, this message translates to:
  /// **'Full balance'**
  String get transferFullBalance;

  /// No description provided for @loanPaymentDate.
  ///
  /// In en, this message translates to:
  /// **'Payment date'**
  String get loanPaymentDate;

  /// No description provided for @loanWalletAmountHint.
  ///
  /// In en, this message translates to:
  /// **'Wallet: {amount}'**
  String loanWalletAmountHint(String amount);

  /// No description provided for @loanCategoryCredit.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get loanCategoryCredit;

  /// No description provided for @loanSchemeAnnuityHint.
  ///
  /// In en, this message translates to:
  /// **'Equal monthly payments'**
  String get loanSchemeAnnuityHint;

  /// No description provided for @loanSchemeDifferentiatedHint.
  ///
  /// In en, this message translates to:
  /// **'Payments decrease each month'**
  String get loanSchemeDifferentiatedHint;

  /// No description provided for @loanSectionMain.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get loanSectionMain;

  /// No description provided for @loanSectionTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get loanSectionTerms;

  /// No description provided for @loanSectionSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule & wallet'**
  String get loanSectionSchedule;

  /// No description provided for @loanNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get loanNotSet;

  /// No description provided for @loanPaymentDayValue.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String loanPaymentDayValue(int day);

  /// No description provided for @loanTotalInterest.
  ///
  /// In en, this message translates to:
  /// **'Total interest'**
  String get loanTotalInterest;

  /// No description provided for @shoppingNoWallet.
  ///
  /// In en, this message translates to:
  /// **'No wallet'**
  String get shoppingNoWallet;

  /// No description provided for @loanFullPrincipal.
  ///
  /// In en, this message translates to:
  /// **'Full principal'**
  String get loanFullPrincipal;

  /// No description provided for @loanBalanceAfterPayment.
  ///
  /// In en, this message translates to:
  /// **'Balance after payment'**
  String get loanBalanceAfterPayment;

  /// No description provided for @clearAmount.
  ///
  /// In en, this message translates to:
  /// **'Clear amount'**
  String get clearAmount;

  /// No description provided for @shopProduce.
  ///
  /// In en, this message translates to:
  /// **'Fruit and vegetables'**
  String get shopProduce;

  /// No description provided for @shopDairy.
  ///
  /// In en, this message translates to:
  /// **'Dairy'**
  String get shopDairy;

  /// No description provided for @shopMeat.
  ///
  /// In en, this message translates to:
  /// **'Meat and fish'**
  String get shopMeat;

  /// No description provided for @shopDrinks.
  ///
  /// In en, this message translates to:
  /// **'Drinks'**
  String get shopDrinks;

  /// No description provided for @shopPantry.
  ///
  /// In en, this message translates to:
  /// **'Pantry'**
  String get shopPantry;

  /// No description provided for @shopHousehold.
  ///
  /// In en, this message translates to:
  /// **'Household'**
  String get shopHousehold;

  /// No description provided for @shopOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get shopOther;

  /// No description provided for @shopAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get shopAdd;

  /// No description provided for @shopMilk.
  ///
  /// In en, this message translates to:
  /// **'Milk'**
  String get shopMilk;

  /// No description provided for @shopBread.
  ///
  /// In en, this message translates to:
  /// **'Bread'**
  String get shopBread;

  /// No description provided for @shopEggs.
  ///
  /// In en, this message translates to:
  /// **'Eggs'**
  String get shopEggs;

  /// No description provided for @shopRice.
  ///
  /// In en, this message translates to:
  /// **'Rice'**
  String get shopRice;

  /// No description provided for @shopPasta.
  ///
  /// In en, this message translates to:
  /// **'Pasta'**
  String get shopPasta;

  /// No description provided for @shopOil.
  ///
  /// In en, this message translates to:
  /// **'Oil'**
  String get shopOil;

  /// No description provided for @shopSoap.
  ///
  /// In en, this message translates to:
  /// **'Soap'**
  String get shopSoap;

  /// No description provided for @shopDetergent.
  ///
  /// In en, this message translates to:
  /// **'Detergent'**
  String get shopDetergent;

  /// No description provided for @shopBags.
  ///
  /// In en, this message translates to:
  /// **'Trash bags'**
  String get shopBags;

  /// No description provided for @shopWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get shopWater;

  /// No description provided for @shopSnacks.
  ///
  /// In en, this message translates to:
  /// **'Snacks'**
  String get shopSnacks;

  /// No description provided for @shopWipes.
  ///
  /// In en, this message translates to:
  /// **'Wet wipes'**
  String get shopWipes;

  /// No description provided for @undoDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get undoDeleted;

  /// No description provided for @undoArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get undoArchived;

  /// No description provided for @undoRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get undoRestored;

  /// No description provided for @shopBulk.
  ///
  /// In en, this message translates to:
  /// **'Add multiple items'**
  String get shopBulk;

  /// No description provided for @shopLiteral.
  ///
  /// In en, this message translates to:
  /// **'Keep names as typed'**
  String get shopLiteral;

  /// No description provided for @shopMerge.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get shopMerge;

  /// No description provided for @shopMissing.
  ///
  /// In en, this message translates to:
  /// **'No price'**
  String get shopMissing;

  /// No description provided for @shopPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get shopPlan;

  /// No description provided for @shopForecast.
  ///
  /// In en, this message translates to:
  /// **'Vs plan'**
  String get shopForecast;

  /// No description provided for @shopActual.
  ///
  /// In en, this message translates to:
  /// **'Actual unit price'**
  String get shopActual;

  /// No description provided for @shopMode.
  ///
  /// In en, this message translates to:
  /// **'Shopping mode'**
  String get shopMode;

  /// No description provided for @shopFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish shopping'**
  String get shopFinish;

  /// No description provided for @shopMove.
  ///
  /// In en, this message translates to:
  /// **'Move remaining items to a new list'**
  String get shopMove;

  /// No description provided for @shopTemplate.
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get shopTemplate;

  /// No description provided for @shopRefresh.
  ///
  /// In en, this message translates to:
  /// **'Update prices'**
  String get shopRefresh;

  /// No description provided for @shopHistory.
  ///
  /// In en, this message translates to:
  /// **'Price history'**
  String get shopHistory;

  /// No description provided for @shopPin.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get shopPin;

  /// No description provided for @shopClear.
  ///
  /// In en, this message translates to:
  /// **'Clear suggestions and favorites'**
  String get shopClear;

  /// No description provided for @shopBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get shopBarcode;

  /// No description provided for @shopReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get shopReceipt;

  /// No description provided for @shopScanError.
  ///
  /// In en, this message translates to:
  /// **'Could not read the photo'**
  String get shopScanError;

  /// No description provided for @shopManual.
  ///
  /// In en, this message translates to:
  /// **'Manual order'**
  String get shopManual;

  /// No description provided for @shopRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get shopRecent;

  /// No description provided for @shopFrequent.
  ///
  /// In en, this message translates to:
  /// **'Frequent'**
  String get shopFrequent;

  /// No description provided for @periodLastYear.
  ///
  /// In en, this message translates to:
  /// **'Last year'**
  String get periodLastYear;

  /// No description provided for @profileCurrencyAndRates.
  ///
  /// In en, this message translates to:
  /// **'Currency & rates'**
  String get profileCurrencyAndRates;

  /// No description provided for @profileSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get profileSecurity;

  /// No description provided for @shopCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get shopCamera;

  /// No description provided for @shopGallery.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get shopGallery;

  /// No description provided for @planFree.
  ///
  /// In en, this message translates to:
  /// **'Available this month'**
  String get planFree;

  /// No description provided for @planDaily.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get planDaily;

  /// No description provided for @planGoals.
  ///
  /// In en, this message translates to:
  /// **'Savings goals'**
  String get planGoals;

  /// No description provided for @planTarget.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get planTarget;

  /// No description provided for @planDeposit.
  ///
  /// In en, this message translates to:
  /// **'Set aside'**
  String get planDeposit;

  /// No description provided for @planRelease.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get planRelease;

  /// No description provided for @planDue.
  ///
  /// In en, this message translates to:
  /// **'Target date'**
  String get planDue;

  /// No description provided for @planNote.
  ///
  /// In en, this message translates to:
  /// **'Estimate for this wallet only. Excludes future income. Check scheduled expenses and same-currency loans for duplicates.'**
  String get planNote;

  /// No description provided for @planRemove.
  ///
  /// In en, this message translates to:
  /// **'Delete the goal and release its savings?'**
  String get planRemove;

  /// No description provided for @planPin.
  ///
  /// In en, this message translates to:
  /// **'Pin template'**
  String get planPin;

  /// No description provided for @planUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin template'**
  String get planUnpin;

  /// No description provided for @planChange.
  ///
  /// In en, this message translates to:
  /// **'Change vs previous period'**
  String get planChange;

  /// No description provided for @planLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest change'**
  String get planLargest;

  /// No description provided for @planLeft.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get planLeft;

  /// No description provided for @uxMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get uxMore;

  /// No description provided for @uxNav.
  ///
  /// In en, this message translates to:
  /// **'Bottom navigation'**
  String get uxNav;

  /// No description provided for @uxHow.
  ///
  /// In en, this message translates to:
  /// **'How is this calculated?'**
  String get uxHow;

  /// No description provided for @uxShort.
  ///
  /// In en, this message translates to:
  /// **'Shortfall'**
  String get uxShort;

  /// No description provided for @uxOver.
  ///
  /// In en, this message translates to:
  /// **'Over budget by'**
  String get uxOver;

  /// No description provided for @uxCreate.
  ///
  /// In en, this message translates to:
  /// **'Create goal'**
  String get uxCreate;

  /// No description provided for @uxLimit.
  ///
  /// In en, this message translates to:
  /// **'Available to move'**
  String get uxLimit;

  /// No description provided for @uxExtra.
  ///
  /// In en, this message translates to:
  /// **'This exceeds the available balance. Continue?'**
  String get uxExtra;

  /// No description provided for @uxAgain.
  ///
  /// In en, this message translates to:
  /// **'Save and add another'**
  String get uxAgain;

  /// No description provided for @uxDraft.
  ///
  /// In en, this message translates to:
  /// **'Restore draft?'**
  String get uxDraft;

  /// No description provided for @uxOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get uxOpening;

  /// No description provided for @uxSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get uxSkip;

  /// No description provided for @uxBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get uxBackup;

  /// No description provided for @uxLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest expense'**
  String get uxLargest;

  /// No description provided for @uxHint.
  ///
  /// In en, this message translates to:
  /// **'Hold + for shortcuts. Swipe right to repeat a transaction.'**
  String get uxHint;

  /// No description provided for @uxAfter.
  ///
  /// In en, this message translates to:
  /// **'After purchase'**
  String get uxAfter;

  /// No description provided for @uxTrack.
  ///
  /// In en, this message translates to:
  /// **'What do you want to track?'**
  String get uxTrack;

  /// No description provided for @uxFail.
  ///
  /// In en, this message translates to:
  /// **'Could not save changes. Please try again.'**
  String get uxFail;

  /// No description provided for @uxFinish.
  ///
  /// In en, this message translates to:
  /// **'Goal reached!'**
  String get uxFinish;

  /// No description provided for @uxNew.
  ///
  /// In en, this message translates to:
  /// **'New this period'**
  String get uxNew;

  /// No description provided for @uxGoalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose a goal and set money aside. Your wallet balance stays the same.'**
  String get uxGoalsEmpty;

  /// No description provided for @uxChart.
  ///
  /// In en, this message translates to:
  /// **'Change chart'**
  String get uxChart;

  /// No description provided for @uxSaved.
  ///
  /// In en, this message translates to:
  /// **'Transaction saved'**
  String get uxSaved;

  /// No description provided for @uxRise.
  ///
  /// In en, this message translates to:
  /// **'Spending increased by'**
  String get uxRise;

  /// No description provided for @uxFall.
  ///
  /// In en, this message translates to:
  /// **'Spending decreased by'**
  String get uxFall;

  /// No description provided for @uxNoBackup.
  ///
  /// In en, this message translates to:
  /// **'No backups yet'**
  String get uxNoBackup;

  /// No description provided for @walletCurrencyLocked.
  ///
  /// In en, this message translates to:
  /// **'This wallet already has data. To use another currency, create a wallet and transfer money to it.'**
  String get walletCurrencyLocked;

  /// No description provided for @monthPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly plan'**
  String get monthPlanTitle;

  /// No description provided for @missedTransactions.
  ///
  /// In en, this message translates to:
  /// **'Missed transactions'**
  String get missedTransactions;

  /// No description provided for @hideKeypad.
  ///
  /// In en, this message translates to:
  /// **'Hide keyboard'**
  String get hideKeypad;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'ko',
    'pl',
    'pt',
    'ru',
    'tr',
    'uk',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
