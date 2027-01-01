// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get betweenWallets => 'Między kontami';

  @override
  String get shoppingAfterAll => 'Po zakupach';

  @override
  String get loanUsed => 'Wykorzystano';

  @override
  String get yes => 'Tak';

  @override
  String get no => 'Nie';

  @override
  String get bottomSheetClose => 'Zamknij';

  @override
  String get light => 'Jasny';

  @override
  String get dark => 'Ciemny';

  @override
  String get homeButtonIncome => 'Przychód';

  @override
  String get homeButtonExpense => 'Wydatek';

  @override
  String get profileTitle => 'Ustawienia';

  @override
  String get profileTheme => 'Motyw';

  @override
  String get profileMainCurrency => 'Główna waluta';

  @override
  String get profileSupport => 'Wsparcie';

  @override
  String get profileEdit => 'Edytuj';

  @override
  String get settingWalletTitleAdd => 'Utwórz portfel';

  @override
  String get settingWalletTitleUpdate => 'Ustawienia bieżącego portfela';

  @override
  String get settingWalletName => 'Nazwa*';

  @override
  String get settingWalletDescription => 'Uwaga';

  @override
  String get settingWalletCurrency => 'Waluta*';

  @override
  String get settingWalletShowBalance => 'Pokazuj saldo na stronie głównej';

  @override
  String get settingWalletIsRoundUp => 'Zaokrąglaj kwoty do całych';

  @override
  String get settingWalletButtonAdd => 'Dodaj portfel';

  @override
  String get settingWalletButtonSave => 'Zapisz';

  @override
  String get settingWalletErrorName => 'Wprowadź nazwę';

  @override
  String get settingWalletErrorCurrency => 'Wybierz walutę';

  @override
  String get walletItemName => 'nazwa';

  @override
  String get walletItemDescription => 'uwaga';

  @override
  String get currentWalletBottomTitle => 'Twoje portfele';

  @override
  String get tranItemToday => 'dzisiaj';

  @override
  String get tranItemYesterday => 'wczoraj';

  @override
  String get tranItemIncome => 'dochody z';

  @override
  String get tranItemExpense => 'wydatki na';

  @override
  String get tranItemErrorAmount => 'Wprowadź kwotę';

  @override
  String get tranItemErrorCategory => 'Wprowadź kategorię';

  @override
  String get dialogDeleteTitle => 'Potwierdź';

  @override
  String get dialogDeleteContent => 'Czy na pewno chcesz usunąć ten element?';

  @override
  String get dialogDeleteDelete => 'Usuń';

  @override
  String get dialogDeleteCancel => 'Anuluj';

  @override
  String get analyticsTitle => 'Analityka';

  @override
  String get analyticsCategoryItemCount => 'transakcji';

  @override
  String analyticsCategoryPeriod(String period) {
    return '$period';
  }

  @override
  String analyticsCategoryEmpty(String period) {
    return 'Brak analizy za okres $period';
  }

  @override
  String get analyticsCategoryEmptyDesc =>
      'Dodaj transakcje lub wybierz inny okres, aby zobaczyć szczegółowe wykresy analityczne.';

  @override
  String get analyticsIncome => 'Dochody';

  @override
  String get analyticsExpenses => 'Wydatki';

  @override
  String get analyticsTotal => 'Razem';

  @override
  String get analyticsTurnover => 'Łączny obrót';

  @override
  String get analyticsTotalPeriod => 'Łącznie';

  @override
  String get walletFieldEmpty => 'Wybierz portfel';

  @override
  String get transferTitle => 'Przelew między portfelami';

  @override
  String get transferAmount => 'Kwota';

  @override
  String get transferExchangeRate => 'Kurs wymiany';

  @override
  String get transferTotal => 'Suma';

  @override
  String get transferDone => 'Gotowe';

  @override
  String get transferErrorWallet => 'Wybierz różne portfele';

  @override
  String transferDescription(String from, String to, String rate) {
    return 'przelew z $from do $to, kurs wymiany $rate';
  }

  @override
  String get from => 'Z';

  @override
  String get to => 'Do';

  @override
  String get rfcSalary => 'Wynagrodzenie';

  @override
  String get rfcBonuses => 'Premie';

  @override
  String get rfcGifts => 'Prezenty';

  @override
  String get rfcSales => 'Sprzedaż';

  @override
  String get rfcInvestments => 'Inwestycje';

  @override
  String get rfcRent => 'Czynsz';

  @override
  String get rfcFreelance => 'Freelance';

  @override
  String get rfcDividends => 'Dywidendy';

  @override
  String get rfcTaxRefunds => 'Zwroty podatkowe';

  @override
  String get rfcCashback => 'Cashback';

  @override
  String get rfcOtherIncome => 'Inne dochody';

  @override
  String get rfcFoodAndDrinks => 'Jedzenie i napoje';

  @override
  String get rfcGroceries => 'Zakupy spożywcze';

  @override
  String get rfcRestaurantsAndCafes => 'Restauracje i kawiarnie';

  @override
  String get rfcTransport => 'Transport';

  @override
  String get rfcPublicTransport => 'Transport publiczny';

  @override
  String get rfcPrivateTransport => 'Transport prywatny';

  @override
  String get rfcFuel => 'Paliwo';

  @override
  String get rfcParking => 'Parking';

  @override
  String get rfcHousing => 'Mieszkanie';

  @override
  String get rfcRentExpenses => 'Czynsz';

  @override
  String get rfcMortgage => 'Kredyt hipoteczny';

  @override
  String get rfcUtilities => 'Media';

  @override
  String get rfcRepairsAndMaintenance => 'Naprawy i konserwacja';

  @override
  String get rfcClothingAndFootwear => 'Odzież i obuwie';

  @override
  String get rfcHealth => 'Zdrowie';

  @override
  String get rfcMedicine => 'Leki';

  @override
  String get rfcInsurance => 'Ubezpieczenie';

  @override
  String get rfcDoctorVisits => 'Wizyty u lekarza';

  @override
  String get rfcEntertainment => 'Rozrywka';

  @override
  String get rfcMoviesAndTheater => 'Filmy i teatr';

  @override
  String get rfcTravelAndVacations => 'Podróże i wakacje';

  @override
  String get rfcHobbies => 'Hobby';

  @override
  String get rfcSportsAndFitness => 'Sport i fitness';

  @override
  String get rfcGymMemberships => 'Karnety na siłownię';

  @override
  String get rfcSportsEvents => 'Wydarzenia sportowe';

  @override
  String get rfcEducation => 'Edukacja';

  @override
  String get rfcCoursesAndTraining => 'Kursy i szkolenia';

  @override
  String get rfcLearningMaterials => 'Materiały edukacyjne';

  @override
  String get rfcLoansAndDebts => 'Pożyczki i długi';

  @override
  String get rfcLoanPayments => 'Spłaty pożyczek';

  @override
  String get rfcLoanInterest => 'Odsetki od pożyczek';

  @override
  String get rfcPets => 'Zwierzęta';

  @override
  String get rfcFoodAndCare => 'Jedzenie i opieka';

  @override
  String get rfcVeterinary => 'Weterynarz';

  @override
  String get rfcGiftsAndCharity => 'Prezenty i charytatywność';

  @override
  String get rfcInternetAndCommunication => 'Internet i komunikacja';

  @override
  String get rfcPersonalExpenses => 'Wydatki osobiste';

  @override
  String get rfcInvestmentsExpenses => 'Inwestycje';

  @override
  String get rfcOtherExpenses => 'Inne wydatki';

  @override
  String get rfcTransfer => 'Przelew';

  @override
  String get rfcAuto => 'Auto';

  @override
  String get rfcAutoFuel => 'Paliwo';

  @override
  String get rfcAutoMaintenance => 'Konserwacja';

  @override
  String get rfcAutoInsurance => 'Ubezpieczenie';

  @override
  String get rfcAutoRepairs => 'Naprawy';

  @override
  String get rfcAutoParking => 'Parking';

  @override
  String get rfcAutoCarTolls => 'Opłaty drogowe';

  @override
  String get rfcAutoCarWash => 'Myjnia samochodowa';

  @override
  String get rfcAutoTires => 'Opony';

  @override
  String get rfcAutoRegistration => 'Rejestracja';

  @override
  String get settingTranTitle => 'Edycja';

  @override
  String get settingTranTitleNew => 'Nowa transakcja';

  @override
  String get settingTranSave => 'Zapisz';

  @override
  String get settingTranIncome => 'Dochód';

  @override
  String get settingTranExpenses => 'Wydatek';

  @override
  String get settingTranDescription => 'Uwaga';

  @override
  String get totalSum => 'Aktualne saldo';

  @override
  String get incomesSum => 'Przychody';

  @override
  String get expensesSum => 'Wydatki';

  @override
  String get backupTitle => 'Archiwizacja i odzyskiwanie';

  @override
  String get backupButton => 'Archiwizacja i odzyskiwanie';

  @override
  String get backupFilename => 'Nazwa pliku';

  @override
  String get backupSize => 'Rozmiar';

  @override
  String get backupArchiving => 'Utwórz kopię zapasową';

  @override
  String get backupRecovery => 'Przywróć z kopii';

  @override
  String get walletsTitle => 'Moje portfele';

  @override
  String get walletsButton => 'Moje portfele';

  @override
  String get transactionsTitle => 'Transakcje';

  @override
  String get error => 'Błąd';

  @override
  String get success => 'Sukces';

  @override
  String get backupSavedSuccess => 'Kopia zapasowa zapisana pomyślnie';

  @override
  String get backupRestoredSuccess => 'Dane przywrócone pomyślnie';

  @override
  String get backupCancelled => 'Zapisywanie kopii zapasowej anulowane';

  @override
  String get backupErrorMsg =>
      'Wybrany plik nie jest prawidłową kopią zapasową Pecunii';

  @override
  String get backupRestoreConfirmTitle => 'Przywrócić dane?';

  @override
  String get backupRestoreConfirmContent =>
      'Bieżące dane zostaną całkowicie zastąpione wybraną kopią zapasową. Tej operacji nie można cofnąć.';

  @override
  String get appLockTitle => 'Aplikacja zablokowana';

  @override
  String get appLockSubtitle => 'Odblokuj, aby otworzyć finanse';

  @override
  String get appLockPinLabel => 'PIN';

  @override
  String get appLockPinError => 'Nieprawidłowy PIN';

  @override
  String get appLockUnlock => 'Odblokuj';

  @override
  String get appLockUseBiometric => 'Użyj biometrii';

  @override
  String get appLockBiometricReason => 'Odblokuj Pecunię';

  @override
  String get appLockEnable => 'Blokada aplikacji';

  @override
  String get appLockSetPinTitle => 'Ustaw PIN';

  @override
  String get appLockSetPinContent =>
      'Wybierz PIN składający się z co najmniej 4 cyfr';

  @override
  String get appLockSavePin => 'Zapisz PIN';

  @override
  String get appLockBiometricEnable => 'Odblokuj biometrią';

  @override
  String get appLockChangePin => 'Zmień PIN';

  @override
  String get appLockChangePinTitle => 'Zmień PIN';

  @override
  String get appLockBiometricError => 'Nie udało się uwierzytelnić biometrią';

  @override
  String get labelSubcategory => 'Podkategoria';

  @override
  String get startupErrorTitle => 'Nie udało się uruchomić aplikacji';

  @override
  String get startupErrorRetry => 'Spróbuj ponownie';

  @override
  String get dataLoadError => 'Nie udało się załadować danych';

  @override
  String get routeErrorTitle => 'Nie znaleziono strony';

  @override
  String get routeErrorHome => 'Strona główna';

  @override
  String get walletDeleteLastError => 'Nie można usunąć ostatniego portfela';

  @override
  String get monthlySummary => 'Podsumowanie miesiąca';

  @override
  String get searchPlaceholder => 'Szukaj według opisu, kategorii lub kwoty...';

  @override
  String get emptySearchTitle => 'Nic nie znaleziono';

  @override
  String get emptySearchDesc =>
      'Spróbuj zmienić zapytanie lub zresetować filtry.';

  @override
  String get emptyTransactionsTitle => 'Brak transakcji';

  @override
  String get emptyTransactionsDesc =>
      'W tej kategorii w wybranym okresie nie znaleziono żadnych operacji.';

  @override
  String get totalForPeriod => 'Łącznie za okres';

  @override
  String get dateToday => 'Dzisiaj';

  @override
  String get dateTomorrow => 'Jutro';

  @override
  String get timeLabel => 'Godzina';

  @override
  String get dateYesterday => 'Wczoraj';

  @override
  String get emptyHistoryTitle => 'Historia jest pusta';

  @override
  String get emptyHistoryDesc =>
      'Tutaj będą wyświetlane Twoje ostatnie transakcje dla tego portfela.';

  @override
  String get profileDonate => 'Wesprzyj projekt';

  @override
  String get donateTitle => 'Wsparcie projektu';

  @override
  String get donateThanks => 'Dziękujemy za korzystanie z Pecunii!';

  @override
  String get donateDescription =>
      'Jeśli podoba Ci się aplikacja, możesz wesprzeć autora darowizną lub napisać swoje opinie i sugestie na e-mail.';

  @override
  String get donateContactAuthor => 'Skontaktuj się z autorem';

  @override
  String get donateCrypto => 'Przekaż darowiznę w krypto';

  @override
  String get donateCopied => 'Adres skopiowany do schowka';

  @override
  String get categoriesTitle => 'Kategorie';

  @override
  String get categoriesButton => 'Kategorie';

  @override
  String get categoriesCustomSection => 'Własne kategorie';

  @override
  String get categoriesBuiltInSection => 'Wbudowane kategorie';

  @override
  String get categoriesAdd => 'Nowa kategoria';

  @override
  String get categoriesAddSubcategory => 'Nowa podkategoria';

  @override
  String get categoriesEdit => 'Edytuj kategorię';

  @override
  String get categoriesEditSubcategory => 'Edytuj podkategorię';

  @override
  String get categoriesNameHint => 'Nazwa kategorii';

  @override
  String get categoriesNameEmptyError => 'Wpisz nazwę kategorii';

  @override
  String get categoriesIconLabel => 'Ikona';

  @override
  String get categoriesArchive => 'Archiwizuj';

  @override
  String get categoriesRestore => 'Przywróć';

  @override
  String get categoriesArchivedBadge => 'W archiwum';

  @override
  String get categoriesShowArchived => 'Pokaż zarchiwizowane';

  @override
  String get categoriesEmptyCustom => 'Brak własnych kategorii';

  @override
  String get homeButtonTransfer => 'Przelew';

  @override
  String get profileLanguage => 'Język';

  @override
  String get profileAppearance => 'Wygląd';

  @override
  String get profileManagement => 'Zarządzanie';

  @override
  String get profileAbout => 'O aplikacji';

  @override
  String get themeSystem => 'Systemowy';

  @override
  String get analyticsPeriodYear => 'Rok';

  @override
  String get analyticsPeriodMonth => 'Miesiąc';

  @override
  String get analyticsPeriodDay => 'Dzień';

  @override
  String get analyticsPrevPeriod => 'Poprzedni okres';

  @override
  String get analyticsNextPeriod => 'Następny okres';

  @override
  String transactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcji',
      few: '$count transakcje',
      one: '$count transakcja',
    );
    return '$_temp0';
  }

  @override
  String get transferNeedTwoWallets =>
      'Do przelewu potrzebne są co najmniej dwa portfele';

  @override
  String get swapWallets => 'Zamień portfele';

  @override
  String get transferRateDirection => 'Odwróć kierunek kursu';

  @override
  String get backupDescription =>
      'Zapisz kopię zapasową bazy danych na urządzeniu lub przywróć dane z pliku .db.';

  @override
  String get backupRestoreConfirmAction => 'Przywróć';

  @override
  String get balanceHidden => 'Ukryto';

  @override
  String get categoryHide => 'Ukryj kategorię';

  @override
  String get categoryShow => 'Pokaż kategorię';

  @override
  String get walletEdit => 'Edytuj portfel';

  @override
  String get searchClear => 'Wyczyść wyszukiwanie';

  @override
  String get navHome => 'Główna';

  @override
  String get periodThisMonth => 'Ten miesiąc';

  @override
  String get periodLastMonth => 'Poprzedni';

  @override
  String get periodCustom => 'Własny';

  @override
  String get categoryAddShort => 'Dodaj';

  @override
  String get transactionDeleted => 'Transakcja usunięta';

  @override
  String get undoAction => 'Cofnij';

  @override
  String analyticsVsPrevious(String delta) {
    return '$delta vs poprz.';
  }

  @override
  String get analyticsAllWallets => 'Wszystkie portfele';

  @override
  String budgetDialogTitle(String category) {
    return 'Limit miesięczny: $category';
  }

  @override
  String get budgetMonthlyLimit => 'Limit miesięczny';

  @override
  String get budgetClear => 'Usuń';

  @override
  String get backupWrongPassword => 'Nieprawidłowe hasło kopii zapasowej';

  @override
  String get backupPasswordCreateTitle => 'Zabezpiecz kopię';

  @override
  String get backupPasswordCreateHint =>
      'Wprowadź hasło. Będzie potrzebne do przywrócenia kopii na innym urządzeniu lub po ponownej instalacji.';

  @override
  String get backupPasswordRestoreTitle => 'Hasło kopii zapasowej';

  @override
  String get backupPasswordRestoreHint =>
      'Wprowadź hasło użyte podczas tworzenia tej kopii zapasowej.';

  @override
  String get backupPasswordLabel => 'Hasło';

  @override
  String get backupPasswordConfirmLabel => 'Potwierdź hasło';

  @override
  String get backupPasswordEmptyError => 'Wprowadź hasło';

  @override
  String get backupPasswordMismatchError => 'Hasła nie są identyczne';

  @override
  String get backupPasswordSubmit => 'Kontynuuj';

  @override
  String get tranRepeatLabel => 'Powtarzaj';

  @override
  String get tranRepeatNone => 'Nie powtarzaj';

  @override
  String get tranRepeatWeekly => 'Co tydzień';

  @override
  String get tranRepeatMonthly => 'Co miesiąc';

  @override
  String budgetWarningAlert(String category, int percent) {
    return 'Budżet $category osiągnął $percent%';
  }

  @override
  String budgetExceededAlert(String category, int percent) {
    return 'Budżet $category przekroczony ($percent%)';
  }

  @override
  String get backupExportCsv => 'Eksportuj CSV';

  @override
  String get recurringTitle => 'Transakcje cykliczne';

  @override
  String get recurringEmptyTitle => 'Brak transakcji cyklicznych';

  @override
  String get recurringEmptySubtitle =>
      'Dodaj harmonogram subskrypcji, czynszu lub pensji';

  @override
  String get recurringAdd => 'Nowa reguła cykliczna';

  @override
  String get recurringEdit => 'Edytuj regułę';

  @override
  String get recurringPause => 'Wstrzymaj';

  @override
  String get recurringResume => 'Wznów';

  @override
  String get recurringPaused => 'Wstrzymana';

  @override
  String recurringNextRun(String date) {
    return 'Następna: $date';
  }

  @override
  String get currencyRatesTitle => 'Kursy walut';

  @override
  String get currencyRatesSubtitle =>
      'Używane do przeliczania sald na główną walutę';

  @override
  String currencyRatesBaseInfo(String currency) {
    return 'Waluta bazowa: $currency';
  }

  @override
  String get currencyRatesActiveSection => 'Waluty portfeli i własne';

  @override
  String get currencyRatesOtherSection => 'Inne waluty';

  @override
  String get currencyRatesCustomBadge => 'Własny';

  @override
  String currencyRatesEditTitle(String from, String to) {
    return 'Kurs $from do $to';
  }

  @override
  String get currencyRatesUseDefault => 'Domyślny';

  @override
  String get currencyRatesResetAll => 'Resetuj wszystko';

  @override
  String get currencyRatesResetConfirm =>
      'Zresetować wszystkie własne kursy walut?';

  @override
  String get currencyRatesAdd => 'Dodaj walutę';

  @override
  String get backupImportCsv => 'Importuj CSV';

  @override
  String get backupImportCsvAction => 'Importuj';

  @override
  String get backupCsvEmpty => 'Nie znaleziono poprawnych transakcji w CSV';

  @override
  String backupCsvPreviewCount(int count) {
    return 'Transakcje do importu: $count';
  }

  @override
  String backupCsvPreviewNewWallets(String wallets) {
    return 'Nowe portfele do utworzenia: $wallets';
  }

  @override
  String backupCsvPreviewSkipped(int count) {
    return 'Pominięte wiersze: $count';
  }

  @override
  String backupCsvImported(int count) {
    return 'Zaimportowano transakcji: $count';
  }

  @override
  String get walletLabel => 'Portfel';

  @override
  String get currencyRatesSourceSection => 'Źródło kursów';

  @override
  String get currencyRatesSourceFawaz => 'Fawaz Ahmed API';

  @override
  String get currencyRatesSourceFawazDesc =>
      'jsDelivr CDN · 150+ walut, codziennie';

  @override
  String get currencyRatesSourceExchangeRate => 'ExchangeRate-API';

  @override
  String get currencyRatesSourceExchangeRateDesc =>
      'Open Access · 150+ walut, codziennie';

  @override
  String get currencyRatesSourceManual => 'Ręcznie (offline)';

  @override
  String get currencyRatesSourceManualDesc =>
      'Bez sieci, wbudowane i własne kursy';

  @override
  String get currencyRatesUpdating => 'Aktualizowanie kursów...';

  @override
  String currencyRatesUpdatedAt(String date) {
    return 'Zaktualizowano: $date';
  }

  @override
  String get currencyRatesNeverUpdated => 'Jeszcze nie zaktualizowano';

  @override
  String get currencyRatesOfflineHint => 'Automatyczna aktualizacja wyłączona';

  @override
  String get currencyRatesUpdateNow => 'Aktualizuj teraz';

  @override
  String get currencyRatesRetry => 'Ponów';

  @override
  String get currencyRatesUpdateError =>
      'Nie udało się zaktualizować. Użyto pamięci podręcznej.';

  @override
  String currencyRatesFallbackNotice(String source) {
    return 'Zaktualizowano przez źródło zapasowe ($source)';
  }

  @override
  String get currencyRatesApiBadge => 'API';

  @override
  String get currencyRatesAttribution => 'Kursy z ExchangeRate-API';

  @override
  String currencyRatesMarketHint(String from, String rate, String to) {
    return 'Kurs rynkowy: 1 $from = $rate $to';
  }

  @override
  String transferDescriptionSameCurrency(String from, String to) {
    return 'przelew z $from do $to';
  }

  @override
  String get currencyRatesUpdateErrorNoCache =>
      'Nie udało się zaktualizować kursów. Użyto kursów wbudowanych.';

  @override
  String get currencyRatesInvalidError => 'Wpisz prawidłowy dodatni kurs';

  @override
  String get currencyRatesNoRateBadge => 'Brak kursu';

  @override
  String currencyRatesDefaultHint(String from, String rate, String to) {
    return 'Kurs wbudowany: 1 $from = $rate $to';
  }

  @override
  String get resetFilters => 'Resetuj filtry';

  @override
  String get appLockDelay => 'Automatyczna blokada';

  @override
  String get appLockDelayImmediate => 'Natychmiast';

  @override
  String appLockDelaySeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String appLockDelayMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get walletEditTooltip => 'Edytuj portfel';

  @override
  String get dateRangeLast7Days => 'Ostatnie 7 dni';

  @override
  String get dateRangeLast30Days => 'Ostatnie 30 dni';

  @override
  String get dateRangeThisYear => 'Ten rok';

  @override
  String get datePickerSelectRange => 'Wybierz okres';

  @override
  String get datePickerSelectDate => 'Wybierz datę';

  @override
  String get datePickerApply => 'Zastosuj';

  @override
  String get listsTitle => 'Listy';

  @override
  String get shoppingListsTitle => 'Listy zakupów';

  @override
  String get listsPlaceholderSubtitle =>
      'Listy zakupów pojawią się tutaj wkrótce.';

  @override
  String get shoppingListsActiveTab => 'Aktywne';

  @override
  String get shoppingListsArchiveTab => 'Archiwum';

  @override
  String get shoppingListsEmptyTitle => 'Brak list zakupów';

  @override
  String get shoppingListsEmptySubtitle =>
      'Utwórz listę, aby odhaczać zakupy, pilnować limitu i zamienić ją w wydatek.';

  @override
  String get shoppingListsArchiveEmptyTitle => 'Archiwum jest puste';

  @override
  String get shoppingListsArchiveEmptySubtitle =>
      'Zarchiwizowane listy pojawią się tutaj.';

  @override
  String get shoppingListCreateTitle => 'Nowa lista';

  @override
  String get shoppingListEditTitle => 'Edytuj listę';

  @override
  String get shoppingListNameLabel => 'Nazwa listy';

  @override
  String get shoppingListNameHint => 'np. Zakupy';

  @override
  String get shoppingListTitleRequired => 'Wpisz nazwę listy';

  @override
  String get shoppingListLimitLabel => 'Limit budżetu';

  @override
  String get shoppingListLimitHint => 'Opcjonalnie';

  @override
  String get shoppingListWalletLabel => 'Portfel';

  @override
  String shoppingListBoughtProgress(Object checked, Object total) {
    return 'Kupiono $checked z $total';
  }

  @override
  String get shoppingListEditAction => 'Edytuj';

  @override
  String get shoppingListArchiveAction => 'Archiwizuj';

  @override
  String get shoppingListRestoreAction => 'Przywróć';

  @override
  String get shoppingListLinkedBadge => 'W wydatkach';

  @override
  String shoppingProjectedOverage(Object amount) {
    return 'Przewidywane przekroczenie o $amount';
  }

  @override
  String shoppingListLimitExceededShort(Object amount) {
    return 'Przekroczono o $amount';
  }

  @override
  String shoppingListLimitWarningShort(Object percent) {
    return '$percent% limitu';
  }

  @override
  String get shoppingListArchivedToast => 'Przeniesiono do archiwum';

  @override
  String get shoppingListRestoredToast => 'Przywrócono listę';

  @override
  String get shoppingListUndoAction => 'Cofnij';

  @override
  String get shoppingListNotFound => 'Nie znaleziono listy zakupów';

  @override
  String get shoppingListCheckedTotalLabel => 'Kupiono';

  @override
  String get shoppingListPlannedTotalLabel => 'Razem';

  @override
  String get shoppingListAddLimitButton => 'Ustaw limit';

  @override
  String shoppingListTotalPlannedValue(Object amount) {
    return 'Razem na liście: $amount';
  }

  @override
  String shoppingListLimitExceededBanner(Object amount) {
    return 'Limit przekroczony o $amount';
  }

  @override
  String shoppingListLimitWarningBanner(Object percent, Object remaining) {
    return 'Wykorzystano $percent% limitu · pozostało $remaining';
  }

  @override
  String shoppingListLimitRemainingText(Object amount) {
    return 'Pozostało: $amount';
  }

  @override
  String get shoppingListTransferToExpense => 'Przenieś do wydatków';

  @override
  String shoppingListTransferWithAmount(Object amount) {
    return 'Przenieś do wydatków · $amount';
  }

  @override
  String get shoppingListTransferredPrompt => 'Wydatek zapisany i powiązany';

  @override
  String get shoppingListLinkedExpenseTitle => 'Powiązano z wydatkiem';

  @override
  String get shoppingListSyncAmountAction => 'Zaktualizuj kwotę wydatku';

  @override
  String get shoppingListLinkedAmountUpdated => 'Kwota wydatku zaktualizowana';

  @override
  String get shoppingListUnlinkAction => 'Odłącz';

  @override
  String get shoppingListLinkExistingAction => 'Powiąż istniejący wydatek';

  @override
  String get shoppingListNoExpensesToLink =>
      'Brak ostatnich wydatków w tym portfelu';

  @override
  String get shoppingListEmptyItemsTitle => 'Lista jest pusta';

  @override
  String get shoppingListEmptyItemsSubtitle =>
      'Dodaj produkty poniżej — ceny są opcjonalne.';

  @override
  String shoppingListCheckedSection(Object count) {
    return 'Kupione ($count)';
  }

  @override
  String get shoppingItemAddHint => 'Dodaj produkt...';

  @override
  String get shoppingItemPriceHint => 'Cena';

  @override
  String get shoppingItemEditTitle => 'Edytuj produkt';

  @override
  String get shoppingItemNameLabel => 'Nazwa produktu';

  @override
  String get shoppingItemNameRequired => 'Wpisz nazwę produktu';

  @override
  String get shoppingItemPriceLabel => 'Cena za sztukę';

  @override
  String get shoppingListDuplicateAction => 'Duplikuj';

  @override
  String get shoppingListDuplicatedToast => 'Lista zduplikowana';

  @override
  String get shoppingListUncheckAllAction => 'Odznacz wszystko';

  @override
  String get shoppingListClearCheckedAction => 'Usuń kupione';

  @override
  String get shoppingListArchivedBanner =>
      'Lista zarchiwizowana — tylko podgląd';

  @override
  String get shoppingItemDeletedToast => 'Usunięto produkt';

  @override
  String get shoppingItemInvalidNumber => 'Wpisz poprawną liczbę';

  @override
  String get shoppingItemQuantityLabel => 'Ilość';

  @override
  String shoppingItemLineTotal(Object amount) {
    return 'Razem: $amount';
  }

  @override
  String get shoppingListLimitReachedText => 'Osiągnięto limit';

  @override
  String get searchListsHint => 'Szukaj list...';

  @override
  String get searchLoansHint => 'Szukaj kredytów...';

  @override
  String get searchItemsHint => 'Szukaj pozycji...';

  @override
  String get searchNothingFound => 'Nic nie znaleziono';

  @override
  String shoppingListCopyTitle(String title) {
    return '$title (kopia)';
  }

  @override
  String get shoppingListDeletedToast => 'Lista usunięta';

  @override
  String get shoppingListCheckedClearedToast => 'Kupione pozycje usunięte';

  @override
  String get shoppingUnitPcs => 'szt';

  @override
  String get shoppingUnitKg => 'kg';

  @override
  String get shoppingUnitG => 'g';

  @override
  String get shoppingUnitL => 'l';

  @override
  String get shoppingUnitMl => 'ml';

  @override
  String get shoppingUnitPack => 'op';

  @override
  String get shoppingItemEditPriceHint => 'Edytuj cenę';

  @override
  String get shoppingItemUnitLabel => 'Jednostka';

  @override
  String get shoppingListLinkSearchHint => 'Szukaj wydatków...';

  @override
  String get shoppingItemReorderHint => 'Zmień kolejność';

  @override
  String get loansTitle => 'Kredyty';

  @override
  String get loansEmptyTitle => 'Brak kredytów';

  @override
  String get loansEmptySubtitle =>
      'Śledź kredyty hipoteczne, samochodowe, karty kredytowe i długi osobiste z harmonogramem spłat.';

  @override
  String get loansEmptyFiltered => 'Nic w tej kategorii';

  @override
  String get loansTotalDebt => 'Całkowity dług';

  @override
  String loansActiveCount(int count) {
    return '$count aktywnych';
  }

  @override
  String get loanMonthlyPayment => 'Rata miesięczna';

  @override
  String get loanOwedToMe => 'Winni mi';

  @override
  String get loanIOwe => 'Jestem winien';

  @override
  String loanUpcomingPayment(String name) {
    return 'Wkrótce: $name';
  }

  @override
  String get loanDueToday => 'Płatność dzisiaj';

  @override
  String loanDueInDays(int days) {
    return 'Za $days dn.';
  }

  @override
  String get loanFilterAll => 'Wszystkie';

  @override
  String get loanFilterCredits => 'Kredyty';

  @override
  String get loanFilterCreditCards => 'Karty';

  @override
  String get loanFilterDebts => 'Długi';

  @override
  String get loanFilterClosed => 'Zamknięte';

  @override
  String get loanFormNewTitle => 'Nowy kredyt';

  @override
  String get loanFormEditTitle => 'Edytuj kredyt';

  @override
  String get loanTypeAnnuity => 'Równe raty';

  @override
  String get loanTypeDifferentiated => 'Malejące raty';

  @override
  String get loanTypeCreditCard => 'Karta kredytowa';

  @override
  String get loanTypePersonalDebt => 'Dług osobisty';

  @override
  String get loanFieldName => 'Nazwa';

  @override
  String get loanFieldLender => 'Bank / Pożyczkodawca';

  @override
  String get loanFieldPerson => 'Osoba';

  @override
  String get loanFieldPrincipal => 'Kwota kredytu';

  @override
  String get loanFieldCreditLimit => 'Limit kredytowy';

  @override
  String get loanFieldRemaining => 'Pozostały dług';

  @override
  String get loanFieldRate => 'Oprocentowanie roczne';

  @override
  String get loanReviewTerm =>
      'Pierwotny okres jest nieznany. Po usunięciu sprawdź okres w banku.';

  @override
  String get loanFieldTermMonths => 'Okres (mies.)';

  @override
  String get loanFieldPaymentDay => 'Dzień płatności';

  @override
  String get loanFieldGraceEnd => 'Koniec okresu bezodsetkowego';

  @override
  String get loanFieldGraceDays => 'Okres bezodsetkowy (dni)';

  @override
  String get loanFieldNotes => 'Notatki';

  @override
  String get loanValidationName => 'Podaj nazwę';

  @override
  String get loanValidationAmount => 'Podaj prawidłową kwotę';

  @override
  String get loanCreateAction => 'Dodaj kredyt';

  @override
  String get loanPayAction => 'Zapłać';

  @override
  String get loanAvailableCredit => 'Dostępne';

  @override
  String get loanClosedBadge => 'Zamknięty';

  @override
  String get loanArchiveAction => 'Oznacz jako spłacony';

  @override
  String get loanRestoreAction => 'Otwórz ponownie';

  @override
  String get loanPaidLabel => 'Spłacono';

  @override
  String get loanOverpaymentRemaining => 'Pozostałe odsetki';

  @override
  String get loanNextPaymentDate => 'Następna płatność';

  @override
  String get loanPaymentRegular => 'Regularna';

  @override
  String get loanPaymentEarly => 'Wcześniejsza';

  @override
  String get loanPrincipalPart => 'Kapitał';

  @override
  String get loanInterestPart => 'Odsetki';

  @override
  String get loanStrategyReduceTerm => 'Skróć okres';

  @override
  String get loanStrategyReducePayment => 'Zmniejsz ratę';

  @override
  String get loanSavedInterest => 'Zaoszczędzone odsetki';

  @override
  String get loanMonthsSaved => 'Zaoszczędzone miesiące';

  @override
  String get loanNewMonthlyPayment => 'Nowa rata miesięczna';

  @override
  String get loanCreateTransaction => 'Utwórz transakcję w portfelu';

  @override
  String get loanScheduleTab => 'Harmonogram';

  @override
  String get loanHistoryTab => 'Historia';

  @override
  String get loanNoSchedule => 'Brak zaplanowanych płatności';

  @override
  String get loanNoPayments => 'Brak zarejestrowanych płatności';

  @override
  String get loanSaveAction => 'Zapisz';

  @override
  String get loanEditAction => 'Edytuj';

  @override
  String get loanDeleteAction => 'Usuń';

  @override
  String loanOverdueDays(int days) {
    return 'Opóźnienie $days dn.';
  }

  @override
  String get loanNotFound => 'Nie znaleziono kredytu';

  @override
  String get loanFieldStartDate => 'Data rozpoczęcia';

  @override
  String get loanValidationRemainingExceedsPrincipal =>
      'Pozostała kwota nie może przekraczać kapitału';

  @override
  String get loanValidationTerm => 'Podaj okres od 1 do 600 miesięcy';

  @override
  String get loanValidationRate => 'Podaj oprocentowanie od 0 do 999%';

  @override
  String get loanPaymentExceedsBalance =>
      'Spłata kapitału przekracza pozostały dług';

  @override
  String get loanAddCard => 'Dodaj kartę';

  @override
  String get loanAddDebt => 'Dodaj dług';

  @override
  String get loanDebtAmount => 'Kwota długu';

  @override
  String get loanReceiveAction => 'Odbierz';

  @override
  String get transferFullBalance => 'Całe saldo';

  @override
  String get loanPaymentDate => 'Data płatności';

  @override
  String loanWalletAmountHint(String amount) {
    return 'Portfel: $amount';
  }

  @override
  String get loanCategoryCredit => 'Kredyt';

  @override
  String get loanSchemeAnnuityHint => 'Równe raty miesięczne';

  @override
  String get loanSchemeDifferentiatedHint => 'Raty maleją każdego miesiąca';

  @override
  String get loanSectionMain => 'Podstawowe';

  @override
  String get loanSectionTerms => 'Warunki';

  @override
  String get loanSectionSchedule => 'Harmonogram i portfel';

  @override
  String get loanNotSet => 'Nie ustawiono';

  @override
  String loanPaymentDayValue(int day) {
    return '$day. dnia';
  }

  @override
  String get loanTotalInterest => 'Całkowite odsetki';

  @override
  String get shoppingNoWallet => 'Bez portfela';

  @override
  String get loanFullPrincipal => 'Cały kapitał';

  @override
  String get loanBalanceAfterPayment => 'Saldo po spłacie';

  @override
  String get clearAmount => 'Wyczyść kwotę';

  @override
  String get shopProduce => 'Owoce i warzywa';

  @override
  String get shopDairy => 'Nabiał';

  @override
  String get shopMeat => 'Mięso i ryby';

  @override
  String get shopDrinks => 'Napoje';

  @override
  String get shopPantry => 'Spiżarnia';

  @override
  String get shopHousehold => 'Dom';

  @override
  String get shopOther => 'Inne';

  @override
  String get shopAdd => 'Dodaj';

  @override
  String get shopMilk => 'Mleko';

  @override
  String get shopBread => 'Chleb';

  @override
  String get shopEggs => 'Jajka';

  @override
  String get shopRice => 'Ryż';

  @override
  String get shopPasta => 'Makaron';

  @override
  String get shopOil => 'Olej';

  @override
  String get shopSoap => 'Mydło';

  @override
  String get shopDetergent => 'Proszek do prania';

  @override
  String get shopBags => 'Worki na śmieci';

  @override
  String get shopWater => 'Woda';

  @override
  String get shopSnacks => 'Przekąski';

  @override
  String get shopWipes => 'Chusteczki nawilżane';

  @override
  String get undoDeleted => 'Usunięto';

  @override
  String get undoArchived => 'Zarchiwizowano';

  @override
  String get undoRestored => 'Przywrócono';

  @override
  String get shopBulk => 'Dodaj wiele produktów';

  @override
  String get shopLiteral => 'Zachowaj nazwy';

  @override
  String get shopMerge => 'Zwiększ ilość';

  @override
  String get shopMissing => 'Bez ceny';

  @override
  String get shopPlan => 'Plan';

  @override
  String get shopForecast => 'Względem planu';

  @override
  String get shopActual => 'Faktyczna cena jednostkowa';

  @override
  String get shopMode => 'Tryb zakupów';

  @override
  String get shopFinish => 'Zakończ zakupy';

  @override
  String get shopMove => 'Przenieś pozostałe produkty na nową listę';

  @override
  String get shopTemplate => 'Szablon';

  @override
  String get shopRefresh => 'Odśwież ceny';

  @override
  String get shopHistory => 'Historia cen';

  @override
  String get shopPin => 'Ulubione';

  @override
  String get shopClear => 'Wyczyść sugestie i ulubione';

  @override
  String get shopBarcode => 'Kod kreskowy';

  @override
  String get shopReceipt => 'Paragon';

  @override
  String get shopScanError => 'Nie można odczytać zdjęcia';

  @override
  String get shopManual => 'Ręcznie';

  @override
  String get shopRecent => 'Ostatnie';

  @override
  String get shopFrequent => 'Częste';

  @override
  String get periodLastYear => 'Zeszły rok';

  @override
  String get profileCurrencyAndRates => 'Waluta i kursy';

  @override
  String get profileSecurity => 'Bezpieczeństwo';

  @override
  String get shopCamera => 'Aparat';

  @override
  String get shopGallery => 'Plik';

  @override
  String get planFree => 'Dostępne w tym miesiącu';

  @override
  String get planDaily => 'Dziennie';

  @override
  String get planGoals => 'Cele oszczędnościowe';

  @override
  String get planTarget => 'Kwota docelowa';

  @override
  String get planDeposit => 'Odłóż';

  @override
  String get planRelease => 'Uwolnij';

  @override
  String get planDue => 'Termin';

  @override
  String get planNote =>
      'Szacunek dla tego portfela bez przyszłych wpływów. Sprawdź duplikaty wydatków cyklicznych i kredytów w walucie portfela.';

  @override
  String get planRemove => 'Usunąć cel i uwolnić środki?';

  @override
  String get planPin => 'Przypnij szablon';

  @override
  String get planUnpin => 'Odepnij szablon';

  @override
  String get planChange => 'Zmiana względem poprzedniego okresu';

  @override
  String get planLargest => 'Największa zmiana';

  @override
  String get planLeft => 'Pozostało';

  @override
  String get uxMore => 'Więcej';

  @override
  String get uxNav => 'Dolny pasek';

  @override
  String get uxHow => 'Jak to obliczono?';

  @override
  String get uxShort => 'Brakuje';

  @override
  String get uxOver => 'Przekroczenie';

  @override
  String get uxCreate => 'Utwórz cel';

  @override
  String get uxLimit => 'Dostępna kwota';

  @override
  String get uxExtra => 'Kwota przekracza dostępne środki. Kontynuować?';

  @override
  String get uxAgain => 'Zapisz i dodaj kolejną';

  @override
  String get uxDraft => 'Przywrócić szkic?';

  @override
  String get uxOpening => 'Saldo początkowe';

  @override
  String get uxSkip => 'Pomiń';

  @override
  String get uxBackup => 'Ostatnia kopia';

  @override
  String get uxLargest => 'Największy wydatek';

  @override
  String get uxHint =>
      'Przytrzymaj + dla skrótów. Przesuń w prawo, aby powtórzyć.';

  @override
  String get uxAfter => 'Po zakupie';

  @override
  String get uxTrack => 'Co chcesz śledzić?';

  @override
  String get uxFail => 'Nie udało się zapisać. Spróbuj ponownie.';

  @override
  String get uxFinish => 'Cel osiągnięty!';

  @override
  String get uxNew => 'Nowe w tym okresie';

  @override
  String get uxGoalsEmpty =>
      'Utwórz cel i odkładaj pieniądze bez zmiany salda portfela.';

  @override
  String get uxChart => 'Zmień wykres';

  @override
  String get uxSaved => 'Zapisano transakcję';

  @override
  String get uxRise => 'Wydatki wzrosły o';

  @override
  String get uxFall => 'Wydatki spadły o';

  @override
  String get uxNoBackup => 'Brak kopii';

  @override
  String get walletCurrencyLocked =>
      'Ten portfel zawiera dane. Aby użyć innej waluty, utwórz portfel i przelej środki.';

  @override
  String get monthPlanTitle => 'Plan miesięczny';

  @override
  String get missedTransactions => 'Pominięte transakcje';

  @override
  String get hideKeypad => 'Ukryj klawiaturę';
}
