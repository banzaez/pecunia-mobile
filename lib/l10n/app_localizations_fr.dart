// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get betweenWallets => 'Virement interne';

  @override
  String get shoppingAfterAll => 'Après les achats';

  @override
  String get loanUsed => 'Utilisé';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get bottomSheetClose => 'Fermer';

  @override
  String get light => 'Clair';

  @override
  String get dark => 'Sombre';

  @override
  String get homeButtonIncome => 'Revenu';

  @override
  String get homeButtonExpense => 'Dépense';

  @override
  String get profileTitle => 'Paramètres';

  @override
  String get profileTheme => 'Thème';

  @override
  String get profileMainCurrency => 'Devise principale';

  @override
  String get profileSupport => 'Support';

  @override
  String get profileEdit => 'Modifier';

  @override
  String get settingWalletTitleAdd => 'Créer un portefeuille';

  @override
  String get settingWalletTitleUpdate => 'Paramètres du portefeuille actuel';

  @override
  String get settingWalletName => 'Nom*';

  @override
  String get settingWalletDescription => 'Note';

  @override
  String get settingWalletCurrency => 'Devise*';

  @override
  String get settingWalletShowBalance =>
      'Afficher le solde sur l\'écran principal';

  @override
  String get settingWalletIsRoundUp => 'Arrondir les montants';

  @override
  String get settingWalletButtonAdd => 'Ajouter un portefeuille';

  @override
  String get settingWalletButtonSave => 'Enregistrer';

  @override
  String get settingWalletErrorName => 'Entrez un nom';

  @override
  String get settingWalletErrorCurrency => 'Sélectionnez une devise';

  @override
  String get walletItemName => 'nom';

  @override
  String get walletItemDescription => 'note';

  @override
  String get currentWalletBottomTitle => 'Vos portefeuilles';

  @override
  String get tranItemToday => 'aujourd\'hui';

  @override
  String get tranItemYesterday => 'hier';

  @override
  String get tranItemIncome => 'revenus de';

  @override
  String get tranItemExpense => 'dépenses pour';

  @override
  String get tranItemErrorAmount => 'Entrez le montant';

  @override
  String get tranItemErrorCategory => 'Entrez la catégorie';

  @override
  String get dialogDeleteTitle => 'Confirmer';

  @override
  String get dialogDeleteContent =>
      'Êtes-vous sûr de vouloir supprimer cet élément ?';

  @override
  String get dialogDeleteDelete => 'Supprimer';

  @override
  String get dialogDeleteCancel => 'Annuler';

  @override
  String get analyticsTitle => 'Analyse';

  @override
  String get analyticsCategoryItemCount => 'transactions';

  @override
  String analyticsCategoryPeriod(String period) {
    return '$period';
  }

  @override
  String analyticsCategoryEmpty(String period) {
    return 'Aucune analyse pour la période $period';
  }

  @override
  String get analyticsCategoryEmptyDesc =>
      'Ajoutez des transactions ou sélectionnez une autre période pour afficher des graphiques détaillés.';

  @override
  String get analyticsIncome => 'Revenus';

  @override
  String get analyticsExpenses => 'Dépenses';

  @override
  String get analyticsTotal => 'Total';

  @override
  String get analyticsTurnover => 'Total des flux';

  @override
  String get analyticsTotalPeriod => 'Total cumulé';

  @override
  String get walletFieldEmpty => 'Choisissez un portefeuille';

  @override
  String get transferTitle => 'Transfert entre portefeuilles';

  @override
  String get transferAmount => 'Montant';

  @override
  String get transferExchangeRate => 'Taux de change';

  @override
  String get transferTotal => 'Total';

  @override
  String get transferDone => 'Terminé';

  @override
  String get transferErrorWallet => 'Sélectionnez des portefeuilles différents';

  @override
  String transferDescription(String from, String to, String rate) {
    return 'transfert de $from à $to, taux de change $rate';
  }

  @override
  String get from => 'De';

  @override
  String get to => 'À';

  @override
  String get rfcSalary => 'Salaire';

  @override
  String get rfcBonuses => 'Primes';

  @override
  String get rfcGifts => 'Cadeaux';

  @override
  String get rfcSales => 'Ventes';

  @override
  String get rfcInvestments => 'Investissements';

  @override
  String get rfcRent => 'Loyer';

  @override
  String get rfcFreelance => 'Freelance';

  @override
  String get rfcDividends => 'Dividendes';

  @override
  String get rfcTaxRefunds => 'Remboursements d\'impôts';

  @override
  String get rfcCashback => 'Cashback';

  @override
  String get rfcOtherIncome => 'Autres revenus';

  @override
  String get rfcFoodAndDrinks => 'Nourriture et boissons';

  @override
  String get rfcGroceries => 'Épicerie';

  @override
  String get rfcRestaurantsAndCafes => 'Restaurants et cafés';

  @override
  String get rfcTransport => 'Transport';

  @override
  String get rfcPublicTransport => 'Transport public';

  @override
  String get rfcPrivateTransport => 'Transport privé';

  @override
  String get rfcFuel => 'Carburant';

  @override
  String get rfcParking => 'Stationnement';

  @override
  String get rfcHousing => 'Logement';

  @override
  String get rfcRentExpenses => 'Loyer';

  @override
  String get rfcMortgage => 'Hypothèque';

  @override
  String get rfcUtilities => 'Services publics';

  @override
  String get rfcRepairsAndMaintenance => 'Réparations et entretien';

  @override
  String get rfcClothingAndFootwear => 'Vêtements et chaussures';

  @override
  String get rfcHealth => 'Santé';

  @override
  String get rfcMedicine => 'Médicaments';

  @override
  String get rfcInsurance => 'Assurance';

  @override
  String get rfcDoctorVisits => 'Visites chez le médecin';

  @override
  String get rfcEntertainment => 'Divertissement';

  @override
  String get rfcMoviesAndTheater => 'Films et théâtre';

  @override
  String get rfcTravelAndVacations => 'Voyages et vacances';

  @override
  String get rfcHobbies => 'Loisirs';

  @override
  String get rfcSportsAndFitness => 'Sport et fitness';

  @override
  String get rfcGymMemberships => 'Abonnements à la salle de sport';

  @override
  String get rfcSportsEvents => 'Événements sportifs';

  @override
  String get rfcEducation => 'Éducation';

  @override
  String get rfcCoursesAndTraining => 'Cours et formations';

  @override
  String get rfcLearningMaterials => 'Supports d\'apprentissage';

  @override
  String get rfcLoansAndDebts => 'Prêts et dettes';

  @override
  String get rfcLoanPayments => 'Remboursements de prêts';

  @override
  String get rfcLoanInterest => 'Intérêts sur les prêts';

  @override
  String get rfcPets => 'Animaux de compagnie';

  @override
  String get rfcFoodAndCare => 'Nourriture et soins';

  @override
  String get rfcVeterinary => 'Vétérinaire';

  @override
  String get rfcGiftsAndCharity => 'Cadeaux et charité';

  @override
  String get rfcInternetAndCommunication => 'Internet et communication';

  @override
  String get rfcPersonalExpenses => 'Dépenses personnelles';

  @override
  String get rfcInvestmentsExpenses => 'Investissements';

  @override
  String get rfcOtherExpenses => 'Autres dépenses';

  @override
  String get rfcTransfer => 'Transfert';

  @override
  String get rfcAuto => 'Auto';

  @override
  String get rfcAutoFuel => 'Carburant';

  @override
  String get rfcAutoMaintenance => 'Entretien';

  @override
  String get rfcAutoInsurance => 'Assurance';

  @override
  String get rfcAutoRepairs => 'Réparations';

  @override
  String get rfcAutoParking => 'Stationnement';

  @override
  String get rfcAutoCarTolls => 'Péages';

  @override
  String get rfcAutoCarWash => 'Lavage auto';

  @override
  String get rfcAutoTires => 'Pneus';

  @override
  String get rfcAutoRegistration => 'Immatriculation';

  @override
  String get settingTranTitle => 'Édition';

  @override
  String get settingTranTitleNew => 'Nouvelle transaction';

  @override
  String get settingTranSave => 'Enregistrer';

  @override
  String get settingTranIncome => 'Revenu';

  @override
  String get settingTranExpenses => 'Dépense';

  @override
  String get settingTranDescription => 'Note';

  @override
  String get totalSum => 'Solde actuel';

  @override
  String get incomesSum => 'Revenus';

  @override
  String get expensesSum => 'Dépenses';

  @override
  String get backupTitle => 'Archivage et récupération';

  @override
  String get backupButton => 'Archivage et récupération';

  @override
  String get backupFilename => 'Nom du fichier';

  @override
  String get backupSize => 'Taille';

  @override
  String get backupArchiving => 'Créer une sauvegarde';

  @override
  String get backupRecovery => 'Restaurer depuis une sauvegarde';

  @override
  String get walletsTitle => 'Mes portefeuilles';

  @override
  String get walletsButton => 'Mes portefeuilles';

  @override
  String get transactionsTitle => 'Transactions';

  @override
  String get error => 'Erreur';

  @override
  String get success => 'Succès';

  @override
  String get backupSavedSuccess => 'Sauvegarde réussie';

  @override
  String get backupRestoredSuccess => 'Données restaurées avec succès';

  @override
  String get backupCancelled => 'Enregistrement de la sauvegarde annulé';

  @override
  String get backupErrorMsg =>
      'Le fichier sélectionné n\'est pas une sauvegarde Pecunia valide';

  @override
  String get backupRestoreConfirmTitle => 'Restaurer les données ?';

  @override
  String get backupRestoreConfirmContent =>
      'Les données actuelles seront entièrement remplacées par la sauvegarde sélectionnée. Cette action est irréversible.';

  @override
  String get appLockTitle => 'Application verrouillée';

  @override
  String get appLockSubtitle => 'Déverrouillez pour ouvrir vos finances';

  @override
  String get appLockPinLabel => 'PIN';

  @override
  String get appLockPinError => 'PIN incorrect';

  @override
  String get appLockUnlock => 'Déverrouiller';

  @override
  String get appLockUseBiometric => 'Utiliser la biométrie';

  @override
  String get appLockBiometricReason => 'Déverrouiller Pecunia';

  @override
  String get appLockEnable => 'Verrouillage de l\'app';

  @override
  String get appLockSetPinTitle => 'Définir le PIN';

  @override
  String get appLockSetPinContent => 'Choisissez un PIN d\'au moins 4 chiffres';

  @override
  String get appLockSavePin => 'Enregistrer le PIN';

  @override
  String get appLockBiometricEnable => 'Déverrouiller par biométrie';

  @override
  String get appLockChangePin => 'Modifier le PIN';

  @override
  String get appLockChangePinTitle => 'Modifier le PIN';

  @override
  String get appLockBiometricError =>
      'Échec de l\'authentification biométrique';

  @override
  String get labelSubcategory => 'Sous-catégorie';

  @override
  String get startupErrorTitle => 'Échec du démarrage de l\'application';

  @override
  String get startupErrorRetry => 'Réessayer';

  @override
  String get dataLoadError => 'Échec du chargement des données';

  @override
  String get routeErrorTitle => 'Page introuvable';

  @override
  String get routeErrorHome => 'Accueil';

  @override
  String get walletDeleteLastError =>
      'Impossible de supprimer le dernier portefeuille';

  @override
  String get monthlySummary => 'Résumé mensuel';

  @override
  String get searchPlaceholder =>
      'Recherche par description, catégorie ou montant...';

  @override
  String get emptySearchTitle => 'Aucun résultat trouvé';

  @override
  String get emptySearchDesc =>
      'Essayez de modifier votre recherche ou de réinitialiser les filtres.';

  @override
  String get emptyTransactionsTitle => 'Aucune transaction';

  @override
  String get emptyTransactionsDesc =>
      'Aucune opération trouvée dans cette catégorie pour la période sélectionnée.';

  @override
  String get totalForPeriod => 'Total pour la période';

  @override
  String get dateToday => 'Aujourd\'hui';

  @override
  String get dateTomorrow => 'Demain';

  @override
  String get timeLabel => 'Heure';

  @override
  String get dateYesterday => 'Hier';

  @override
  String get emptyHistoryTitle => 'L\'historique est vide';

  @override
  String get emptyHistoryDesc =>
      'Vos transactions récentes pour ce portefeuille apparaîtront ici.';

  @override
  String get profileDonate => 'Soutenir le projet';

  @override
  String get donateTitle => 'Soutenir le projet';

  @override
  String get donateThanks => 'Merci d\'utiliser Pecunia !';

  @override
  String get donateDescription =>
      'Si vous aimez l\'application, vous pouvez soutenir l\'auteur par un don ou écrire vos commentaires et suggestions par email.';

  @override
  String get donateContactAuthor => 'Contacter l\'auteur';

  @override
  String get donateCrypto => 'Faire un don en crypto';

  @override
  String get donateCopied => 'Adresse copiée dans le presse-papiers';

  @override
  String get categoriesTitle => 'Catégories';

  @override
  String get categoriesButton => 'Catégories';

  @override
  String get categoriesCustomSection => 'Catégories personnalisées';

  @override
  String get categoriesBuiltInSection => 'Catégories intégrées';

  @override
  String get categoriesAdd => 'Nouvelle catégorie';

  @override
  String get categoriesAddSubcategory => 'Nouvelle sous-catégorie';

  @override
  String get categoriesEdit => 'Modifier la catégorie';

  @override
  String get categoriesEditSubcategory => 'Modifier la sous-catégorie';

  @override
  String get categoriesNameHint => 'Nom de la catégorie';

  @override
  String get categoriesNameEmptyError => 'Saisissez le nom de la catégorie';

  @override
  String get categoriesIconLabel => 'Icône';

  @override
  String get categoriesArchive => 'Archiver';

  @override
  String get categoriesRestore => 'Restaurer';

  @override
  String get categoriesArchivedBadge => 'Archivée';

  @override
  String get categoriesShowArchived => 'Afficher les archivées';

  @override
  String get categoriesEmptyCustom =>
      'Aucune catégorie personnalisée pour le moment';

  @override
  String get homeButtonTransfer => 'Transfert';

  @override
  String get profileLanguage => 'Langue';

  @override
  String get profileAppearance => 'Apparence';

  @override
  String get profileManagement => 'Gestion';

  @override
  String get profileAbout => 'À propos';

  @override
  String get themeSystem => 'Système';

  @override
  String get analyticsPeriodYear => 'Année';

  @override
  String get analyticsPeriodMonth => 'Mois';

  @override
  String get analyticsPeriodDay => 'Jour';

  @override
  String get analyticsPrevPeriod => 'Période précédente';

  @override
  String get analyticsNextPeriod => 'Période suivante';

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
      'Au moins deux portefeuilles sont requis pour un transfert';

  @override
  String get swapWallets => 'Inverser les portefeuilles';

  @override
  String get transferRateDirection => 'Inverser le sens du taux';

  @override
  String get backupDescription =>
      'Enregistrez une sauvegarde de la base de données ou restaurez vos données depuis un fichier .db.';

  @override
  String get backupRestoreConfirmAction => 'Restaurer';

  @override
  String get balanceHidden => 'Masqué';

  @override
  String get categoryHide => 'Masquer la catégorie';

  @override
  String get categoryShow => 'Afficher la catégorie';

  @override
  String get walletEdit => 'Modifier le portefeuille';

  @override
  String get searchClear => 'Effacer la recherche';

  @override
  String get navHome => 'Accueil';

  @override
  String get periodThisMonth => 'Ce mois';

  @override
  String get periodLastMonth => 'Mois dernier';

  @override
  String get periodCustom => 'Perso';

  @override
  String get categoryAddShort => 'Ajouter';

  @override
  String get transactionDeleted => 'Transaction supprimée';

  @override
  String get undoAction => 'Annuler';

  @override
  String analyticsVsPrevious(String delta) {
    return '$delta vs préc.';
  }

  @override
  String get analyticsAllWallets => 'Tous les portefeuilles';

  @override
  String budgetDialogTitle(String category) {
    return 'Limite mensuelle : $category';
  }

  @override
  String get budgetMonthlyLimit => 'Limite mensuelle';

  @override
  String get budgetClear => 'Supprimer';

  @override
  String get backupWrongPassword => 'Mot de passe de sauvegarde incorrect';

  @override
  String get backupPasswordCreateTitle => 'Protéger la sauvegarde';

  @override
  String get backupPasswordCreateHint =>
      'Saisissez un mot de passe. Il sera nécessaire pour restaurer cette sauvegarde sur un autre appareil ou après réinstallation.';

  @override
  String get backupPasswordRestoreTitle => 'Mot de passe de la sauvegarde';

  @override
  String get backupPasswordRestoreHint =>
      'Saisissez le mot de passe utilisé lors de la création de cette sauvegarde.';

  @override
  String get backupPasswordLabel => 'Mot de passe';

  @override
  String get backupPasswordConfirmLabel => 'Confirmer le mot de passe';

  @override
  String get backupPasswordEmptyError => 'Saisissez un mot de passe';

  @override
  String get backupPasswordMismatchError =>
      'Les mots de passe ne correspondent pas';

  @override
  String get backupPasswordSubmit => 'Continuer';

  @override
  String get tranRepeatLabel => 'Répéter';

  @override
  String get tranRepeatNone => 'Ne pas répéter';

  @override
  String get tranRepeatWeekly => 'Hebdomadaire';

  @override
  String get tranRepeatMonthly => 'Mensuel';

  @override
  String budgetWarningAlert(String category, int percent) {
    return 'Budget $category atteint à $percent%';
  }

  @override
  String budgetExceededAlert(String category, int percent) {
    return 'Budget $category dépassé ($percent%)';
  }

  @override
  String get backupExportCsv => 'Exporter en CSV';

  @override
  String get recurringTitle => 'Transactions récurrentes';

  @override
  String get recurringEmptyTitle => 'Aucune transaction récurrente';

  @override
  String get recurringEmptySubtitle =>
      'Ajoutez un calendrier pour abonnements, loyer ou salaire';

  @override
  String get recurringAdd => 'Nouvelle règle récurrente';

  @override
  String get recurringEdit => 'Modifier la règle';

  @override
  String get recurringPause => 'Pause';

  @override
  String get recurringResume => 'Reprendre';

  @override
  String get recurringPaused => 'En pause';

  @override
  String recurringNextRun(String date) {
    return 'Suivante : $date';
  }

  @override
  String get currencyRatesTitle => 'Taux de change';

  @override
  String get currencyRatesSubtitle =>
      'Utilisés pour convertir les soldes dans votre devise principale';

  @override
  String currencyRatesBaseInfo(String currency) {
    return 'Devise de base : $currency';
  }

  @override
  String get currencyRatesActiveSection => 'Devises des portefeuilles';

  @override
  String get currencyRatesOtherSection => 'Autres devises';

  @override
  String get currencyRatesCustomBadge => 'Personnalisé';

  @override
  String currencyRatesEditTitle(String from, String to) {
    return 'Taux $from vers $to';
  }

  @override
  String get currencyRatesUseDefault => 'Par défaut';

  @override
  String get currencyRatesResetAll => 'Tout réinitialiser';

  @override
  String get currencyRatesResetConfirm =>
      'Réinitialiser tous les taux de change personnalisés ?';

  @override
  String get currencyRatesAdd => 'Ajouter une devise';

  @override
  String get backupImportCsv => 'Importer CSV';

  @override
  String get backupImportCsvAction => 'Importer';

  @override
  String get backupCsvEmpty => 'Aucune transaction valide trouvée dans le CSV';

  @override
  String backupCsvPreviewCount(int count) {
    return 'Transactions à importer : $count';
  }

  @override
  String backupCsvPreviewNewWallets(String wallets) {
    return 'Nouveaux portefeuilles à créer : $wallets';
  }

  @override
  String backupCsvPreviewSkipped(int count) {
    return 'Lignes ignorées : $count';
  }

  @override
  String backupCsvImported(int count) {
    return '$count transactions importées';
  }

  @override
  String get walletLabel => 'Portefeuille';

  @override
  String get currencyRatesSourceSection => 'Source des taux';

  @override
  String get currencyRatesSourceFawaz => 'Fawaz Ahmed API';

  @override
  String get currencyRatesSourceFawazDesc =>
      'jsDelivr CDN · 150+ devises, quotidien';

  @override
  String get currencyRatesSourceExchangeRate => 'ExchangeRate-API';

  @override
  String get currencyRatesSourceExchangeRateDesc =>
      'Open Access · 150+ devises, quotidien';

  @override
  String get currencyRatesSourceManual => 'Manuel (hors ligne)';

  @override
  String get currencyRatesSourceManualDesc =>
      'Sans réseau, taux intégrés et personnalisés';

  @override
  String get currencyRatesUpdating => 'Mise à jour des taux...';

  @override
  String currencyRatesUpdatedAt(String date) {
    return 'Mis à jour : $date';
  }

  @override
  String get currencyRatesNeverUpdated => 'Pas encore mis à jour';

  @override
  String get currencyRatesOfflineHint => 'Mise à jour auto désactivée';

  @override
  String get currencyRatesUpdateNow => 'Mettre à jour';

  @override
  String get currencyRatesRetry => 'Réessayer';

  @override
  String get currencyRatesUpdateError =>
      'Impossible de mettre à jour. Cache utilisé.';

  @override
  String currencyRatesFallbackNotice(String source) {
    return 'Mis à jour via source de secours ($source)';
  }

  @override
  String get currencyRatesApiBadge => 'API';

  @override
  String get currencyRatesAttribution => 'Taux par ExchangeRate-API';

  @override
  String currencyRatesMarketHint(String from, String rate, String to) {
    return 'Taux du marché : 1 $from = $rate $to';
  }

  @override
  String transferDescriptionSameCurrency(String from, String to) {
    return 'transfert de $from vers $to';
  }

  @override
  String get currencyRatesUpdateErrorNoCache =>
      'Impossible de mettre à jour les taux. Taux intégrés utilisés.';

  @override
  String get currencyRatesInvalidError => 'Entrez un taux positif valide';

  @override
  String get currencyRatesNoRateBadge => 'Sans taux';

  @override
  String currencyRatesDefaultHint(String from, String rate, String to) {
    return 'Taux intégré : 1 $from = $rate $to';
  }

  @override
  String get resetFilters => 'Réinitialiser les filtres';

  @override
  String get appLockDelay => 'Verrouillage automatique';

  @override
  String get appLockDelayImmediate => 'Immédiatement';

  @override
  String appLockDelaySeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String appLockDelayMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get walletEditTooltip => 'Modifier le portefeuille';

  @override
  String get dateRangeLast7Days => '7 derniers jours';

  @override
  String get dateRangeLast30Days => '30 derniers jours';

  @override
  String get dateRangeThisYear => 'Cette année';

  @override
  String get datePickerSelectRange => 'Choisir une période';

  @override
  String get datePickerSelectDate => 'Choisir une date';

  @override
  String get datePickerApply => 'Appliquer';

  @override
  String get listsTitle => 'Listes';

  @override
  String get shoppingListsTitle => 'Listes de courses';

  @override
  String get listsPlaceholderSubtitle =>
      'Les listes de courses apparaîtront bientôt ici.';

  @override
  String get shoppingListsActiveTab => 'Actives';

  @override
  String get shoppingListsArchiveTab => 'Archives';

  @override
  String get shoppingListsEmptyTitle => 'Aucune liste de courses';

  @override
  String get shoppingListsEmptySubtitle =>
      'Créez une liste pour cocher vos achats, suivre un budget et la convertir en dépense.';

  @override
  String get shoppingListsArchiveEmptyTitle => 'Les archives sont vides';

  @override
  String get shoppingListsArchiveEmptySubtitle =>
      'Les listes archivées apparaîtront ici.';

  @override
  String get shoppingListCreateTitle => 'Nouvelle liste';

  @override
  String get shoppingListEditTitle => 'Modifier la liste';

  @override
  String get shoppingListNameLabel => 'Nom de la liste';

  @override
  String get shoppingListNameHint => 'ex. Courses';

  @override
  String get shoppingListTitleRequired => 'Saisissez un nom de liste';

  @override
  String get shoppingListLimitLabel => 'Plafond';

  @override
  String get shoppingListLimitHint => 'Optionnel';

  @override
  String get shoppingListWalletLabel => 'Portefeuille';

  @override
  String shoppingListBoughtProgress(Object checked, Object total) {
    return '$checked sur $total achetés';
  }

  @override
  String get shoppingListEditAction => 'Modifier';

  @override
  String get shoppingListArchiveAction => 'Archiver';

  @override
  String get shoppingListRestoreAction => 'Restaurer';

  @override
  String get shoppingListLinkedBadge => 'Dans les dépenses';

  @override
  String shoppingProjectedOverage(Object amount) {
    return 'Dépassement prévu de $amount';
  }

  @override
  String shoppingListLimitExceededShort(Object amount) {
    return 'Dépassement $amount';
  }

  @override
  String shoppingListLimitWarningShort(Object percent) {
    return '$percent% du plafond';
  }

  @override
  String get shoppingListArchivedToast => 'Liste archivée';

  @override
  String get shoppingListRestoredToast => 'Liste restaurée';

  @override
  String get shoppingListUndoAction => 'Annuler';

  @override
  String get shoppingListNotFound => 'Liste de courses introuvable';

  @override
  String get shoppingListCheckedTotalLabel => 'Acheté';

  @override
  String get shoppingListPlannedTotalLabel => 'Total';

  @override
  String get shoppingListAddLimitButton => 'Définir un plafond';

  @override
  String shoppingListTotalPlannedValue(Object amount) {
    return 'Total de la liste : $amount';
  }

  @override
  String shoppingListLimitExceededBanner(Object amount) {
    return 'Plafond dépassé de $amount';
  }

  @override
  String shoppingListLimitWarningBanner(Object percent, Object remaining) {
    return '$percent% du plafond utilisé · $remaining restant';
  }

  @override
  String shoppingListLimitRemainingText(Object amount) {
    return 'Restant : $amount';
  }

  @override
  String get shoppingListTransferToExpense => 'Convertir en dépense';

  @override
  String shoppingListTransferWithAmount(Object amount) {
    return 'Convertir en dépense · $amount';
  }

  @override
  String get shoppingListTransferredPrompt => 'Dépense enregistrée et liée';

  @override
  String get shoppingListLinkedExpenseTitle => 'Liée à une dépense';

  @override
  String get shoppingListSyncAmountAction => 'Mettre à jour le montant';

  @override
  String get shoppingListLinkedAmountUpdated =>
      'Montant de la dépense mis à jour';

  @override
  String get shoppingListUnlinkAction => 'Dissocier';

  @override
  String get shoppingListLinkExistingAction => 'Lier une dépense existante';

  @override
  String get shoppingListNoExpensesToLink =>
      'Aucune dépense récente dans ce portefeuille';

  @override
  String get shoppingListEmptyItemsTitle => 'La liste est vide';

  @override
  String get shoppingListEmptyItemsSubtitle =>
      'Ajoutez des articles ci-dessous — le prix est facultatif.';

  @override
  String shoppingListCheckedSection(Object count) {
    return 'Achetés ($count)';
  }

  @override
  String get shoppingItemAddHint => 'Ajouter un article...';

  @override
  String get shoppingItemPriceHint => 'Prix';

  @override
  String get shoppingItemEditTitle => 'Modifier l\'article';

  @override
  String get shoppingItemNameLabel => 'Nom de l\'article';

  @override
  String get shoppingItemNameRequired => 'Saisissez un nom d\'article';

  @override
  String get shoppingItemPriceLabel => 'Prix unitaire';

  @override
  String get shoppingListDuplicateAction => 'Dupliquer';

  @override
  String get shoppingListDuplicatedToast => 'Liste dupliquée';

  @override
  String get shoppingListUncheckAllAction => 'Tout décocher';

  @override
  String get shoppingListClearCheckedAction => 'Supprimer les achetés';

  @override
  String get shoppingListArchivedBanner => 'Liste archivée — lecture seule';

  @override
  String get shoppingItemDeletedToast => 'Article supprimé';

  @override
  String get shoppingItemInvalidNumber => 'Saisissez un nombre valide';

  @override
  String get shoppingItemQuantityLabel => 'Qté';

  @override
  String shoppingItemLineTotal(Object amount) {
    return 'Total : $amount';
  }

  @override
  String get shoppingListLimitReachedText => 'Plafond atteint';

  @override
  String get searchListsHint => 'Rechercher des listes...';

  @override
  String get searchLoansHint => 'Rechercher des prêts...';

  @override
  String get searchItemsHint => 'Rechercher des articles...';

  @override
  String get searchNothingFound => 'Aucun résultat';

  @override
  String shoppingListCopyTitle(String title) {
    return '$title (copie)';
  }

  @override
  String get shoppingListDeletedToast => 'Liste supprimée';

  @override
  String get shoppingListCheckedClearedToast => 'Articles cochés supprimés';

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
  String get shoppingUnitPack => 'paq';

  @override
  String get shoppingItemEditPriceHint => 'Modifier le prix';

  @override
  String get shoppingItemUnitLabel => 'Unité';

  @override
  String get shoppingListLinkSearchHint => 'Rechercher des dépenses...';

  @override
  String get shoppingItemReorderHint => 'Réordonner l\'article';

  @override
  String get loansTitle => 'Prêts';

  @override
  String get loansEmptyTitle => 'Aucun prêt pour le moment';

  @override
  String get loansEmptySubtitle =>
      'Suivez vos prêts immobiliers, auto, cartes de crédit et dettes personnelles avec échéanciers.';

  @override
  String get loansEmptyFiltered => 'Rien dans cette catégorie';

  @override
  String get loansTotalDebt => 'Dette totale';

  @override
  String loansActiveCount(int count) {
    return '$count actifs';
  }

  @override
  String get loanMonthlyPayment => 'Mensualité';

  @override
  String get loanOwedToMe => 'On me doit';

  @override
  String get loanIOwe => 'Je dois';

  @override
  String loanUpcomingPayment(String name) {
    return 'À venir : $name';
  }

  @override
  String get loanDueToday => 'Paiement dû aujourd\'hui';

  @override
  String loanDueInDays(int days) {
    return 'Échéance dans $days j.';
  }

  @override
  String get loanFilterAll => 'Tous';

  @override
  String get loanFilterCredits => 'Crédits';

  @override
  String get loanFilterCreditCards => 'Cartes';

  @override
  String get loanFilterDebts => 'Dettes';

  @override
  String get loanFilterClosed => 'Clôturés';

  @override
  String get loanFormNewTitle => 'Nouveau prêt';

  @override
  String get loanFormEditTitle => 'Modifier le prêt';

  @override
  String get loanTypeAnnuity => 'Annuité';

  @override
  String get loanTypeDifferentiated => 'Dégressif';

  @override
  String get loanTypeCreditCard => 'Carte de crédit';

  @override
  String get loanTypePersonalDebt => 'Dette personnelle';

  @override
  String get loanFieldName => 'Titre';

  @override
  String get loanFieldLender => 'Banque / Prêteur';

  @override
  String get loanFieldPerson => 'Personne';

  @override
  String get loanFieldPrincipal => 'Montant du prêt';

  @override
  String get loanFieldCreditLimit => 'Plafond de crédit';

  @override
  String get loanFieldRemaining => 'Reste à payer';

  @override
  String get loanFieldRate => 'Taux annuel';

  @override
  String get loanReviewTerm =>
      'Durée initiale inconnue. Vérifiez la durée auprès de votre banque après la suppression.';

  @override
  String get loanFieldTermMonths => 'Durée (mois)';

  @override
  String get loanFieldPaymentDay => 'Jour de paiement';

  @override
  String get loanFieldGraceEnd => 'Fin du délai de grâce';

  @override
  String get loanFieldGraceDays => 'Délai de grâce (jours)';

  @override
  String get loanFieldNotes => 'Notes';

  @override
  String get loanValidationName => 'Entrez un titre';

  @override
  String get loanValidationAmount => 'Entrez un montant valide';

  @override
  String get loanCreateAction => 'Ajouter un prêt';

  @override
  String get loanPayAction => 'Payer';

  @override
  String get loanAvailableCredit => 'Disponible';

  @override
  String get loanClosedBadge => 'Clôturé';

  @override
  String get loanArchiveAction => 'Marquer comme clôturé';

  @override
  String get loanRestoreAction => 'Rouvrir';

  @override
  String get loanPaidLabel => 'Payé';

  @override
  String get loanOverpaymentRemaining => 'Intérêts restants';

  @override
  String get loanNextPaymentDate => 'Prochain paiement';

  @override
  String get loanPaymentRegular => 'Régulier';

  @override
  String get loanPaymentEarly => 'Anticipé';

  @override
  String get loanPrincipalPart => 'Capital';

  @override
  String get loanInterestPart => 'Intérêts';

  @override
  String get loanStrategyReduceTerm => 'Réduire la durée';

  @override
  String get loanStrategyReducePayment => 'Réduire la mensualité';

  @override
  String get loanSavedInterest => 'Intérêts économisés';

  @override
  String get loanMonthsSaved => 'Mois économisés';

  @override
  String get loanNewMonthlyPayment => 'Nouvelle mensualité';

  @override
  String get loanCreateTransaction => 'Créer une transaction';

  @override
  String get loanScheduleTab => 'Échéancier';

  @override
  String get loanHistoryTab => 'Historique';

  @override
  String get loanNoSchedule => 'Aucune échéance prévue';

  @override
  String get loanNoPayments => 'Aucun paiement enregistré';

  @override
  String get loanSaveAction => 'Enregistrer';

  @override
  String get loanEditAction => 'Modifier';

  @override
  String get loanDeleteAction => 'Supprimer';

  @override
  String loanOverdueDays(int days) {
    return 'En retard de $days j.';
  }

  @override
  String get loanNotFound => 'Prêt introuvable';

  @override
  String get loanFieldStartDate => 'Date de début';

  @override
  String get loanValidationRemainingExceedsPrincipal =>
      'Le reste ne peut pas dépasser le capital';

  @override
  String get loanValidationTerm => 'Saisissez une durée de 1 à 600 mois';

  @override
  String get loanValidationRate => 'Saisissez un taux de 0 à 999 %';

  @override
  String get loanPaymentExceedsBalance =>
      'Le capital remboursé dépasse le solde dû';

  @override
  String get loanAddCard => 'Ajouter une carte';

  @override
  String get loanAddDebt => 'Ajouter une dette';

  @override
  String get loanDebtAmount => 'Montant de la dette';

  @override
  String get loanReceiveAction => 'Recevoir';

  @override
  String get transferFullBalance => 'Solde total';

  @override
  String get loanPaymentDate => 'Date du paiement';

  @override
  String loanWalletAmountHint(String amount) {
    return 'Portefeuille: $amount';
  }

  @override
  String get loanCategoryCredit => 'Prêt';

  @override
  String get loanSchemeAnnuityHint => 'Mensualités égales';

  @override
  String get loanSchemeDifferentiatedHint =>
      'Les mensualités diminuent chaque mois';

  @override
  String get loanSectionMain => 'Informations';

  @override
  String get loanSectionTerms => 'Conditions';

  @override
  String get loanSectionSchedule => 'Échéancier et portefeuille';

  @override
  String get loanNotSet => 'Non défini';

  @override
  String loanPaymentDayValue(int day) {
    return 'Le $day';
  }

  @override
  String get loanTotalInterest => 'Total des intérêts';

  @override
  String get shoppingNoWallet => 'Sans portefeuille';

  @override
  String get loanFullPrincipal => 'Tout le capital';

  @override
  String get loanBalanceAfterPayment => 'Solde après paiement';

  @override
  String get clearAmount => 'Effacer le montant';

  @override
  String get shopProduce => 'Fruits et légumes';

  @override
  String get shopDairy => 'Produits laitiers';

  @override
  String get shopMeat => 'Viande et poisson';

  @override
  String get shopDrinks => 'Boissons';

  @override
  String get shopPantry => 'Épicerie';

  @override
  String get shopHousehold => 'Maison';

  @override
  String get shopOther => 'Autres';

  @override
  String get shopAdd => 'Ajouter';

  @override
  String get shopMilk => 'Lait';

  @override
  String get shopBread => 'Pain';

  @override
  String get shopEggs => 'Œufs';

  @override
  String get shopRice => 'Riz';

  @override
  String get shopPasta => 'Pâtes';

  @override
  String get shopOil => 'Huile';

  @override
  String get shopSoap => 'Savon';

  @override
  String get shopDetergent => 'Lessive';

  @override
  String get shopBags => 'Sacs poubelle';

  @override
  String get shopWater => 'Eau';

  @override
  String get shopSnacks => 'En-cas';

  @override
  String get shopWipes => 'Lingettes';

  @override
  String get undoDeleted => 'Suppression effectuée';

  @override
  String get undoArchived => 'Archivage effectué';

  @override
  String get undoRestored => 'Restauration effectuée';

  @override
  String get shopBulk => 'Ajouter plusieurs articles';

  @override
  String get shopLiteral => 'Conserver les noms';

  @override
  String get shopMerge => 'Augmenter la quantité';

  @override
  String get shopMissing => 'Sans prix';

  @override
  String get shopPlan => 'Prévu';

  @override
  String get shopForecast => 'Écart prévu';

  @override
  String get shopActual => 'Prix unitaire réel';

  @override
  String get shopMode => 'Mode courses';

  @override
  String get shopFinish => 'Terminer les achats';

  @override
  String get shopMove => 'Déplacer le reste vers une nouvelle liste';

  @override
  String get shopTemplate => 'Modèle';

  @override
  String get shopRefresh => 'Actualiser les prix';

  @override
  String get shopHistory => 'Historique des prix';

  @override
  String get shopPin => 'Favori';

  @override
  String get shopClear => 'Effacer suggestions et favoris';

  @override
  String get shopBarcode => 'Code-barres';

  @override
  String get shopReceipt => 'Ticket de caisse';

  @override
  String get shopScanError => 'Photo illisible';

  @override
  String get shopManual => 'Manuel';

  @override
  String get shopRecent => 'Récents';

  @override
  String get shopFrequent => 'Fréquents';

  @override
  String get periodLastYear => 'L\'année dernière';

  @override
  String get profileCurrencyAndRates => 'Devise et taux';

  @override
  String get profileSecurity => 'Sécurité';

  @override
  String get shopCamera => 'Caméra';

  @override
  String get shopGallery => 'Fichier';

  @override
  String get planFree => 'Disponible ce mois-ci';

  @override
  String get planDaily => 'Par jour';

  @override
  String get planGoals => 'Objectifs d’épargne';

  @override
  String get planTarget => 'Montant cible';

  @override
  String get planDeposit => 'Mettre de côté';

  @override
  String get planRelease => 'Libérer';

  @override
  String get planDue => 'Date cible';

  @override
  String get planNote =>
      'Estimation pour ce compte sans revenus futurs. Vérifiez les doublons entre dépenses récurrentes et prêts dans la même devise.';

  @override
  String get planRemove => 'Supprimer cet objectif et libérer les fonds ?';

  @override
  String get planPin => 'Épingler le modèle';

  @override
  String get planUnpin => 'Désépingler le modèle';

  @override
  String get planChange => 'Écart avec la période précédente';

  @override
  String get planLargest => 'Plus grand écart';

  @override
  String get planLeft => 'Reste';

  @override
  String get uxMore => 'Plus';

  @override
  String get uxNav => 'Barre inférieure';

  @override
  String get uxHow => 'Comment est-ce calculé ?';

  @override
  String get uxShort => 'Manque';

  @override
  String get uxOver => 'Dépassement';

  @override
  String get uxCreate => 'Créer un objectif';

  @override
  String get uxLimit => 'Montant disponible';

  @override
  String get uxExtra => 'Le montant dépasse le solde disponible. Continuer ?';

  @override
  String get uxAgain => 'Enregistrer et ajouter';

  @override
  String get uxDraft => 'Restaurer le brouillon ?';

  @override
  String get uxOpening => 'Solde initial';

  @override
  String get uxSkip => 'Passer';

  @override
  String get uxBackup => 'Dernière sauvegarde';

  @override
  String get uxLargest => 'Dépense maximale';

  @override
  String get uxHint =>
      'Maintenez + pour les raccourcis. Balayez à droite pour répéter.';

  @override
  String get uxAfter => 'Après achat';

  @override
  String get uxTrack => 'Que souhaitez-vous suivre ?';

  @override
  String get uxFail => 'Échec de l’enregistrement. Réessayez.';

  @override
  String get uxFinish => 'Objectif atteint !';

  @override
  String get uxNew => 'Nouveau sur la période';

  @override
  String get uxGoalsEmpty =>
      'Créez un objectif et mettez de côté sans changer le solde du compte.';

  @override
  String get uxChart => 'Changer de graphique';

  @override
  String get uxSaved => 'Opération enregistrée';

  @override
  String get uxRise => 'Hausse des dépenses de';

  @override
  String get uxFall => 'Baisse des dépenses de';

  @override
  String get uxNoBackup => 'Aucune sauvegarde';

  @override
  String get walletCurrencyLocked =>
      'Ce portefeuille contient des données. Pour changer de devise, créez un portefeuille et transférez les fonds.';

  @override
  String get monthPlanTitle => 'Plan mensuel';

  @override
  String get missedTransactions => 'Opérations manquées';

  @override
  String get hideKeypad => 'Masquer le clavier';
}
