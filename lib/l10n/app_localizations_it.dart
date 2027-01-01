// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get betweenWallets => 'Tra conti';

  @override
  String get shoppingAfterAll => 'Dopo gli acquisti';

  @override
  String get loanUsed => 'Utilizzato';

  @override
  String get yes => 'Sì';

  @override
  String get no => 'No';

  @override
  String get bottomSheetClose => 'Chiudi';

  @override
  String get light => 'Chiaro';

  @override
  String get dark => 'Scuro';

  @override
  String get homeButtonIncome => 'Entrata';

  @override
  String get homeButtonExpense => 'Uscita';

  @override
  String get profileTitle => 'Impostazioni';

  @override
  String get profileTheme => 'Tema';

  @override
  String get profileMainCurrency => 'Valuta principale';

  @override
  String get profileSupport => 'Supporto';

  @override
  String get profileEdit => 'Modifica';

  @override
  String get settingWalletTitleAdd => 'Crea un portafoglio';

  @override
  String get settingWalletTitleUpdate => 'Impostazioni del portafoglio attuale';

  @override
  String get settingWalletName => 'Nome*';

  @override
  String get settingWalletDescription => 'Descrizione';

  @override
  String get settingWalletCurrency => 'Valuta*';

  @override
  String get settingWalletShowBalance => 'Mostra saldo nella home';

  @override
  String get settingWalletIsRoundUp => 'Arrotonda gli importi a numeri interi';

  @override
  String get settingWalletButtonAdd => 'Aggiungi portafoglio';

  @override
  String get settingWalletButtonSave => 'Salva';

  @override
  String get settingWalletErrorName => 'Inserisci il nome';

  @override
  String get settingWalletErrorCurrency => 'Seleziona una valuta';

  @override
  String get walletItemName => 'nome';

  @override
  String get walletItemDescription => 'descrizione';

  @override
  String get currentWalletBottomTitle => 'I tuoi portafogli';

  @override
  String get tranItemToday => 'oggi';

  @override
  String get tranItemYesterday => 'ieri';

  @override
  String get tranItemIncome => 'entrate da';

  @override
  String get tranItemExpense => 'spese per';

  @override
  String get tranItemErrorAmount => 'Inserisci l\'importo';

  @override
  String get tranItemErrorCategory => 'Inserisci la categoria';

  @override
  String get dialogDeleteTitle => 'Conferma';

  @override
  String get dialogDeleteContent =>
      'Sei sicuro di voler eliminare questo elemento?';

  @override
  String get dialogDeleteDelete => 'Elimina';

  @override
  String get dialogDeleteCancel => 'Annulla';

  @override
  String get analyticsTitle => 'Analisi';

  @override
  String get analyticsCategoryItemCount => 'transazioni';

  @override
  String analyticsCategoryPeriod(String period) {
    return '$period';
  }

  @override
  String analyticsCategoryEmpty(String period) {
    return 'Nessuna analisi per il periodo $period';
  }

  @override
  String get analyticsCategoryEmptyDesc =>
      'Aggiungi transazioni o seleziona un altro periodo per vedere grafici analitici dettagliati.';

  @override
  String get analyticsIncome => 'Entrate';

  @override
  String get analyticsExpenses => 'Uscite';

  @override
  String get analyticsTotal => 'Totale';

  @override
  String get analyticsTurnover => 'Entrate e uscite';

  @override
  String get analyticsTotalPeriod => 'Totale';

  @override
  String get walletFieldEmpty => 'Scegli un portafoglio';

  @override
  String get transferTitle => 'Trasferimento tra portafogli';

  @override
  String get transferAmount => 'Importo';

  @override
  String get transferExchangeRate => 'Tasso di cambio';

  @override
  String get transferTotal => 'Totale';

  @override
  String get transferDone => 'Fatto';

  @override
  String get transferErrorWallet => 'Seleziona portafogli diversi';

  @override
  String transferDescription(String from, String to, String rate) {
    return 'trasferimento da $from a $to, tasso di cambio $rate';
  }

  @override
  String get from => 'Da';

  @override
  String get to => 'A';

  @override
  String get rfcSalary => 'Stipendio';

  @override
  String get rfcBonuses => 'Bonus';

  @override
  String get rfcGifts => 'Regali';

  @override
  String get rfcSales => 'Vendite';

  @override
  String get rfcInvestments => 'Investimenti';

  @override
  String get rfcRent => 'Affitto';

  @override
  String get rfcFreelance => 'Freelance';

  @override
  String get rfcDividends => 'Dividendi';

  @override
  String get rfcTaxRefunds => 'Rimborsi fiscali';

  @override
  String get rfcCashback => 'Cashback';

  @override
  String get rfcOtherIncome => 'Altre entrate';

  @override
  String get rfcFoodAndDrinks => 'Cibo e bevande';

  @override
  String get rfcGroceries => 'Spesa alimentare';

  @override
  String get rfcRestaurantsAndCafes => 'Ristoranti e bar';

  @override
  String get rfcTransport => 'Trasporti';

  @override
  String get rfcPublicTransport => 'Trasporto pubblico';

  @override
  String get rfcPrivateTransport => 'Trasporto privato';

  @override
  String get rfcFuel => 'Carburante';

  @override
  String get rfcParking => 'Parcheggio';

  @override
  String get rfcHousing => 'Casa';

  @override
  String get rfcRentExpenses => 'Affitto';

  @override
  String get rfcMortgage => 'Mutuo';

  @override
  String get rfcUtilities => 'Utenze';

  @override
  String get rfcRepairsAndMaintenance => 'Riparazioni e manutenzione';

  @override
  String get rfcClothingAndFootwear => 'Abbigliamento e calzature';

  @override
  String get rfcHealth => 'Salute';

  @override
  String get rfcMedicine => 'Medicinali';

  @override
  String get rfcInsurance => 'Assicurazione';

  @override
  String get rfcDoctorVisits => 'Visite mediche';

  @override
  String get rfcEntertainment => 'Intrattenimento';

  @override
  String get rfcMoviesAndTheater => 'Cinema e teatro';

  @override
  String get rfcTravelAndVacations => 'Viaggi e vacanze';

  @override
  String get rfcHobbies => 'Hobby';

  @override
  String get rfcSportsAndFitness => 'Sport e fitness';

  @override
  String get rfcGymMemberships => 'Abbonamenti in palestra';

  @override
  String get rfcSportsEvents => 'Eventi sportivi';

  @override
  String get rfcEducation => 'Istruzione';

  @override
  String get rfcCoursesAndTraining => 'Corsi e formazione';

  @override
  String get rfcLearningMaterials => 'Materiale didattico';

  @override
  String get rfcLoansAndDebts => 'Prestiti e debiti';

  @override
  String get rfcLoanPayments => 'Rate dei prestiti';

  @override
  String get rfcLoanInterest => 'Interessi sui prestiti';

  @override
  String get rfcPets => 'Animali domestici';

  @override
  String get rfcFoodAndCare => 'Cibo e cura';

  @override
  String get rfcVeterinary => 'Veterinario';

  @override
  String get rfcGiftsAndCharity => 'Regali e beneficenza';

  @override
  String get rfcInternetAndCommunication => 'Internet e comunicazione';

  @override
  String get rfcPersonalExpenses => 'Spese personali';

  @override
  String get rfcInvestmentsExpenses => 'Investimenti';

  @override
  String get rfcOtherExpenses => 'Altre spese';

  @override
  String get rfcTransfer => 'Trasferimento';

  @override
  String get rfcAuto => 'Auto';

  @override
  String get rfcAutoFuel => 'Carburante';

  @override
  String get rfcAutoMaintenance => 'Manutenzione';

  @override
  String get rfcAutoInsurance => 'Assicurazione';

  @override
  String get rfcAutoRepairs => 'Riparazioni';

  @override
  String get rfcAutoParking => 'Parcheggio';

  @override
  String get rfcAutoCarTolls => 'Pedaggi';

  @override
  String get rfcAutoCarWash => 'Autolavaggio';

  @override
  String get rfcAutoTires => 'Pneumatici';

  @override
  String get rfcAutoRegistration => 'Immatricolazione';

  @override
  String get settingTranTitle => 'Modifica';

  @override
  String get settingTranTitleNew => 'Nuova transazione';

  @override
  String get settingTranSave => 'Salva';

  @override
  String get settingTranIncome => 'Entrata';

  @override
  String get settingTranExpenses => 'Uscita';

  @override
  String get settingTranDescription => 'Descrizione';

  @override
  String get totalSum => 'Saldo attuale';

  @override
  String get incomesSum => 'Entrate';

  @override
  String get expensesSum => 'Uscite';

  @override
  String get backupTitle => 'Backup e ripristino';

  @override
  String get backupButton => 'Backup e ripristino';

  @override
  String get backupFilename => 'Nome file';

  @override
  String get backupSize => 'Dimensione';

  @override
  String get backupArchiving => 'Crea backup';

  @override
  String get backupRecovery => 'Ripristina da backup';

  @override
  String get walletsTitle => 'I miei portafogli';

  @override
  String get walletsButton => 'I miei portafogli';

  @override
  String get transactionsTitle => 'Transazioni';

  @override
  String get error => 'Errore';

  @override
  String get success => 'Successo';

  @override
  String get backupSavedSuccess => 'Backup salvato con successo';

  @override
  String get backupRestoredSuccess => 'Dati ripristinati con successo';

  @override
  String get backupCancelled => 'Salvataggio del backup annullato';

  @override
  String get backupErrorMsg =>
      'Il file selezionato non è un backup Pecunia valido';

  @override
  String get backupRestoreConfirmTitle => 'Ripristinare i dati?';

  @override
  String get backupRestoreConfirmContent =>
      'I dati attuali verranno completamente sostituiti dal file di backup selezionato. Questa azione non può essere annullata.';

  @override
  String get appLockTitle => 'App bloccata';

  @override
  String get appLockSubtitle => 'Sblocca per aprire le tue finanze';

  @override
  String get appLockPinLabel => 'PIN';

  @override
  String get appLockPinError => 'PIN errato';

  @override
  String get appLockUnlock => 'Sblocca';

  @override
  String get appLockUseBiometric => 'Usa biometria';

  @override
  String get appLockBiometricReason => 'Sblocca Pecunia';

  @override
  String get appLockEnable => 'Blocco app';

  @override
  String get appLockSetPinTitle => 'Imposta PIN dell\'app';

  @override
  String get appLockSetPinContent => 'Scegli un PIN di almeno 4 cifre';

  @override
  String get appLockSavePin => 'Salva PIN';

  @override
  String get appLockBiometricEnable => 'Sblocca con biometria';

  @override
  String get appLockChangePin => 'Cambia PIN';

  @override
  String get appLockChangePinTitle => 'Cambia PIN dell\'app';

  @override
  String get appLockBiometricError => 'Autenticazione biometrica non riuscita';

  @override
  String get labelSubcategory => 'Sottocategoria';

  @override
  String get startupErrorTitle => 'Impossibile avviare l\'app';

  @override
  String get startupErrorRetry => 'Riprova';

  @override
  String get dataLoadError => 'Impossibile caricare i dati';

  @override
  String get routeErrorTitle => 'Pagina non trovata';

  @override
  String get routeErrorHome => 'Vai alla home';

  @override
  String get walletDeleteLastError =>
      'Impossibile eliminare l\'ultimo portafoglio';

  @override
  String get monthlySummary => 'Riepilogo mensile';

  @override
  String get searchPlaceholder =>
      'Cerca per descrizione, categoria o importo...';

  @override
  String get emptySearchTitle => 'Nessun risultato trovato';

  @override
  String get emptySearchDesc =>
      'Prova a modificare la ricerca o a reimpostare i filtri.';

  @override
  String get emptyTransactionsTitle => 'Nessuna transazione';

  @override
  String get emptyTransactionsDesc =>
      'Nessuna operazione trovata in questa categoria per il periodo selezionato.';

  @override
  String get totalForPeriod => 'Totale del periodo';

  @override
  String get dateToday => 'Oggi';

  @override
  String get dateTomorrow => 'Domani';

  @override
  String get timeLabel => 'Ora';

  @override
  String get dateYesterday => 'Ieri';

  @override
  String get emptyHistoryTitle => 'La cronologia è vuota';

  @override
  String get emptyHistoryDesc =>
      'Le tue transazioni recenti per questo portafoglio appariranno qui.';

  @override
  String get profileDonate => 'Supporta il progetto';

  @override
  String get donateTitle => 'Supporta il progetto';

  @override
  String get donateThanks => 'Grazie per aver scelto Pecunia!';

  @override
  String get donateDescription =>
      'Se ti piace l\'app, puoi supportare l\'autore con una donazione o inviare feedback e suggerimenti via e-mail.';

  @override
  String get donateContactAuthor => 'Contatta l\'autore';

  @override
  String get donateCrypto => 'Dona cripto';

  @override
  String get donateCopied => 'Indirizzo copiato negli appunti';

  @override
  String get categoriesTitle => 'Categorie';

  @override
  String get categoriesButton => 'Categorie';

  @override
  String get categoriesCustomSection => 'Categorie personalizzate';

  @override
  String get categoriesBuiltInSection => 'Categorie predefinite';

  @override
  String get categoriesAdd => 'Nuova categoria';

  @override
  String get categoriesAddSubcategory => 'Nuova sottocategoria';

  @override
  String get categoriesEdit => 'Modifica categoria';

  @override
  String get categoriesEditSubcategory => 'Modifica sottocategoria';

  @override
  String get categoriesNameHint => 'Nome categoria';

  @override
  String get categoriesNameEmptyError => 'Inserisci il nome della categoria';

  @override
  String get categoriesIconLabel => 'Icona';

  @override
  String get categoriesArchive => 'Archivia';

  @override
  String get categoriesRestore => 'Ripristina';

  @override
  String get categoriesArchivedBadge => 'Archiviata';

  @override
  String get categoriesShowArchived => 'Mostra archiviate';

  @override
  String get categoriesEmptyCustom => 'Nessuna categoria personalizzata';

  @override
  String get homeButtonTransfer => 'Trasferisci';

  @override
  String get profileLanguage => 'Lingua';

  @override
  String get profileAppearance => 'Aspetto';

  @override
  String get profileManagement => 'Gestione';

  @override
  String get profileAbout => 'Informazioni';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get analyticsPeriodYear => 'Anno';

  @override
  String get analyticsPeriodMonth => 'Mese';

  @override
  String get analyticsPeriodDay => 'Giorno';

  @override
  String get analyticsPrevPeriod => 'Periodo precedente';

  @override
  String get analyticsNextPeriod => 'Periodo successivo';

  @override
  String transactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transazioni',
      one: '$count transazione',
    );
    return '$_temp0';
  }

  @override
  String get transferNeedTwoWallets =>
      'Sono necessari almeno due portafogli per un trasferimento';

  @override
  String get swapWallets => 'Scambia portafogli';

  @override
  String get transferRateDirection => 'Inverti direzione del tasso di cambio';

  @override
  String get backupDescription =>
      'Salva una copia del database sul dispositivo o ripristina i dati da un file .db.';

  @override
  String get backupRestoreConfirmAction => 'Ripristina';

  @override
  String get balanceHidden => 'Nascosto';

  @override
  String get categoryHide => 'Nascondi categoria';

  @override
  String get categoryShow => 'Mostra categoria';

  @override
  String get walletEdit => 'Modifica portafoglio';

  @override
  String get searchClear => 'Cancella ricerca';

  @override
  String get navHome => 'Home';

  @override
  String get periodThisMonth => 'Questo mese';

  @override
  String get periodLastMonth => 'Mese scorso';

  @override
  String get periodCustom => 'Periodo';

  @override
  String get categoryAddShort => 'Aggiungi';

  @override
  String get transactionDeleted => 'Transazione eliminata';

  @override
  String get undoAction => 'Annulla';

  @override
  String analyticsVsPrevious(String delta) {
    return '$delta vs prec.';
  }

  @override
  String get analyticsAllWallets => 'Tutti i portafogli';

  @override
  String budgetDialogTitle(String category) {
    return 'Limite mensile: $category';
  }

  @override
  String get budgetMonthlyLimit => 'Limite mensile';

  @override
  String get budgetClear => 'Rimuovi';

  @override
  String get backupWrongPassword => 'Password del backup errata';

  @override
  String get backupPasswordCreateTitle => 'Proteggi backup';

  @override
  String get backupPasswordCreateHint =>
      'Inserisci una password. Ti servirà per ripristinare questo backup su un altro dispositivo o dopo la reinstallazione.';

  @override
  String get backupPasswordRestoreTitle => 'Inserisci password del backup';

  @override
  String get backupPasswordRestoreHint =>
      'Inserisci la password utilizzata durante la creazione di questo backup.';

  @override
  String get backupPasswordLabel => 'Password';

  @override
  String get backupPasswordConfirmLabel => 'Conferma password';

  @override
  String get backupPasswordEmptyError => 'Inserisci una password';

  @override
  String get backupPasswordMismatchError => 'Le password non corrispondono';

  @override
  String get backupPasswordSubmit => 'Continua';

  @override
  String get tranRepeatLabel => 'Ripeti';

  @override
  String get tranRepeatNone => 'Non ripetere';

  @override
  String get tranRepeatWeekly => 'Settimanale';

  @override
  String get tranRepeatMonthly => 'Mensile';

  @override
  String budgetWarningAlert(String category, int percent) {
    return 'Budget $category raggiunto al $percent%';
  }

  @override
  String budgetExceededAlert(String category, int percent) {
    return 'Budget $category superato ($percent%)';
  }

  @override
  String get backupExportCsv => 'Esporta CSV';

  @override
  String get recurringTitle => 'Transazioni ricorrenti';

  @override
  String get recurringEmptyTitle => 'Nessuna transazione ricorrente';

  @override
  String get recurringEmptySubtitle =>
      'Aggiungi una pianificazione per abbonamenti, affitto o stipendio';

  @override
  String get recurringAdd => 'Nuova regola';

  @override
  String get recurringEdit => 'Modifica regola';

  @override
  String get recurringPause => 'Pausa';

  @override
  String get recurringResume => 'Riprendi';

  @override
  String get recurringPaused => 'In pausa';

  @override
  String recurringNextRun(String date) {
    return 'Prossima: $date';
  }

  @override
  String get currencyRatesTitle => 'Tassi di cambio';

  @override
  String get currencyRatesSubtitle =>
      'Usati per convertire i saldi nella tua valuta principale';

  @override
  String currencyRatesBaseInfo(String currency) {
    return 'Valuta base: $currency';
  }

  @override
  String get currencyRatesActiveSection => 'Valute dei portafogli';

  @override
  String get currencyRatesOtherSection => 'Altre valute';

  @override
  String get currencyRatesCustomBadge => 'Personalizzato';

  @override
  String currencyRatesEditTitle(String from, String to) {
    return 'Tasso $from a $to';
  }

  @override
  String get currencyRatesUseDefault => 'Predefinito';

  @override
  String get currencyRatesResetAll => 'Ripristina tutto';

  @override
  String get currencyRatesResetConfirm =>
      'Ripristinare tutti i tassi personalizzati?';

  @override
  String get currencyRatesAdd => 'Aggiungi valuta';

  @override
  String get backupImportCsv => 'Importa CSV';

  @override
  String get backupImportCsvAction => 'Importa';

  @override
  String get backupCsvEmpty => 'Nessuna transazione valida trovata nel CSV';

  @override
  String backupCsvPreviewCount(int count) {
    return 'Transazioni da importare: $count';
  }

  @override
  String backupCsvPreviewNewWallets(String wallets) {
    return 'Nuovi portafogli da creare: $wallets';
  }

  @override
  String backupCsvPreviewSkipped(int count) {
    return 'Righe ignorate: $count';
  }

  @override
  String backupCsvImported(int count) {
    return 'Importate $count transazioni';
  }

  @override
  String get walletLabel => 'Portafoglio';

  @override
  String get currencyRatesSourceSection => 'Fonte dei tassi';

  @override
  String get currencyRatesSourceFawaz => 'Fawaz Ahmed API';

  @override
  String get currencyRatesSourceFawazDesc =>
      'jsDelivr CDN · 150+ valute, giornaliero';

  @override
  String get currencyRatesSourceExchangeRate => 'ExchangeRate-API';

  @override
  String get currencyRatesSourceExchangeRateDesc =>
      'Open Access · 150+ valute, giornaliero';

  @override
  String get currencyRatesSourceManual => 'Manuale (offline)';

  @override
  String get currencyRatesSourceManualDesc =>
      'Nessuna richiesta di rete, tassi integrati e personalizzati';

  @override
  String get currencyRatesUpdating => 'Aggiornamento tassi...';

  @override
  String currencyRatesUpdatedAt(String date) {
    return 'Aggiornato: $date';
  }

  @override
  String get currencyRatesNeverUpdated => 'Non ancora aggiornato';

  @override
  String get currencyRatesOfflineHint => 'Aggiornamento automatico disattivato';

  @override
  String get currencyRatesUpdateNow => 'Aggiorna ora';

  @override
  String get currencyRatesRetry => 'Riprova';

  @override
  String get currencyRatesUpdateError =>
      'Impossibile aggiornare i tassi. Uso della cache.';

  @override
  String currencyRatesFallbackNotice(String source) {
    return 'Aggiornato tramite fonte di riserva ($source)';
  }

  @override
  String get currencyRatesApiBadge => 'API';

  @override
  String get currencyRatesAttribution => 'Tassi da ExchangeRate-API';

  @override
  String currencyRatesMarketHint(String from, String rate, String to) {
    return 'Tasso di mercato: 1 $from = $rate $to';
  }

  @override
  String transferDescriptionSameCurrency(String from, String to) {
    return 'trasferimento da $from a $to';
  }

  @override
  String get currencyRatesUpdateErrorNoCache =>
      'Impossibile aggiornare i tassi. Uso dei tassi integrati.';

  @override
  String get currencyRatesInvalidError => 'Inserisci un tasso positivo valido';

  @override
  String get currencyRatesNoRateBadge => 'Nessun tasso';

  @override
  String currencyRatesDefaultHint(String from, String rate, String to) {
    return 'Tasso integrato: 1 $from = $rate $to';
  }

  @override
  String get resetFilters => 'Reimposta filtri';

  @override
  String get appLockDelay => 'Blocco automatico';

  @override
  String get appLockDelayImmediate => 'Immediatamente';

  @override
  String appLockDelaySeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String appLockDelayMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get walletEditTooltip => 'Modifica portafoglio';

  @override
  String get dateRangeLast7Days => 'Ultimi 7 giorni';

  @override
  String get dateRangeLast30Days => 'Ultimi 30 giorni';

  @override
  String get dateRangeThisYear => 'Quest\'anno';

  @override
  String get datePickerSelectRange => 'Seleziona periodo';

  @override
  String get datePickerSelectDate => 'Seleziona data';

  @override
  String get datePickerApply => 'Applica';

  @override
  String get listsTitle => 'Liste';

  @override
  String get shoppingListsTitle => 'Liste della spesa';

  @override
  String get listsPlaceholderSubtitle =>
      'Le liste della spesa appariranno qui presto.';

  @override
  String get shoppingListsActiveTab => 'Attive';

  @override
  String get shoppingListsArchiveTab => 'Archivio';

  @override
  String get shoppingListsEmptyTitle => 'Nessuna lista della spesa';

  @override
  String get shoppingListsEmptySubtitle =>
      'Crea una lista per spuntare gli acquisti, controllare il budget e trasformarla in una spesa.';

  @override
  String get shoppingListsArchiveEmptyTitle => 'L\'archivio è vuoto';

  @override
  String get shoppingListsArchiveEmptySubtitle =>
      'Le liste archiviate appariranno qui.';

  @override
  String get shoppingListCreateTitle => 'Nuova lista';

  @override
  String get shoppingListEditTitle => 'Modifica lista';

  @override
  String get shoppingListNameLabel => 'Nome della lista';

  @override
  String get shoppingListNameHint => 'es. Spesa';

  @override
  String get shoppingListTitleRequired => 'Inserisci un nome';

  @override
  String get shoppingListLimitLabel => 'Limite di budget';

  @override
  String get shoppingListLimitHint => 'Facoltativo';

  @override
  String get shoppingListWalletLabel => 'Portafoglio';

  @override
  String shoppingListBoughtProgress(Object checked, Object total) {
    return 'Acquistati $checked di $total';
  }

  @override
  String get shoppingListEditAction => 'Modifica';

  @override
  String get shoppingListArchiveAction => 'Archivia';

  @override
  String get shoppingListRestoreAction => 'Ripristina';

  @override
  String get shoppingListLinkedBadge => 'Nelle spese';

  @override
  String shoppingProjectedOverage(Object amount) {
    return 'Sforamento previsto di $amount';
  }

  @override
  String shoppingListLimitExceededShort(Object amount) {
    return 'Oltre di $amount';
  }

  @override
  String shoppingListLimitWarningShort(Object percent) {
    return '$percent% del limite';
  }

  @override
  String get shoppingListArchivedToast => 'Lista archiviata';

  @override
  String get shoppingListRestoredToast => 'Lista ripristinata';

  @override
  String get shoppingListUndoAction => 'Annulla';

  @override
  String get shoppingListNotFound => 'Lista della spesa non trovata';

  @override
  String get shoppingListCheckedTotalLabel => 'Acquistato';

  @override
  String get shoppingListPlannedTotalLabel => 'Totale';

  @override
  String get shoppingListAddLimitButton => 'Imposta limite';

  @override
  String shoppingListTotalPlannedValue(Object amount) {
    return 'Totale lista: $amount';
  }

  @override
  String shoppingListLimitExceededBanner(Object amount) {
    return 'Limite superato di $amount';
  }

  @override
  String shoppingListLimitWarningBanner(Object percent, Object remaining) {
    return '$percent% del limite usato · $remaining rimanenti';
  }

  @override
  String shoppingListLimitRemainingText(Object amount) {
    return 'Rimanente: $amount';
  }

  @override
  String get shoppingListTransferToExpense => 'Trasforma in spesa';

  @override
  String shoppingListTransferWithAmount(Object amount) {
    return 'Trasforma in spesa · $amount';
  }

  @override
  String get shoppingListTransferredPrompt => 'Spesa salvata e collegata';

  @override
  String get shoppingListLinkedExpenseTitle => 'Collegata alla spesa';

  @override
  String get shoppingListSyncAmountAction => 'Aggiorna importo spesa';

  @override
  String get shoppingListLinkedAmountUpdated => 'Importo spesa aggiornato';

  @override
  String get shoppingListUnlinkAction => 'Scollega';

  @override
  String get shoppingListLinkExistingAction => 'Collega spesa esistente';

  @override
  String get shoppingListNoExpensesToLink =>
      'Nessuna spesa recente in questo portafoglio';

  @override
  String get shoppingListEmptyItemsTitle => 'La lista è vuota';

  @override
  String get shoppingListEmptyItemsSubtitle =>
      'Aggiungi articoli qui sotto — i prezzi sono facoltativi.';

  @override
  String shoppingListCheckedSection(Object count) {
    return 'Acquistati ($count)';
  }

  @override
  String get shoppingItemAddHint => 'Aggiungi articolo...';

  @override
  String get shoppingItemPriceHint => 'Prezzo';

  @override
  String get shoppingItemEditTitle => 'Modifica articolo';

  @override
  String get shoppingItemNameLabel => 'Nome articolo';

  @override
  String get shoppingItemNameRequired => 'Inserisci il nome dell\'articolo';

  @override
  String get shoppingItemPriceLabel => 'Prezzo unitario';

  @override
  String get shoppingListDuplicateAction => 'Duplica';

  @override
  String get shoppingListDuplicatedToast => 'Lista duplicata';

  @override
  String get shoppingListUncheckAllAction => 'Deseleziona tutto';

  @override
  String get shoppingListClearCheckedAction => 'Elimina acquistati';

  @override
  String get shoppingListArchivedBanner => 'Lista archiviata — sola lettura';

  @override
  String get shoppingItemDeletedToast => 'Articolo rimosso';

  @override
  String get shoppingItemInvalidNumber => 'Inserisci un numero valido';

  @override
  String get shoppingItemQuantityLabel => 'Qtà';

  @override
  String shoppingItemLineTotal(Object amount) {
    return 'Totale: $amount';
  }

  @override
  String get shoppingListLimitReachedText => 'Limite raggiunto';

  @override
  String get searchListsHint => 'Cerca liste...';

  @override
  String get searchLoansHint => 'Cerca prestiti...';

  @override
  String get searchItemsHint => 'Cerca articoli...';

  @override
  String get searchNothingFound => 'Nessun risultato';

  @override
  String shoppingListCopyTitle(String title) {
    return '$title (copia)';
  }

  @override
  String get shoppingListDeletedToast => 'Lista eliminata';

  @override
  String get shoppingListCheckedClearedToast =>
      'Articoli selezionati eliminati';

  @override
  String get shoppingUnitPcs => 'pz';

  @override
  String get shoppingUnitKg => 'kg';

  @override
  String get shoppingUnitG => 'g';

  @override
  String get shoppingUnitL => 'L';

  @override
  String get shoppingUnitMl => 'ml';

  @override
  String get shoppingUnitPack => 'conf';

  @override
  String get shoppingItemEditPriceHint => 'Modifica prezzo';

  @override
  String get shoppingItemUnitLabel => 'Unità';

  @override
  String get shoppingListLinkSearchHint => 'Cerca spese...';

  @override
  String get shoppingItemReorderHint => 'Riordina articolo';

  @override
  String get loansTitle => 'Prestiti';

  @override
  String get loansEmptyTitle => 'Nessun prestito';

  @override
  String get loansEmptySubtitle =>
      'Tieni traccia di mutui, prestiti auto, carte di credito e debiti personali con piani di pagamento.';

  @override
  String get loansEmptyFiltered => 'Nulla in questa categoria';

  @override
  String get loansTotalDebt => 'Debito totale';

  @override
  String loansActiveCount(int count) {
    return '$count attivi';
  }

  @override
  String get loanMonthlyPayment => 'Rata mensile';

  @override
  String get loanOwedToMe => 'Mi devono';

  @override
  String get loanIOwe => 'Devo';

  @override
  String loanUpcomingPayment(String name) {
    return 'In arrivo: $name';
  }

  @override
  String get loanDueToday => 'Pagamento in scadenza oggi';

  @override
  String loanDueInDays(int days) {
    return 'Scade tra $days g.';
  }

  @override
  String get loanFilterAll => 'Tutti';

  @override
  String get loanFilterCredits => 'Prestiti';

  @override
  String get loanFilterCreditCards => 'Carte';

  @override
  String get loanFilterDebts => 'Debiti';

  @override
  String get loanFilterClosed => 'Chiusi';

  @override
  String get loanFormNewTitle => 'Nuovo prestito';

  @override
  String get loanFormEditTitle => 'Modifica prestito';

  @override
  String get loanTypeAnnuity => 'Rata costante';

  @override
  String get loanTypeDifferentiated => 'Decrescente';

  @override
  String get loanTypeCreditCard => 'Carta di credito';

  @override
  String get loanTypePersonalDebt => 'Debito personale';

  @override
  String get loanFieldName => 'Titolo';

  @override
  String get loanFieldLender => 'Banca / Prestatore';

  @override
  String get loanFieldPerson => 'Persona';

  @override
  String get loanFieldPrincipal => 'Importo del prestito';

  @override
  String get loanFieldCreditLimit => 'Limite di credito';

  @override
  String get loanFieldRemaining => 'Debito residuo';

  @override
  String get loanFieldRate => 'Tasso annuo';

  @override
  String get loanReviewTerm =>
      'Durata iniziale sconosciuta. Verifica la durata con la banca dopo la rimozione.';

  @override
  String get loanFieldTermMonths => 'Durata (mesi)';

  @override
  String get loanFieldPaymentDay => 'Giorno di pagamento';

  @override
  String get loanFieldGraceEnd => 'Fine periodo di grazia';

  @override
  String get loanFieldGraceDays => 'Periodo di grazia (giorni)';

  @override
  String get loanFieldNotes => 'Note';

  @override
  String get loanValidationName => 'Inserisci un titolo';

  @override
  String get loanValidationAmount => 'Inserisci un importo valido';

  @override
  String get loanCreateAction => 'Aggiungi prestito';

  @override
  String get loanPayAction => 'Paga';

  @override
  String get loanAvailableCredit => 'Disponibile';

  @override
  String get loanClosedBadge => 'Chiuso';

  @override
  String get loanArchiveAction => 'Segna come chiuso';

  @override
  String get loanRestoreAction => 'Riapri';

  @override
  String get loanPaidLabel => 'Pagato';

  @override
  String get loanOverpaymentRemaining => 'Interessi residui';

  @override
  String get loanNextPaymentDate => 'Prossimo pagamento';

  @override
  String get loanPaymentRegular => 'Regolare';

  @override
  String get loanPaymentEarly => 'Anticipato';

  @override
  String get loanPrincipalPart => 'Capitale';

  @override
  String get loanInterestPart => 'Interessi';

  @override
  String get loanStrategyReduceTerm => 'Riduci durata';

  @override
  String get loanStrategyReducePayment => 'Riduci rata';

  @override
  String get loanSavedInterest => 'Interessi risparmiati';

  @override
  String get loanMonthsSaved => 'Mesi risparmiati';

  @override
  String get loanNewMonthlyPayment => 'Nuova rata mensile';

  @override
  String get loanCreateTransaction => 'Crea transazione nel portafoglio';

  @override
  String get loanScheduleTab => 'Piano';

  @override
  String get loanHistoryTab => 'Cronologia';

  @override
  String get loanNoSchedule => 'Nessuna rata programmata';

  @override
  String get loanNoPayments => 'Nessun pagamento registrato';

  @override
  String get loanSaveAction => 'Salva';

  @override
  String get loanEditAction => 'Modifica';

  @override
  String get loanDeleteAction => 'Elimina';

  @override
  String loanOverdueDays(int days) {
    return 'Scaduto da $days g.';
  }

  @override
  String get loanNotFound => 'Prestito non trovato';

  @override
  String get loanFieldStartDate => 'Data di inizio';

  @override
  String get loanValidationRemainingExceedsPrincipal =>
      'Il residuo non può superare il capitale';

  @override
  String get loanValidationTerm => 'Inserisci una durata da 1 a 600 mesi';

  @override
  String get loanValidationRate => 'Inserisci un tasso tra 0 e 999%';

  @override
  String get loanPaymentExceedsBalance =>
      'La quota capitale supera il debito residuo';

  @override
  String get loanAddCard => 'Aggiungi carta';

  @override
  String get loanAddDebt => 'Aggiungi debito';

  @override
  String get loanDebtAmount => 'Importo del debito';

  @override
  String get loanReceiveAction => 'Ricevi';

  @override
  String get transferFullBalance => 'Saldo totale';

  @override
  String get loanPaymentDate => 'Data del pagamento';

  @override
  String loanWalletAmountHint(String amount) {
    return 'Portafoglio: $amount';
  }

  @override
  String get loanCategoryCredit => 'Prestito';

  @override
  String get loanSchemeAnnuityHint => 'Rate mensili uguali';

  @override
  String get loanSchemeDifferentiatedHint => 'Le rate diminuiscono ogni mese';

  @override
  String get loanSectionMain => 'Base';

  @override
  String get loanSectionTerms => 'Condizioni';

  @override
  String get loanSectionSchedule => 'Piano e portafoglio';

  @override
  String get loanNotSet => 'Non impostato';

  @override
  String loanPaymentDayValue(int day) {
    return 'Giorno $day';
  }

  @override
  String get loanTotalInterest => 'Interessi totali';

  @override
  String get shoppingNoWallet => 'Senza portafoglio';

  @override
  String get loanFullPrincipal => 'Tutto il capitale';

  @override
  String get loanBalanceAfterPayment => 'Saldo dopo il pagamento';

  @override
  String get clearAmount => 'Cancella importo';

  @override
  String get shopProduce => 'Frutta e verdura';

  @override
  String get shopDairy => 'Latticini';

  @override
  String get shopMeat => 'Carne e pesce';

  @override
  String get shopDrinks => 'Bevande';

  @override
  String get shopPantry => 'Dispensa';

  @override
  String get shopHousehold => 'Casa';

  @override
  String get shopOther => 'Altro';

  @override
  String get shopAdd => 'Aggiungi';

  @override
  String get shopMilk => 'Latte';

  @override
  String get shopBread => 'Pane';

  @override
  String get shopEggs => 'Uova';

  @override
  String get shopRice => 'Riso';

  @override
  String get shopPasta => 'Pasta';

  @override
  String get shopOil => 'Olio';

  @override
  String get shopSoap => 'Sapone';

  @override
  String get shopDetergent => 'Detersivo';

  @override
  String get shopBags => 'Sacchi della spazzatura';

  @override
  String get shopWater => 'Acqua';

  @override
  String get shopSnacks => 'Snack';

  @override
  String get shopWipes => 'Salviette';

  @override
  String get undoDeleted => 'Eliminato';

  @override
  String get undoArchived => 'Archiviato';

  @override
  String get undoRestored => 'Ripristinato';

  @override
  String get shopBulk => 'Aggiungi più articoli';

  @override
  String get shopLiteral => 'Mantieni i nomi';

  @override
  String get shopMerge => 'Aumenta quantità';

  @override
  String get shopMissing => 'Senza prezzo';

  @override
  String get shopPlan => 'Piano';

  @override
  String get shopForecast => 'Scostamento';

  @override
  String get shopActual => 'Prezzo unitario effettivo';

  @override
  String get shopMode => 'Modalità spesa';

  @override
  String get shopFinish => 'Termina la spesa';

  @override
  String get shopMove => 'Sposta i prodotti rimasti in una nuova lista';

  @override
  String get shopTemplate => 'Modello';

  @override
  String get shopRefresh => 'Aggiorna prezzi';

  @override
  String get shopHistory => 'Storico prezzi';

  @override
  String get shopPin => 'Preferito';

  @override
  String get shopClear => 'Cancella suggerimenti e preferiti';

  @override
  String get shopBarcode => 'Codice a barre';

  @override
  String get shopReceipt => 'Scontrino';

  @override
  String get shopScanError => 'Foto illeggibile';

  @override
  String get shopManual => 'Manuale';

  @override
  String get shopRecent => 'Recenti';

  @override
  String get shopFrequent => 'Frequenti';

  @override
  String get periodLastYear => 'L\'anno scorso';

  @override
  String get profileCurrencyAndRates => 'Valuta e tassi';

  @override
  String get profileSecurity => 'Sicurezza';

  @override
  String get shopCamera => 'Fotocamera';

  @override
  String get shopGallery => 'File';

  @override
  String get planFree => 'Disponibile questo mese';

  @override
  String get planDaily => 'Al giorno';

  @override
  String get planGoals => 'Obiettivi di risparmio';

  @override
  String get planTarget => 'Importo obiettivo';

  @override
  String get planDeposit => 'Accantona';

  @override
  String get planRelease => 'Sblocca';

  @override
  String get planDue => 'Scadenza';

  @override
  String get planNote =>
      'Stima per questo conto senza entrate future. Verifica duplicati tra spese ricorrenti e prestiti nella stessa valuta.';

  @override
  String get planRemove => 'Eliminare l’obiettivo e liberare i risparmi?';

  @override
  String get planPin => 'Fissa modello';

  @override
  String get planUnpin => 'Rimuovi dai preferiti';

  @override
  String get planChange => 'Variazione sul periodo precedente';

  @override
  String get planLargest => 'Variazione maggiore';

  @override
  String get planLeft => 'Residuo';

  @override
  String get uxMore => 'Altro';

  @override
  String get uxNav => 'Barra inferiore';

  @override
  String get uxHow => 'Come si calcola?';

  @override
  String get uxShort => 'Mancano';

  @override
  String get uxOver => 'Eccedenza';

  @override
  String get uxCreate => 'Crea obiettivo';

  @override
  String get uxLimit => 'Importo disponibile';

  @override
  String get uxExtra => 'Supera il saldo disponibile. Continuare?';

  @override
  String get uxAgain => 'Salva e aggiungi';

  @override
  String get uxDraft => 'Ripristinare la bozza?';

  @override
  String get uxOpening => 'Saldo iniziale';

  @override
  String get uxSkip => 'Salta';

  @override
  String get uxBackup => 'Ultimo backup';

  @override
  String get uxLargest => 'Spesa maggiore';

  @override
  String get uxHint =>
      'Tieni premuto + per le scorciatoie. Scorri a destra per ripetere.';

  @override
  String get uxAfter => 'Dopo l’acquisto';

  @override
  String get uxTrack => 'Cosa vuoi monitorare?';

  @override
  String get uxFail => 'Salvataggio non riuscito. Riprova.';

  @override
  String get uxFinish => 'Obiettivo raggiunto!';

  @override
  String get uxNew => 'Novità del periodo';

  @override
  String get uxGoalsEmpty =>
      'Crea un obiettivo e metti da parte denaro senza cambiare il saldo.';

  @override
  String get uxChart => 'Cambia grafico';

  @override
  String get uxSaved => 'Operazione salvata';

  @override
  String get uxRise => 'Spese aumentate di';

  @override
  String get uxFall => 'Spese diminuite di';

  @override
  String get uxNoBackup => 'Nessun backup';

  @override
  String get walletCurrencyLocked =>
      'Il portafoglio contiene dati. Per usare un’altra valuta, crea un portafoglio e trasferisci il denaro.';

  @override
  String get monthPlanTitle => 'Piano mensile';

  @override
  String get missedTransactions => 'Operazioni saltate';

  @override
  String get hideKeypad => 'Nascondi tastiera';
}
