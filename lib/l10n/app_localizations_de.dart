// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get betweenWallets => 'Umbuchung';

  @override
  String get shoppingAfterAll => 'Nach allen Einkäufen';

  @override
  String get loanUsed => 'Genutzt';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nein';

  @override
  String get bottomSheetClose => 'Schließen';

  @override
  String get light => 'Hell';

  @override
  String get dark => 'Dunkel';

  @override
  String get homeButtonIncome => 'Einnahme';

  @override
  String get homeButtonExpense => 'Ausgabe';

  @override
  String get profileTitle => 'Einstellungen';

  @override
  String get profileTheme => 'Design';

  @override
  String get profileMainCurrency => 'Hauptwährung';

  @override
  String get profileSupport => 'Support';

  @override
  String get profileEdit => 'Bearbeiten';

  @override
  String get settingWalletTitleAdd => 'Wallet erstellen';

  @override
  String get settingWalletTitleUpdate => 'Einstellungen des aktuellen Wallets';

  @override
  String get settingWalletName => 'Name*';

  @override
  String get settingWalletDescription => 'Beschreibung';

  @override
  String get settingWalletCurrency => 'Währung*';

  @override
  String get settingWalletShowBalance => 'Kontostand auf Startseite anzeigen';

  @override
  String get settingWalletIsRoundUp => 'Beträge auf ganze Zahlen runden';

  @override
  String get settingWalletButtonAdd => 'Wallet hinzufügen';

  @override
  String get settingWalletButtonSave => 'Speichern';

  @override
  String get settingWalletErrorName => 'Namen eingeben';

  @override
  String get settingWalletErrorCurrency => 'Währung auswählen';

  @override
  String get walletItemName => 'Name';

  @override
  String get walletItemDescription => 'Beschreibung';

  @override
  String get currentWalletBottomTitle => 'Deine Wallets';

  @override
  String get tranItemToday => 'heute';

  @override
  String get tranItemYesterday => 'gestern';

  @override
  String get tranItemIncome => 'Einnahmen aus';

  @override
  String get tranItemExpense => 'Ausgaben für';

  @override
  String get tranItemErrorAmount => 'Betrag eingeben';

  @override
  String get tranItemErrorCategory => 'Kategorie eingeben';

  @override
  String get dialogDeleteTitle => 'Bestätigen';

  @override
  String get dialogDeleteContent =>
      'Möchtest du dieses Element wirklich löschen?';

  @override
  String get dialogDeleteDelete => 'Löschen';

  @override
  String get dialogDeleteCancel => 'Abbrechen';

  @override
  String get analyticsTitle => 'Analyse';

  @override
  String get analyticsCategoryItemCount => 'Transaktionen';

  @override
  String analyticsCategoryPeriod(String period) {
    return '$period';
  }

  @override
  String analyticsCategoryEmpty(String period) {
    return 'Keine Analysen für den Zeitraum $period';
  }

  @override
  String get analyticsCategoryEmptyDesc =>
      'Füge Transaktionen hinzu oder wähle einen anderen Zeitraum, um detaillierte Analysen zu sehen.';

  @override
  String get analyticsIncome => 'Einnahmen';

  @override
  String get analyticsExpenses => 'Ausgaben';

  @override
  String get analyticsTotal => 'Gesamt';

  @override
  String get analyticsTurnover => 'Geldumsatz';

  @override
  String get analyticsTotalPeriod => 'Gesamt';

  @override
  String get walletFieldEmpty => 'Wallet auswählen';

  @override
  String get transferTitle => 'Überweisung zwischen Wallets';

  @override
  String get transferAmount => 'Betrag';

  @override
  String get transferExchangeRate => 'Wechselkurs';

  @override
  String get transferTotal => 'Gesamt';

  @override
  String get transferDone => 'Fertig';

  @override
  String get transferErrorWallet => 'Unterschiedliche Wallets auswählen';

  @override
  String transferDescription(String from, String to, String rate) {
    return 'Überweisung von $from nach $to, Wechselkurs $rate';
  }

  @override
  String get from => 'Von';

  @override
  String get to => 'An';

  @override
  String get rfcSalary => 'Gehalt';

  @override
  String get rfcBonuses => 'Boni';

  @override
  String get rfcGifts => 'Geschenke';

  @override
  String get rfcSales => 'Verkäufe';

  @override
  String get rfcInvestments => 'Investitionen';

  @override
  String get rfcRent => 'Miete';

  @override
  String get rfcFreelance => 'Freelance';

  @override
  String get rfcDividends => 'Dividenden';

  @override
  String get rfcTaxRefunds => 'Steuerrückerstattungen';

  @override
  String get rfcCashback => 'Cashback';

  @override
  String get rfcOtherIncome => 'Sonstige Einnahmen';

  @override
  String get rfcFoodAndDrinks => 'Essen & Trinken';

  @override
  String get rfcGroceries => 'Lebensmittel';

  @override
  String get rfcRestaurantsAndCafes => 'Restaurants & Cafés';

  @override
  String get rfcTransport => 'Transport';

  @override
  String get rfcPublicTransport => 'Öffentlicher Nahverkehr';

  @override
  String get rfcPrivateTransport => 'Privater Transport';

  @override
  String get rfcFuel => 'Kraftstoff';

  @override
  String get rfcParking => 'Parken';

  @override
  String get rfcHousing => 'Wohnen';

  @override
  String get rfcRentExpenses => 'Miete';

  @override
  String get rfcMortgage => 'Hypothek';

  @override
  String get rfcUtilities => 'Nebenkosten';

  @override
  String get rfcRepairsAndMaintenance => 'Reparatur & Wartung';

  @override
  String get rfcClothingAndFootwear => 'Kleidung & Schuhe';

  @override
  String get rfcHealth => 'Gesundheit';

  @override
  String get rfcMedicine => 'Medikamente';

  @override
  String get rfcInsurance => 'Versicherung';

  @override
  String get rfcDoctorVisits => 'Arztbesuche';

  @override
  String get rfcEntertainment => 'Unterhaltung';

  @override
  String get rfcMoviesAndTheater => 'Kino & Theater';

  @override
  String get rfcTravelAndVacations => 'Reisen & Urlaub';

  @override
  String get rfcHobbies => 'Hobbys';

  @override
  String get rfcSportsAndFitness => 'Sport & Fitness';

  @override
  String get rfcGymMemberships => 'Fitnessstudio';

  @override
  String get rfcSportsEvents => 'Sportveranstaltungen';

  @override
  String get rfcEducation => 'Bildung';

  @override
  String get rfcCoursesAndTraining => 'Kurse & Weiterbildung';

  @override
  String get rfcLearningMaterials => 'Lernmaterialien';

  @override
  String get rfcLoansAndDebts => 'Kredite & Schulden';

  @override
  String get rfcLoanPayments => 'Kreditzahlungen';

  @override
  String get rfcLoanInterest => 'Kreditzinsen';

  @override
  String get rfcPets => 'Haustiere';

  @override
  String get rfcFoodAndCare => 'Futter & Pflege';

  @override
  String get rfcVeterinary => 'Tierarzt';

  @override
  String get rfcGiftsAndCharity => 'Geschenke & Spenden';

  @override
  String get rfcInternetAndCommunication => 'Internet & Kommunikation';

  @override
  String get rfcPersonalExpenses => 'Persönliche Ausgaben';

  @override
  String get rfcInvestmentsExpenses => 'Investitionen';

  @override
  String get rfcOtherExpenses => 'Sonstige Ausgaben';

  @override
  String get rfcTransfer => 'Überweisung';

  @override
  String get rfcAuto => 'Auto';

  @override
  String get rfcAutoFuel => 'Kraftstoff';

  @override
  String get rfcAutoMaintenance => 'Wartung';

  @override
  String get rfcAutoInsurance => 'Versicherung';

  @override
  String get rfcAutoRepairs => 'Reparaturen';

  @override
  String get rfcAutoParking => 'Parken';

  @override
  String get rfcAutoCarTolls => 'Maut';

  @override
  String get rfcAutoCarWash => 'Autowäsche';

  @override
  String get rfcAutoTires => 'Reifen';

  @override
  String get rfcAutoRegistration => 'Zulassung';

  @override
  String get settingTranTitle => 'Bearbeiten';

  @override
  String get settingTranTitleNew => 'Neue Transaktion';

  @override
  String get settingTranSave => 'Speichern';

  @override
  String get settingTranIncome => 'Einnahme';

  @override
  String get settingTranExpenses => 'Ausgabe';

  @override
  String get settingTranDescription => 'Beschreibung';

  @override
  String get totalSum => 'Aktueller Saldo';

  @override
  String get incomesSum => 'Einnahmen';

  @override
  String get expensesSum => 'Ausgaben';

  @override
  String get backupTitle => 'Sicherung & Wiederherstellung';

  @override
  String get backupButton => 'Sicherung & Wiederherstellung';

  @override
  String get backupFilename => 'Dateiname';

  @override
  String get backupSize => 'Größe';

  @override
  String get backupArchiving => 'Sicherung erstellen';

  @override
  String get backupRecovery => 'Aus Sicherung wiederherstellen';

  @override
  String get walletsTitle => 'Meine Wallets';

  @override
  String get walletsButton => 'Meine Wallets';

  @override
  String get transactionsTitle => 'Transaktionen';

  @override
  String get error => 'Fehler';

  @override
  String get success => 'Erfolg';

  @override
  String get backupSavedSuccess => 'Sicherung erfolgreich gespeichert';

  @override
  String get backupRestoredSuccess => 'Daten erfolgreich wiederhergestellt';

  @override
  String get backupCancelled => 'Speichern der Sicherung abgebrochen';

  @override
  String get backupErrorMsg =>
      'Die ausgewählte Datei ist keine gültige Pecunia-Sicherung';

  @override
  String get backupRestoreConfirmTitle => 'Daten wiederherstellen?';

  @override
  String get backupRestoreConfirmContent =>
      'Aktuelle Daten werden vollständig durch die ausgewählte Sicherung ersetzt. Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get appLockTitle => 'App gesperrt';

  @override
  String get appLockSubtitle => 'Entsperren, um deine Finanzen zu öffnen';

  @override
  String get appLockPinLabel => 'PIN';

  @override
  String get appLockPinError => 'Falscher PIN';

  @override
  String get appLockUnlock => 'Entsperren';

  @override
  String get appLockUseBiometric => 'Biometrie verwenden';

  @override
  String get appLockBiometricReason => 'Pecunia entsperren';

  @override
  String get appLockEnable => 'App-Sperre';

  @override
  String get appLockSetPinTitle => 'App-PIN festlegen';

  @override
  String get appLockSetPinContent => 'Wähle eine PIN mit mindestens 4 Ziffern';

  @override
  String get appLockSavePin => 'PIN speichern';

  @override
  String get appLockBiometricEnable => 'Mit Biometrie entsperren';

  @override
  String get appLockChangePin => 'PIN ändern';

  @override
  String get appLockChangePinTitle => 'App-PIN ändern';

  @override
  String get appLockBiometricError =>
      'Biometrische Authentifizierung fehlgeschlagen';

  @override
  String get labelSubcategory => 'Unterkategorie';

  @override
  String get startupErrorTitle => 'App konnte nicht gestartet werden';

  @override
  String get startupErrorRetry => 'Erneut versuchen';

  @override
  String get dataLoadError => 'Daten konnten nicht geladen werden';

  @override
  String get routeErrorTitle => 'Seite nicht gefunden';

  @override
  String get routeErrorHome => 'Zur Startseite';

  @override
  String get walletDeleteLastError =>
      'Das letzte Wallet kann nicht gelöscht werden';

  @override
  String get monthlySummary => 'Monatsübersicht';

  @override
  String get searchPlaceholder =>
      'Nach Beschreibung, Kategorie oder Betrag suchen...';

  @override
  String get emptySearchTitle => 'Keine Ergebnisse';

  @override
  String get emptySearchDesc =>
      'Versuche, deine Suchanfrage zu ändern oder den Filter zurückzusetzen.';

  @override
  String get emptyTransactionsTitle => 'Keine Transaktionen';

  @override
  String get emptyTransactionsDesc =>
      'Für den ausgewählten Zeitraum wurden in dieser Kategorie keine Vorgänge gefunden.';

  @override
  String get totalForPeriod => 'Gesamt für Zeitraum';

  @override
  String get dateToday => 'Heute';

  @override
  String get dateTomorrow => 'Morgen';

  @override
  String get timeLabel => 'Uhrzeit';

  @override
  String get dateYesterday => 'Gestern';

  @override
  String get emptyHistoryTitle => 'Verlauf ist leer';

  @override
  String get emptyHistoryDesc =>
      'Deine letzten Transaktionen für dieses Wallet werden hier angezeigt.';

  @override
  String get profileDonate => 'Projekt unterstützen';

  @override
  String get donateTitle => 'Projekt unterstützen';

  @override
  String get donateThanks => 'Danke, dass du Pecunia nutzt!';

  @override
  String get donateDescription =>
      'Wenn dir die App gefällt, kannst du den Autor mit einer Spende unterstützen oder Feedback und Vorschläge per E-Mail senden.';

  @override
  String get donateContactAuthor => 'Autor kontaktieren';

  @override
  String get donateCrypto => 'Krypto spenden';

  @override
  String get donateCopied => 'Adresse in die Zwischenablage kopiert';

  @override
  String get categoriesTitle => 'Kategorien';

  @override
  String get categoriesButton => 'Kategorien';

  @override
  String get categoriesCustomSection => 'Eigene Kategorien';

  @override
  String get categoriesBuiltInSection => 'Integrierte Kategorien';

  @override
  String get categoriesAdd => 'Neue Kategorie';

  @override
  String get categoriesAddSubcategory => 'Neue Unterkategorie';

  @override
  String get categoriesEdit => 'Kategorie bearbeiten';

  @override
  String get categoriesEditSubcategory => 'Unterkategorie bearbeiten';

  @override
  String get categoriesNameHint => 'Kategoriename';

  @override
  String get categoriesNameEmptyError => 'Kategorienamen eingeben';

  @override
  String get categoriesIconLabel => 'Symbol';

  @override
  String get categoriesArchive => 'Archivieren';

  @override
  String get categoriesRestore => 'Wiederherstellen';

  @override
  String get categoriesArchivedBadge => 'Archiviert';

  @override
  String get categoriesShowArchived => 'Archivierte anzeigen';

  @override
  String get categoriesEmptyCustom => 'Noch keine eigenen Kategorien';

  @override
  String get homeButtonTransfer => 'Überweisen';

  @override
  String get profileLanguage => 'Sprache';

  @override
  String get profileAppearance => 'Erscheinungsbild';

  @override
  String get profileManagement => 'Verwaltung';

  @override
  String get profileAbout => 'Über die App';

  @override
  String get themeSystem => 'System';

  @override
  String get analyticsPeriodYear => 'Jahr';

  @override
  String get analyticsPeriodMonth => 'Monat';

  @override
  String get analyticsPeriodDay => 'Tag';

  @override
  String get analyticsPrevPeriod => 'Vorheriger Zeitraum';

  @override
  String get analyticsNextPeriod => 'Nächster Zeitraum';

  @override
  String transactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Transaktionen',
      one: '$count Transaktion',
    );
    return '$_temp0';
  }

  @override
  String get transferNeedTwoWallets =>
      'Für eine Überweisung sind mindestens zwei Wallets erforderlich';

  @override
  String get swapWallets => 'Wallets tauschen';

  @override
  String get transferRateDirection => 'Wechselkursrichtung umkehren';

  @override
  String get backupDescription =>
      'Speichere eine Kopie deiner Datenbank auf dem Gerät oder stelle Daten aus einer .db-Datei wieder her.';

  @override
  String get backupRestoreConfirmAction => 'Wiederherstellen';

  @override
  String get balanceHidden => 'Ausgeblendet';

  @override
  String get categoryHide => 'Kategorie ausblenden';

  @override
  String get categoryShow => 'Kategorie anzeigen';

  @override
  String get walletEdit => 'Wallet bearbeiten';

  @override
  String get searchClear => 'Suche löschen';

  @override
  String get navHome => 'Start';

  @override
  String get periodThisMonth => 'Dieser Monat';

  @override
  String get periodLastMonth => 'Letzter Monat';

  @override
  String get periodCustom => 'Zeitraum';

  @override
  String get categoryAddShort => 'Hinzufügen';

  @override
  String get transactionDeleted => 'Transaktion gelöscht';

  @override
  String get undoAction => 'Rückgängig';

  @override
  String analyticsVsPrevious(String delta) {
    return '$delta vs. Vorp.';
  }

  @override
  String get analyticsAllWallets => 'Alle Wallets';

  @override
  String budgetDialogTitle(String category) {
    return 'Monatslimit: $category';
  }

  @override
  String get budgetMonthlyLimit => 'Monatslimit';

  @override
  String get budgetClear => 'Entfernen';

  @override
  String get backupWrongPassword => 'Falsches Sicherungspasswort';

  @override
  String get backupPasswordCreateTitle => 'Sicherung schützen';

  @override
  String get backupPasswordCreateHint =>
      'Gib ein Passwort ein. Du benötigst es, um diese Sicherung auf einem anderen Gerät oder nach einer Neuinstallation wiederherzustellen.';

  @override
  String get backupPasswordRestoreTitle => 'Sicherungspasswort eingeben';

  @override
  String get backupPasswordRestoreHint =>
      'Gib das Passwort ein, das beim Erstellen dieser Sicherung verwendet wurde.';

  @override
  String get backupPasswordLabel => 'Passwort';

  @override
  String get backupPasswordConfirmLabel => 'Passwort bestätigen';

  @override
  String get backupPasswordEmptyError => 'Passwort eingeben';

  @override
  String get backupPasswordMismatchError => 'Passwörter stimmen nicht überein';

  @override
  String get backupPasswordSubmit => 'Weiter';

  @override
  String get tranRepeatLabel => 'Wiederholen';

  @override
  String get tranRepeatNone => 'Nicht wiederholen';

  @override
  String get tranRepeatWeekly => 'Wöchentlich';

  @override
  String get tranRepeatMonthly => 'Monatlich';

  @override
  String budgetWarningAlert(String category, int percent) {
    return 'Budget für $category bei $percent%';
  }

  @override
  String budgetExceededAlert(String category, int percent) {
    return 'Budget für $category überschritten ($percent%)';
  }

  @override
  String get backupExportCsv => 'CSV exportieren';

  @override
  String get recurringTitle => 'Wiederkehrende Buchungen';

  @override
  String get recurringEmptyTitle => 'Keine wiederkehrenden Buchungen';

  @override
  String get recurringEmptySubtitle =>
      'Plane Abos, Miete oder Gehalt automatisch';

  @override
  String get recurringAdd => 'Neue Regel';

  @override
  String get recurringEdit => 'Regel bearbeiten';

  @override
  String get recurringPause => 'Pausieren';

  @override
  String get recurringResume => 'Fortsetzen';

  @override
  String get recurringPaused => 'Pausiert';

  @override
  String recurringNextRun(String date) {
    return 'Nächste: $date';
  }

  @override
  String get currencyRatesTitle => 'Wechselkurse';

  @override
  String get currencyRatesSubtitle =>
      'Zur Umrechnung von Salden in deine Hauptwährung';

  @override
  String currencyRatesBaseInfo(String currency) {
    return 'Basiswährung: $currency';
  }

  @override
  String get currencyRatesActiveSection => 'Wallets & eigene Kurse';

  @override
  String get currencyRatesOtherSection => 'Weitere Währungen';

  @override
  String get currencyRatesCustomBadge => 'Eigen';

  @override
  String currencyRatesEditTitle(String from, String to) {
    return 'Kurs $from zu $to';
  }

  @override
  String get currencyRatesUseDefault => 'Standard';

  @override
  String get currencyRatesResetAll => 'Alle zurücksetzen';

  @override
  String get currencyRatesResetConfirm =>
      'Alle eigenen Wechselkurse zurücksetzen?';

  @override
  String get currencyRatesAdd => 'Währung hinzufügen';

  @override
  String get backupImportCsv => 'CSV importieren';

  @override
  String get backupImportCsvAction => 'Importieren';

  @override
  String get backupCsvEmpty => 'Keine gültigen Buchungen in der CSV gefunden';

  @override
  String backupCsvPreviewCount(int count) {
    return 'Zu importierende Buchungen: $count';
  }

  @override
  String backupCsvPreviewNewWallets(String wallets) {
    return 'Neue Wallets: $wallets';
  }

  @override
  String backupCsvPreviewSkipped(int count) {
    return 'Übersprungene Zeilen: $count';
  }

  @override
  String backupCsvImported(int count) {
    return '$count Buchungen importiert';
  }

  @override
  String get walletLabel => 'Wallet';

  @override
  String get currencyRatesSourceSection => 'Kursquelle';

  @override
  String get currencyRatesSourceFawaz => 'Fawaz Ahmed API';

  @override
  String get currencyRatesSourceFawazDesc =>
      'jsDelivr CDN · 150+ Währungen, täglich';

  @override
  String get currencyRatesSourceExchangeRate => 'ExchangeRate-API';

  @override
  String get currencyRatesSourceExchangeRateDesc =>
      'Open Access · 150+ Währungen, täglich';

  @override
  String get currencyRatesSourceManual => 'Manuell (offline)';

  @override
  String get currencyRatesSourceManualDesc =>
      'Keine Netzwerkanfragen, integrierte & eigene Kurse';

  @override
  String get currencyRatesUpdating => 'Kurse werden aktualisiert...';

  @override
  String currencyRatesUpdatedAt(String date) {
    return 'Aktualisiert: $date';
  }

  @override
  String get currencyRatesNeverUpdated => 'Noch nicht aktualisiert';

  @override
  String get currencyRatesOfflineHint =>
      'Automatische Aktualisierung deaktiviert';

  @override
  String get currencyRatesUpdateNow => 'Jetzt aktualisieren';

  @override
  String get currencyRatesRetry => 'Erneut versuchen';

  @override
  String get currencyRatesUpdateError =>
      'Kurse konnten nicht aktualisiert werden. Cache wird verwendet.';

  @override
  String currencyRatesFallbackNotice(String source) {
    return 'Über Ersatzquelle aktualisiert ($source)';
  }

  @override
  String get currencyRatesApiBadge => 'API';

  @override
  String get currencyRatesAttribution => 'Kurse von ExchangeRate-API';

  @override
  String currencyRatesMarketHint(String from, String rate, String to) {
    return 'Marktkurs: 1 $from = $rate $to';
  }

  @override
  String transferDescriptionSameCurrency(String from, String to) {
    return 'Überweisung von $from nach $to';
  }

  @override
  String get currencyRatesUpdateErrorNoCache =>
      'Kurse konnten nicht aktualisiert werden. Integrierte Kurse werden verwendet.';

  @override
  String get currencyRatesInvalidError => 'Gültigen positiven Kurs eingeben';

  @override
  String get currencyRatesNoRateBadge => 'Kein Kurs';

  @override
  String currencyRatesDefaultHint(String from, String rate, String to) {
    return 'Integrierter Kurs: 1 $from = $rate $to';
  }

  @override
  String get resetFilters => 'Filter zurücksetzen';

  @override
  String get appLockDelay => 'Automatische Sperre';

  @override
  String get appLockDelayImmediate => 'Sofort';

  @override
  String appLockDelaySeconds(int seconds) {
    return '$seconds Sek.';
  }

  @override
  String appLockDelayMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get walletEditTooltip => 'Geldbörse bearbeiten';

  @override
  String get dateRangeLast7Days => 'Letzte 7 Tage';

  @override
  String get dateRangeLast30Days => 'Letzte 30 Tage';

  @override
  String get dateRangeThisYear => 'Dieses Jahr';

  @override
  String get datePickerSelectRange => 'Zeitraum wählen';

  @override
  String get datePickerSelectDate => 'Datum wählen';

  @override
  String get datePickerApply => 'Anwenden';

  @override
  String get listsTitle => 'Listen';

  @override
  String get shoppingListsTitle => 'Einkaufslisten';

  @override
  String get listsPlaceholderSubtitle => 'Einkaufslisten erscheinen hier bald.';

  @override
  String get shoppingListsActiveTab => 'Aktiv';

  @override
  String get shoppingListsArchiveTab => 'Archiv';

  @override
  String get shoppingListsEmptyTitle => 'Noch keine Einkaufslisten';

  @override
  String get shoppingListsEmptySubtitle =>
      'Erstelle eine Liste, um Artikel abzuhaken, ein Budget zu verfolgen und eine Ausgabe zu erstellen.';

  @override
  String get shoppingListsArchiveEmptyTitle => 'Archiv ist leer';

  @override
  String get shoppingListsArchiveEmptySubtitle =>
      'Archivierte Einkaufslisten erscheinen hier.';

  @override
  String get shoppingListCreateTitle => 'Neue Liste';

  @override
  String get shoppingListEditTitle => 'Liste bearbeiten';

  @override
  String get shoppingListNameLabel => 'Listenname';

  @override
  String get shoppingListNameHint => 'z. B. Lebensmittel';

  @override
  String get shoppingListTitleRequired => 'Listennamen eingeben';

  @override
  String get shoppingListLimitLabel => 'Budgetlimit';

  @override
  String get shoppingListLimitHint => 'Optional';

  @override
  String get shoppingListWalletLabel => 'Wallet';

  @override
  String shoppingListBoughtProgress(Object checked, Object total) {
    return '$checked von $total gekauft';
  }

  @override
  String get shoppingListEditAction => 'Bearbeiten';

  @override
  String get shoppingListArchiveAction => 'Archivieren';

  @override
  String get shoppingListRestoreAction => 'Wiederherstellen';

  @override
  String get shoppingListLinkedBadge => 'In Ausgaben';

  @override
  String shoppingProjectedOverage(Object amount) {
    return 'Voraussichtlich $amount über Budget';
  }

  @override
  String shoppingListLimitExceededShort(Object amount) {
    return 'Über $amount';
  }

  @override
  String shoppingListLimitWarningShort(Object percent) {
    return '$percent% vom Limit';
  }

  @override
  String get shoppingListArchivedToast => 'Liste archiviert';

  @override
  String get shoppingListRestoredToast => 'Liste wiederhergestellt';

  @override
  String get shoppingListUndoAction => 'Rückgängig';

  @override
  String get shoppingListNotFound => 'Einkaufsliste nicht gefunden';

  @override
  String get shoppingListCheckedTotalLabel => 'Gekauft';

  @override
  String get shoppingListPlannedTotalLabel => 'Gesamt';

  @override
  String get shoppingListAddLimitButton => 'Limit festlegen';

  @override
  String shoppingListTotalPlannedValue(Object amount) {
    return 'Gesamt in Liste: $amount';
  }

  @override
  String shoppingListLimitExceededBanner(Object amount) {
    return 'Limit überschritten um $amount';
  }

  @override
  String shoppingListLimitWarningBanner(Object percent, Object remaining) {
    return '$percent% des Limits genutzt · $remaining übrig';
  }

  @override
  String shoppingListLimitRemainingText(Object amount) {
    return 'Verbleibend: $amount';
  }

  @override
  String get shoppingListTransferToExpense => 'Als Ausgabe erfassen';

  @override
  String shoppingListTransferWithAmount(Object amount) {
    return 'Als Ausgabe · $amount';
  }

  @override
  String get shoppingListTransferredPrompt =>
      'Ausgabe gespeichert und verknüpft';

  @override
  String get shoppingListLinkedExpenseTitle => 'Mit Ausgabe verknüpft';

  @override
  String get shoppingListSyncAmountAction => 'Ausgabenbetrag aktualisieren';

  @override
  String get shoppingListLinkedAmountUpdated => 'Ausgabenbetrag aktualisiert';

  @override
  String get shoppingListUnlinkAction => 'Verknüpfung lösen';

  @override
  String get shoppingListLinkExistingAction => 'Vorhandene Ausgabe verknüpfen';

  @override
  String get shoppingListNoExpensesToLink =>
      'Keine aktuellen Ausgaben in diesem Wallet';

  @override
  String get shoppingListEmptyItemsTitle => 'Liste ist leer';

  @override
  String get shoppingListEmptyItemsSubtitle =>
      'Artikel unten hinzufügen — Preise sind optional.';

  @override
  String shoppingListCheckedSection(Object count) {
    return 'Gekauft ($count)';
  }

  @override
  String get shoppingItemAddHint => 'Artikel hinzufügen...';

  @override
  String get shoppingItemPriceHint => 'Preis';

  @override
  String get shoppingItemEditTitle => 'Artikel bearbeiten';

  @override
  String get shoppingItemNameLabel => 'Artikelname';

  @override
  String get shoppingItemNameRequired => 'Artikelnamen eingeben';

  @override
  String get shoppingItemPriceLabel => 'Stückpreis';

  @override
  String get shoppingListDuplicateAction => 'Duplizieren';

  @override
  String get shoppingListDuplicatedToast => 'Liste dupliziert';

  @override
  String get shoppingListUncheckAllAction => 'Alle abwählen';

  @override
  String get shoppingListClearCheckedAction => 'Gekaufte löschen';

  @override
  String get shoppingListArchivedBanner =>
      'Archivierte Liste — schreibgeschützt';

  @override
  String get shoppingItemDeletedToast => 'Artikel entfernt';

  @override
  String get shoppingItemInvalidNumber => 'Gültige Zahl eingeben';

  @override
  String get shoppingItemQuantityLabel => 'Menge';

  @override
  String shoppingItemLineTotal(Object amount) {
    return 'Gesamt: $amount';
  }

  @override
  String get shoppingListLimitReachedText => 'Limit erreicht';

  @override
  String get searchListsHint => 'Listen durchsuchen...';

  @override
  String get searchLoansHint => 'Kredite durchsuchen...';

  @override
  String get searchItemsHint => 'Einträge durchsuchen...';

  @override
  String get searchNothingFound => 'Nichts gefunden';

  @override
  String shoppingListCopyTitle(String title) {
    return '$title (Kopie)';
  }

  @override
  String get shoppingListDeletedToast => 'Liste gelöscht';

  @override
  String get shoppingListCheckedClearedToast => 'Abgehakte Einträge gelöscht';

  @override
  String get shoppingUnitPcs => 'Stk';

  @override
  String get shoppingUnitKg => 'kg';

  @override
  String get shoppingUnitG => 'g';

  @override
  String get shoppingUnitL => 'l';

  @override
  String get shoppingUnitMl => 'ml';

  @override
  String get shoppingUnitPack => 'Pck';

  @override
  String get shoppingItemEditPriceHint => 'Preis bearbeiten';

  @override
  String get shoppingItemUnitLabel => 'Einheit';

  @override
  String get shoppingListLinkSearchHint => 'Ausgaben durchsuchen...';

  @override
  String get shoppingItemReorderHint => 'Eintrag verschieben';

  @override
  String get loansTitle => 'Kredite';

  @override
  String get loansEmptyTitle => 'Noch keine Kredite';

  @override
  String get loansEmptySubtitle =>
      'Verwalten Sie Hypotheken, Autokredite, Kreditkarten und private Schulden mit Zahlungsplänen.';

  @override
  String get loansEmptyFiltered => 'Nichts in dieser Kategorie';

  @override
  String get loansTotalDebt => 'Gesamtschuld';

  @override
  String loansActiveCount(int count) {
    return '$count aktiv';
  }

  @override
  String get loanMonthlyPayment => 'Monatsrate';

  @override
  String get loanOwedToMe => 'Mir geschuldet';

  @override
  String get loanIOwe => 'Ich schulde';

  @override
  String loanUpcomingPayment(String name) {
    return 'Anstehend: $name';
  }

  @override
  String get loanDueToday => 'Zahlung heute fällig';

  @override
  String loanDueInDays(int days) {
    return 'Fällig in $days T.';
  }

  @override
  String get loanFilterAll => 'Alle';

  @override
  String get loanFilterCredits => 'Kredite';

  @override
  String get loanFilterCreditCards => 'Karten';

  @override
  String get loanFilterDebts => 'Schulden';

  @override
  String get loanFilterClosed => 'Geschlossen';

  @override
  String get loanFormNewTitle => 'Neuer Kredit';

  @override
  String get loanFormEditTitle => 'Kredit bearbeiten';

  @override
  String get loanTypeAnnuity => 'Annuität';

  @override
  String get loanTypeDifferentiated => 'Degressiv';

  @override
  String get loanTypeCreditCard => 'Kreditkarte';

  @override
  String get loanTypePersonalDebt => 'Privatschuld';

  @override
  String get loanFieldName => 'Titel';

  @override
  String get loanFieldLender => 'Bank / Kreditgeber';

  @override
  String get loanFieldPerson => 'Person';

  @override
  String get loanFieldPrincipal => 'Kreditbetrag';

  @override
  String get loanFieldCreditLimit => 'Kreditlimit';

  @override
  String get loanFieldRemaining => 'Restschuld';

  @override
  String get loanFieldRate => 'Jahreszins';

  @override
  String get loanReviewTerm =>
      'Die ursprüngliche Laufzeit ist unbekannt. Prüfe sie nach dem Löschen bei deiner Bank.';

  @override
  String get loanFieldTermMonths => 'Laufzeit (Monate)';

  @override
  String get loanFieldPaymentDay => 'Zahlungstag';

  @override
  String get loanFieldGraceEnd => 'Ende der Karenzzeit';

  @override
  String get loanFieldGraceDays => 'Karenzzeit (Tage)';

  @override
  String get loanFieldNotes => 'Notizen';

  @override
  String get loanValidationName => 'Titel eingeben';

  @override
  String get loanValidationAmount => 'Gültigen Betrag eingeben';

  @override
  String get loanCreateAction => 'Kredit hinzufügen';

  @override
  String get loanPayAction => 'Zahlen';

  @override
  String get loanAvailableCredit => 'Verfügbar';

  @override
  String get loanClosedBadge => 'Geschlossen';

  @override
  String get loanArchiveAction => 'Als geschlossen markieren';

  @override
  String get loanRestoreAction => 'Wiedereröffnen';

  @override
  String get loanPaidLabel => 'Bezahlt';

  @override
  String get loanOverpaymentRemaining => 'Verbleibende Zinsen';

  @override
  String get loanNextPaymentDate => 'Nächste Zahlung';

  @override
  String get loanPaymentRegular => 'Regulär';

  @override
  String get loanPaymentEarly => 'Vorzeitig';

  @override
  String get loanPrincipalPart => 'Tilgung';

  @override
  String get loanInterestPart => 'Zinsen';

  @override
  String get loanStrategyReduceTerm => 'Laufzeit verkürzen';

  @override
  String get loanStrategyReducePayment => 'Rate senken';

  @override
  String get loanSavedInterest => 'Gesparte Zinsen';

  @override
  String get loanMonthsSaved => 'Gesparte Monate';

  @override
  String get loanNewMonthlyPayment => 'Neue Monatsrate';

  @override
  String get loanCreateTransaction => 'Wallet-Transaktion erstellen';

  @override
  String get loanScheduleTab => 'Zahlungsplan';

  @override
  String get loanHistoryTab => 'Verlauf';

  @override
  String get loanNoSchedule => 'Keine geplanten Zahlungen';

  @override
  String get loanNoPayments => 'Noch keine Zahlungen erfasst';

  @override
  String get loanSaveAction => 'Speichern';

  @override
  String get loanEditAction => 'Bearbeiten';

  @override
  String get loanDeleteAction => 'Löschen';

  @override
  String loanOverdueDays(int days) {
    return 'Überfällig um $days T.';
  }

  @override
  String get loanNotFound => 'Kredit nicht gefunden';

  @override
  String get loanFieldStartDate => 'Startdatum';

  @override
  String get loanValidationRemainingExceedsPrincipal =>
      'Restschuld darf Betrag nicht übersteigen';

  @override
  String get loanValidationTerm => 'Laufzeit von 1 bis 600 Monaten eingeben';

  @override
  String get loanValidationRate => 'Zinssatz von 0 bis 999 % eingeben';

  @override
  String get loanPaymentExceedsBalance =>
      'Die Tilgung übersteigt die Restschuld';

  @override
  String get loanAddCard => 'Karte hinzufügen';

  @override
  String get loanAddDebt => 'Schuld hinzufügen';

  @override
  String get loanDebtAmount => 'Schuldbetrag';

  @override
  String get loanReceiveAction => 'Erhalten';

  @override
  String get transferFullBalance => 'Gesamtes Guthaben';

  @override
  String get loanPaymentDate => 'Zahlungsdatum';

  @override
  String loanWalletAmountHint(String amount) {
    return 'Wallet: $amount';
  }

  @override
  String get loanCategoryCredit => 'Kredit';

  @override
  String get loanSchemeAnnuityHint => 'Gleiche monatliche Raten';

  @override
  String get loanSchemeDifferentiatedHint => 'Raten sinken jeden Monat';

  @override
  String get loanSectionMain => 'Grundlagen';

  @override
  String get loanSectionTerms => 'Konditionen';

  @override
  String get loanSectionSchedule => 'Zeitplan & Wallet';

  @override
  String get loanNotSet => 'Nicht festgelegt';

  @override
  String loanPaymentDayValue(int day) {
    return 'Tag $day';
  }

  @override
  String get loanTotalInterest => 'Gesamtzinsen';

  @override
  String get shoppingNoWallet => 'Ohne Wallet';

  @override
  String get loanFullPrincipal => 'Gesamte Restschuld';

  @override
  String get loanBalanceAfterPayment => 'Restschuld nach Zahlung';

  @override
  String get clearAmount => 'Betrag löschen';

  @override
  String get shopProduce => 'Obst und Gemüse';

  @override
  String get shopDairy => 'Milchprodukte';

  @override
  String get shopMeat => 'Fleisch und Fisch';

  @override
  String get shopDrinks => 'Getränke';

  @override
  String get shopPantry => 'Vorrat';

  @override
  String get shopHousehold => 'Haushalt';

  @override
  String get shopOther => 'Sonstiges';

  @override
  String get shopAdd => 'Hinzufügen';

  @override
  String get shopMilk => 'Milch';

  @override
  String get shopBread => 'Brot';

  @override
  String get shopEggs => 'Eier';

  @override
  String get shopRice => 'Reis';

  @override
  String get shopPasta => 'Nudeln';

  @override
  String get shopOil => 'Öl';

  @override
  String get shopSoap => 'Seife';

  @override
  String get shopDetergent => 'Waschmittel';

  @override
  String get shopBags => 'Müllbeutel';

  @override
  String get shopWater => 'Wasser';

  @override
  String get shopSnacks => 'Snacks';

  @override
  String get shopWipes => 'Feuchttücher';

  @override
  String get undoDeleted => 'Gelöscht';

  @override
  String get undoArchived => 'Archiviert';

  @override
  String get undoRestored => 'Wiederhergestellt';

  @override
  String get shopBulk => 'Mehrere Artikel hinzufügen';

  @override
  String get shopLiteral => 'Namen beibehalten';

  @override
  String get shopMerge => 'Menge erhöhen';

  @override
  String get shopMissing => 'Ohne Preis';

  @override
  String get shopPlan => 'Plan';

  @override
  String get shopForecast => 'Zum Plan';

  @override
  String get shopActual => 'Tatsächlicher Stückpreis';

  @override
  String get shopMode => 'Einkaufsmodus';

  @override
  String get shopFinish => 'Einkauf abschließen';

  @override
  String get shopMove => 'Übrige Artikel in neue Liste verschieben';

  @override
  String get shopTemplate => 'Vorlage';

  @override
  String get shopRefresh => 'Preise aktualisieren';

  @override
  String get shopHistory => 'Preisverlauf';

  @override
  String get shopPin => 'Favorit';

  @override
  String get shopClear => 'Vorschläge und Favoriten löschen';

  @override
  String get shopBarcode => 'Barcode';

  @override
  String get shopReceipt => 'Kassenbon';

  @override
  String get shopScanError => 'Foto nicht lesbar';

  @override
  String get shopManual => 'Manuell';

  @override
  String get shopRecent => 'Zuletzt';

  @override
  String get shopFrequent => 'Häufig';

  @override
  String get periodLastYear => 'Letztes Jahr';

  @override
  String get profileCurrencyAndRates => 'Währung & Kurse';

  @override
  String get profileSecurity => 'Sicherheit';

  @override
  String get shopCamera => 'Kamera';

  @override
  String get shopGallery => 'Datei';

  @override
  String get planFree => 'Diesen Monat verfügbar';

  @override
  String get planDaily => 'Pro Tag';

  @override
  String get planGoals => 'Sparziele';

  @override
  String get planTarget => 'Zielbetrag';

  @override
  String get planDeposit => 'Zurücklegen';

  @override
  String get planRelease => 'Freigeben';

  @override
  String get planDue => 'Zieldatum';

  @override
  String get planNote =>
      'Schätzung für dieses Konto ohne künftige Einnahmen. Regelmäßige Ausgaben und Kredite in Kontowährung auf Duplikate prüfen.';

  @override
  String get planRemove => 'Ziel löschen und Ersparnisse freigeben?';

  @override
  String get planPin => 'Vorlage anheften';

  @override
  String get planUnpin => 'Vorlage lösen';

  @override
  String get planChange => 'Änderung zum Vorzeitraum';

  @override
  String get planLargest => 'Größte Änderung';

  @override
  String get planLeft => 'Übrig';

  @override
  String get uxMore => 'Mehr';

  @override
  String get uxNav => 'Navigation';

  @override
  String get uxHow => 'Wie wird das berechnet?';

  @override
  String get uxShort => 'Fehlbetrag';

  @override
  String get uxOver => 'Überschreitung';

  @override
  String get uxCreate => 'Ziel erstellen';

  @override
  String get uxLimit => 'Verfügbarer Betrag';

  @override
  String get uxExtra => 'Der verfügbare Betrag wird überschritten. Fortfahren?';

  @override
  String get uxAgain => 'Speichern und weiter';

  @override
  String get uxDraft => 'Entwurf wiederherstellen?';

  @override
  String get uxOpening => 'Anfangssaldo';

  @override
  String get uxSkip => 'Überspringen';

  @override
  String get uxBackup => 'Letzte Sicherung';

  @override
  String get uxLargest => 'Größte Ausgabe';

  @override
  String get uxHint =>
      '+ gedrückt halten für Schnellaktionen. Zum Wiederholen nach rechts wischen.';

  @override
  String get uxAfter => 'Nach dem Kauf';

  @override
  String get uxTrack => 'Was möchtest du verfolgen?';

  @override
  String get uxFail => 'Speichern fehlgeschlagen. Erneut versuchen.';

  @override
  String get uxFinish => 'Ziel erreicht!';

  @override
  String get uxNew => 'Neu im Zeitraum';

  @override
  String get uxGoalsEmpty =>
      'Lege Geld für ein Ziel zurück. Dein Kontostand bleibt gleich.';

  @override
  String get uxChart => 'Diagramm wechseln';

  @override
  String get uxSaved => 'Buchung gespeichert';

  @override
  String get uxRise => 'Anstieg der Ausgaben um';

  @override
  String get uxFall => 'Rückgang der Ausgaben um';

  @override
  String get uxNoBackup => 'Noch keine Sicherung';

  @override
  String get walletCurrencyLocked =>
      'Diese Geldbörse enthält Daten. Für eine andere Währung erstelle eine neue Geldbörse und überweise das Geld.';

  @override
  String get monthPlanTitle => 'Monatsplan';

  @override
  String get missedTransactions => 'Verpasste Buchungen';

  @override
  String get hideKeypad => 'Tastatur ausblenden';
}
