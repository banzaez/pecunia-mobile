// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get betweenWallets => 'Entre contas';

  @override
  String get shoppingAfterAll => 'Após as compras';

  @override
  String get loanUsed => 'Utilizado';

  @override
  String get yes => 'Sim';

  @override
  String get no => 'Não';

  @override
  String get bottomSheetClose => 'Fechar';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Escuro';

  @override
  String get homeButtonIncome => 'Receita';

  @override
  String get homeButtonExpense => 'Despesa';

  @override
  String get profileTitle => 'Configurações';

  @override
  String get profileTheme => 'Tema';

  @override
  String get profileMainCurrency => 'Moeda principal';

  @override
  String get profileSupport => 'Suporte';

  @override
  String get profileEdit => 'Editar';

  @override
  String get settingWalletTitleAdd => 'Criar carteira';

  @override
  String get settingWalletTitleUpdate => 'Configurações da carteira atual';

  @override
  String get settingWalletName => 'Nome*';

  @override
  String get settingWalletDescription => 'Descrição';

  @override
  String get settingWalletCurrency => 'Moeda*';

  @override
  String get settingWalletShowBalance => 'Mostrar saldo na tela inicial';

  @override
  String get settingWalletIsRoundUp => 'Arredondar valores para inteiros';

  @override
  String get settingWalletButtonAdd => 'Adicionar carteira';

  @override
  String get settingWalletButtonSave => 'Salvar';

  @override
  String get settingWalletErrorName => 'Digite o nome';

  @override
  String get settingWalletErrorCurrency => 'Selecione uma moeda';

  @override
  String get walletItemName => 'nome';

  @override
  String get walletItemDescription => 'descrição';

  @override
  String get currentWalletBottomTitle => 'Suas carteiras';

  @override
  String get tranItemToday => 'hoje';

  @override
  String get tranItemYesterday => 'ontem';

  @override
  String get tranItemIncome => 'receitas de';

  @override
  String get tranItemExpense => 'despesas com';

  @override
  String get tranItemErrorAmount => 'Digite o valor';

  @override
  String get tranItemErrorCategory => 'Digite a categoria';

  @override
  String get dialogDeleteTitle => 'Confirmar';

  @override
  String get dialogDeleteContent =>
      'Tem certeza de que deseja excluir este item?';

  @override
  String get dialogDeleteDelete => 'Excluir';

  @override
  String get dialogDeleteCancel => 'Cancelar';

  @override
  String get analyticsTitle => 'Análises';

  @override
  String get analyticsCategoryItemCount => 'transações';

  @override
  String analyticsCategoryPeriod(String period) {
    return '$period';
  }

  @override
  String analyticsCategoryEmpty(String period) {
    return 'Não há análises para o período $period';
  }

  @override
  String get analyticsCategoryEmptyDesc =>
      'Adicione transações ou selecione outro período para ver gráficos analíticos detalhados.';

  @override
  String get analyticsIncome => 'Receitas';

  @override
  String get analyticsExpenses => 'Despesas';

  @override
  String get analyticsTotal => 'Total';

  @override
  String get analyticsTurnover => 'Entradas e saídas';

  @override
  String get analyticsTotalPeriod => 'Total';

  @override
  String get walletFieldEmpty => 'Escolha uma carteira';

  @override
  String get transferTitle => 'Transferência entre carteiras';

  @override
  String get transferAmount => 'Valor';

  @override
  String get transferExchangeRate => 'Taxa de câmbio';

  @override
  String get transferTotal => 'Total';

  @override
  String get transferDone => 'Concluído';

  @override
  String get transferErrorWallet => 'Selecione carteiras diferentes';

  @override
  String transferDescription(String from, String to, String rate) {
    return 'transferência de $from para $to, taxa de câmbio $rate';
  }

  @override
  String get from => 'De';

  @override
  String get to => 'Para';

  @override
  String get rfcSalary => 'Salário';

  @override
  String get rfcBonuses => 'Bônus';

  @override
  String get rfcGifts => 'Presentes';

  @override
  String get rfcSales => 'Vendas';

  @override
  String get rfcInvestments => 'Investimentos';

  @override
  String get rfcRent => 'Aluguel';

  @override
  String get rfcFreelance => 'Freelance';

  @override
  String get rfcDividends => 'Dividendos';

  @override
  String get rfcTaxRefunds => 'Restituição de impostos';

  @override
  String get rfcCashback => 'Cashback';

  @override
  String get rfcOtherIncome => 'Outras receitas';

  @override
  String get rfcFoodAndDrinks => 'Comida e bebidas';

  @override
  String get rfcGroceries => 'Supermercado';

  @override
  String get rfcRestaurantsAndCafes => 'Restaurantes e cafés';

  @override
  String get rfcTransport => 'Transporte';

  @override
  String get rfcPublicTransport => 'Transporte público';

  @override
  String get rfcPrivateTransport => 'Transporte privado';

  @override
  String get rfcFuel => 'Combustível';

  @override
  String get rfcParking => 'Estacionamento';

  @override
  String get rfcHousing => 'Moradia';

  @override
  String get rfcRentExpenses => 'Aluguel';

  @override
  String get rfcMortgage => 'Hipoteca';

  @override
  String get rfcUtilities => 'Contas de consumo';

  @override
  String get rfcRepairsAndMaintenance => 'Reparos e manutenção';

  @override
  String get rfcClothingAndFootwear => 'Roupas e calçados';

  @override
  String get rfcHealth => 'Saúde';

  @override
  String get rfcMedicine => 'Medicamentos';

  @override
  String get rfcInsurance => 'Seguro';

  @override
  String get rfcDoctorVisits => 'Consultas médicas';

  @override
  String get rfcEntertainment => 'Entretenimento';

  @override
  String get rfcMoviesAndTheater => 'Filmes e teatro';

  @override
  String get rfcTravelAndVacations => 'Viagens e férias';

  @override
  String get rfcHobbies => 'Hobbies';

  @override
  String get rfcSportsAndFitness => 'Esportes e fitness';

  @override
  String get rfcGymMemberships => 'Academia';

  @override
  String get rfcSportsEvents => 'Eventos esportivos';

  @override
  String get rfcEducation => 'Educação';

  @override
  String get rfcCoursesAndTraining => 'Cursos e treinamentos';

  @override
  String get rfcLearningMaterials => 'Materiais de estudo';

  @override
  String get rfcLoansAndDebts => 'Empréstimos e dívidas';

  @override
  String get rfcLoanPayments => 'Pagamentos de empréstimos';

  @override
  String get rfcLoanInterest => 'Juros de empréstimos';

  @override
  String get rfcPets => 'Animais de estimação';

  @override
  String get rfcFoodAndCare => 'Alimentação e cuidados';

  @override
  String get rfcVeterinary => 'Veterinário';

  @override
  String get rfcGiftsAndCharity => 'Presentes e caridade';

  @override
  String get rfcInternetAndCommunication => 'Internet e comunicação';

  @override
  String get rfcPersonalExpenses => 'Despesas pessoais';

  @override
  String get rfcInvestmentsExpenses => 'Investimentos';

  @override
  String get rfcOtherExpenses => 'Outras despesas';

  @override
  String get rfcTransfer => 'Transferência';

  @override
  String get rfcAuto => 'Auto';

  @override
  String get rfcAutoFuel => 'Combustível';

  @override
  String get rfcAutoMaintenance => 'Manutenção';

  @override
  String get rfcAutoInsurance => 'Seguro';

  @override
  String get rfcAutoRepairs => 'Reparos';

  @override
  String get rfcAutoParking => 'Estacionamento';

  @override
  String get rfcAutoCarTolls => 'Pedágios';

  @override
  String get rfcAutoCarWash => 'Lavagem de carro';

  @override
  String get rfcAutoTires => 'Pneus';

  @override
  String get rfcAutoRegistration => 'Registro';

  @override
  String get settingTranTitle => 'Editar';

  @override
  String get settingTranTitleNew => 'Nova transação';

  @override
  String get settingTranSave => 'Salvar';

  @override
  String get settingTranIncome => 'Receita';

  @override
  String get settingTranExpenses => 'Despesa';

  @override
  String get settingTranDescription => 'Descrição';

  @override
  String get totalSum => 'Saldo atual';

  @override
  String get incomesSum => 'Receitas';

  @override
  String get expensesSum => 'Despesas';

  @override
  String get backupTitle => 'Backup e restauração';

  @override
  String get backupButton => 'Backup e restauração';

  @override
  String get backupFilename => 'Nome do arquivo';

  @override
  String get backupSize => 'Tamanho';

  @override
  String get backupArchiving => 'Criar backup';

  @override
  String get backupRecovery => 'Restaurar do backup';

  @override
  String get walletsTitle => 'Minhas carteiras';

  @override
  String get walletsButton => 'Minhas carteiras';

  @override
  String get transactionsTitle => 'Transações';

  @override
  String get error => 'Erro';

  @override
  String get success => 'Sucesso';

  @override
  String get backupSavedSuccess => 'Backup salvo com sucesso';

  @override
  String get backupRestoredSuccess => 'Dados restaurados com sucesso';

  @override
  String get backupCancelled => 'Salvamento do backup cancelado';

  @override
  String get backupErrorMsg =>
      'O arquivo selecionado não é um backup válido do Pecunia';

  @override
  String get backupRestoreConfirmTitle => 'Restaurar dados?';

  @override
  String get backupRestoreConfirmContent =>
      'Os dados atuais serão completamente substituídos pelo arquivo de backup selecionado. Esta ação não pode ser desfeita.';

  @override
  String get appLockTitle => 'App bloqueado';

  @override
  String get appLockSubtitle => 'Desbloqueie para abrir suas finanças';

  @override
  String get appLockPinLabel => 'PIN';

  @override
  String get appLockPinError => 'PIN incorreto';

  @override
  String get appLockUnlock => 'Desbloquear';

  @override
  String get appLockUseBiometric => 'Usar biometria';

  @override
  String get appLockBiometricReason => 'Desbloquear Pecunia';

  @override
  String get appLockEnable => 'Bloqueio do app';

  @override
  String get appLockSetPinTitle => 'Definir PIN do app';

  @override
  String get appLockSetPinContent => 'Escolha um PIN com pelo menos 4 dígitos';

  @override
  String get appLockSavePin => 'Salvar PIN';

  @override
  String get appLockBiometricEnable => 'Desbloquear com biometria';

  @override
  String get appLockChangePin => 'Alterar PIN';

  @override
  String get appLockChangePinTitle => 'Alterar PIN do app';

  @override
  String get appLockBiometricError => 'Falha na autenticação biométrica';

  @override
  String get labelSubcategory => 'Subcategoria';

  @override
  String get startupErrorTitle => 'Falha ao iniciar o aplicativo';

  @override
  String get startupErrorRetry => 'Tentar novamente';

  @override
  String get dataLoadError => 'Falha ao carregar os dados';

  @override
  String get routeErrorTitle => 'Página não encontrada';

  @override
  String get routeErrorHome => 'Ir para o início';

  @override
  String get walletDeleteLastError =>
      'Não é possível excluir a última carteira';

  @override
  String get monthlySummary => 'Resumo mensal';

  @override
  String get searchPlaceholder =>
      'Pesquisar por descrição, categoria ou valor...';

  @override
  String get emptySearchTitle => 'Nenhum resultado encontrado';

  @override
  String get emptySearchDesc =>
      'Tente alterar o termo de pesquisa ou limpar o filtro.';

  @override
  String get emptyTransactionsTitle => 'Sem transações';

  @override
  String get emptyTransactionsDesc =>
      'Nenhuma operação encontrada nesta categoria para o período selecionado.';

  @override
  String get totalForPeriod => 'Total do período';

  @override
  String get dateToday => 'Hoje';

  @override
  String get dateTomorrow => 'Amanhã';

  @override
  String get timeLabel => 'Hora';

  @override
  String get dateYesterday => 'Ontem';

  @override
  String get emptyHistoryTitle => 'O histórico está vazio';

  @override
  String get emptyHistoryDesc =>
      'Suas transações recentes desta carteira aparecerão aqui.';

  @override
  String get profileDonate => 'Apoiar projeto';

  @override
  String get donateTitle => 'Apoiar projeto';

  @override
  String get donateThanks => 'Obrigado por usar o Pecunia!';

  @override
  String get donateDescription =>
      'Se você gosta do aplicativo, pode apoiar o autor com uma doação ou enviar seu feedback e sugestões por e-mail.';

  @override
  String get donateContactAuthor => 'Contatar o autor';

  @override
  String get donateCrypto => 'Doar cripto';

  @override
  String get donateCopied => 'Endereço copiado para a área de transferência';

  @override
  String get categoriesTitle => 'Categorias';

  @override
  String get categoriesButton => 'Categorias';

  @override
  String get categoriesCustomSection => 'Categorias personalizadas';

  @override
  String get categoriesBuiltInSection => 'Categorias integradas';

  @override
  String get categoriesAdd => 'Nova categoria';

  @override
  String get categoriesAddSubcategory => 'Nova subcategoria';

  @override
  String get categoriesEdit => 'Editar categoria';

  @override
  String get categoriesEditSubcategory => 'Editar subcategoria';

  @override
  String get categoriesNameHint => 'Nome da categoria';

  @override
  String get categoriesNameEmptyError => 'Digite o nome da categoria';

  @override
  String get categoriesIconLabel => 'Ícone';

  @override
  String get categoriesArchive => 'Arquivar';

  @override
  String get categoriesRestore => 'Restaurar';

  @override
  String get categoriesArchivedBadge => 'Arquivada';

  @override
  String get categoriesShowArchived => 'Mostrar arquivadas';

  @override
  String get categoriesEmptyCustom => 'Ainda não há categorias personalizadas';

  @override
  String get homeButtonTransfer => 'Transferir';

  @override
  String get profileLanguage => 'Idioma';

  @override
  String get profileAppearance => 'Aparência';

  @override
  String get profileManagement => 'Gerenciamento';

  @override
  String get profileAbout => 'Sobre';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get analyticsPeriodYear => 'Ano';

  @override
  String get analyticsPeriodMonth => 'Mês';

  @override
  String get analyticsPeriodDay => 'Dia';

  @override
  String get analyticsPrevPeriod => 'Período anterior';

  @override
  String get analyticsNextPeriod => 'Próximo período';

  @override
  String transactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transações',
      one: '$count transação',
    );
    return '$_temp0';
  }

  @override
  String get transferNeedTwoWallets =>
      'São necessárias pelo menos duas carteiras para transferir';

  @override
  String get swapWallets => 'Trocar carteiras';

  @override
  String get transferRateDirection => 'Inverter direção da taxa de câmbio';

  @override
  String get backupDescription =>
      'Salve uma cópia do banco de dados no dispositivo ou restaure dados de um arquivo .db.';

  @override
  String get backupRestoreConfirmAction => 'Restaurar';

  @override
  String get balanceHidden => 'Oculto';

  @override
  String get categoryHide => 'Ocultar categoria';

  @override
  String get categoryShow => 'Mostrar categoria';

  @override
  String get walletEdit => 'Editar carteira';

  @override
  String get searchClear => 'Limpar pesquisa';

  @override
  String get navHome => 'Início';

  @override
  String get periodThisMonth => 'Este mês';

  @override
  String get periodLastMonth => 'Mês passado';

  @override
  String get periodCustom => 'Período';

  @override
  String get categoryAddShort => 'Adicionar';

  @override
  String get transactionDeleted => 'Transação excluída';

  @override
  String get undoAction => 'Desfazer';

  @override
  String analyticsVsPrevious(String delta) {
    return '$delta vs. ant.';
  }

  @override
  String get analyticsAllWallets => 'Todas as carteiras';

  @override
  String budgetDialogTitle(String category) {
    return 'Limite mensal: $category';
  }

  @override
  String get budgetMonthlyLimit => 'Limite mensal';

  @override
  String get budgetClear => 'Remover';

  @override
  String get backupWrongPassword => 'Senha do backup incorreta';

  @override
  String get backupPasswordCreateTitle => 'Proteger backup';

  @override
  String get backupPasswordCreateHint =>
      'Digite uma senha. Você precisará dela para restaurar este backup em outro dispositivo ou após reinstalar.';

  @override
  String get backupPasswordRestoreTitle => 'Digite a senha do backup';

  @override
  String get backupPasswordRestoreHint =>
      'Digite a senha usada ao criar este backup.';

  @override
  String get backupPasswordLabel => 'Senha';

  @override
  String get backupPasswordConfirmLabel => 'Confirmar senha';

  @override
  String get backupPasswordEmptyError => 'Digite uma senha';

  @override
  String get backupPasswordMismatchError => 'As senhas não coincidem';

  @override
  String get backupPasswordSubmit => 'Continuar';

  @override
  String get tranRepeatLabel => 'Repetir';

  @override
  String get tranRepeatNone => 'Não repetir';

  @override
  String get tranRepeatWeekly => 'Semanal';

  @override
  String get tranRepeatMonthly => 'Mensal';

  @override
  String budgetWarningAlert(String category, int percent) {
    return 'Orçamento de $category atingiu $percent%';
  }

  @override
  String budgetExceededAlert(String category, int percent) {
    return 'Orçamento de $category excedido ($percent%)';
  }

  @override
  String get backupExportCsv => 'Exportar CSV';

  @override
  String get recurringTitle => 'Transações recorrentes';

  @override
  String get recurringEmptyTitle => 'Sem transações recorrentes';

  @override
  String get recurringEmptySubtitle =>
      'Adicione um agendamento para assinaturas, aluguel ou salário';

  @override
  String get recurringAdd => 'Nova regra recorrente';

  @override
  String get recurringEdit => 'Editar regra';

  @override
  String get recurringPause => 'Pausar';

  @override
  String get recurringResume => 'Retomar';

  @override
  String get recurringPaused => 'Pausada';

  @override
  String recurringNextRun(String date) {
    return 'Próxima: $date';
  }

  @override
  String get currencyRatesTitle => 'Taxas de câmbio';

  @override
  String get currencyRatesSubtitle =>
      'Usadas para converter saldos para sua moeda principal';

  @override
  String currencyRatesBaseInfo(String currency) {
    return 'Moeda base: $currency';
  }

  @override
  String get currencyRatesActiveSection => 'Moedas das carteiras';

  @override
  String get currencyRatesOtherSection => 'Outras moedas';

  @override
  String get currencyRatesCustomBadge => 'Personalizada';

  @override
  String currencyRatesEditTitle(String from, String to) {
    return 'Taxa $from para $to';
  }

  @override
  String get currencyRatesUseDefault => 'Padrão';

  @override
  String get currencyRatesResetAll => 'Redefinir tudo';

  @override
  String get currencyRatesResetConfirm =>
      'Redefinir todas as taxas personalizadas?';

  @override
  String get currencyRatesAdd => 'Adicionar moeda';

  @override
  String get backupImportCsv => 'Importar CSV';

  @override
  String get backupImportCsvAction => 'Importar';

  @override
  String get backupCsvEmpty => 'Nenhuma transação válida encontrada no CSV';

  @override
  String backupCsvPreviewCount(int count) {
    return 'Transações a importar: $count';
  }

  @override
  String backupCsvPreviewNewWallets(String wallets) {
    return 'Novas carteiras a criar: $wallets';
  }

  @override
  String backupCsvPreviewSkipped(int count) {
    return 'Linhas ignoradas: $count';
  }

  @override
  String backupCsvImported(int count) {
    return '$count transações importadas';
  }

  @override
  String get walletLabel => 'Carteira';

  @override
  String get currencyRatesSourceSection => 'Fonte das taxas';

  @override
  String get currencyRatesSourceFawaz => 'Fawaz Ahmed API';

  @override
  String get currencyRatesSourceFawazDesc =>
      'jsDelivr CDN · 150+ moedas, diário';

  @override
  String get currencyRatesSourceExchangeRate => 'ExchangeRate-API';

  @override
  String get currencyRatesSourceExchangeRateDesc =>
      'Open Access · 150+ moedas, diário';

  @override
  String get currencyRatesSourceManual => 'Manual (offline)';

  @override
  String get currencyRatesSourceManualDesc =>
      'Sem rede, taxas integradas e personalizadas';

  @override
  String get currencyRatesUpdating => 'Atualizando taxas...';

  @override
  String currencyRatesUpdatedAt(String date) {
    return 'Atualizado: $date';
  }

  @override
  String get currencyRatesNeverUpdated => 'Ainda não atualizado';

  @override
  String get currencyRatesOfflineHint => 'Atualização automática desativada';

  @override
  String get currencyRatesUpdateNow => 'Atualizar agora';

  @override
  String get currencyRatesRetry => 'Tentar novamente';

  @override
  String get currencyRatesUpdateError =>
      'Não foi possível atualizar. Usando cache.';

  @override
  String currencyRatesFallbackNotice(String source) {
    return 'Atualizado via fonte alternativa ($source)';
  }

  @override
  String get currencyRatesApiBadge => 'API';

  @override
  String get currencyRatesAttribution => 'Taxas por ExchangeRate-API';

  @override
  String currencyRatesMarketHint(String from, String rate, String to) {
    return 'Taxa de mercado: 1 $from = $rate $to';
  }

  @override
  String transferDescriptionSameCurrency(String from, String to) {
    return 'transferência de $from para $to';
  }

  @override
  String get currencyRatesUpdateErrorNoCache =>
      'Não foi possível atualizar as taxas. Usando taxas integradas.';

  @override
  String get currencyRatesInvalidError => 'Digite uma taxa positiva válida';

  @override
  String get currencyRatesNoRateBadge => 'Sem taxa';

  @override
  String currencyRatesDefaultHint(String from, String rate, String to) {
    return 'Taxa integrada: 1 $from = $rate $to';
  }

  @override
  String get resetFilters => 'Redefinir filtros';

  @override
  String get appLockDelay => 'Bloqueio automático';

  @override
  String get appLockDelayImmediate => 'Imediatamente';

  @override
  String appLockDelaySeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String appLockDelayMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get walletEditTooltip => 'Editar carteira';

  @override
  String get dateRangeLast7Days => 'Últimos 7 dias';

  @override
  String get dateRangeLast30Days => 'Últimos 30 dias';

  @override
  String get dateRangeThisYear => 'Este ano';

  @override
  String get datePickerSelectRange => 'Selecionar período';

  @override
  String get datePickerSelectDate => 'Selecionar data';

  @override
  String get datePickerApply => 'Aplicar';

  @override
  String get listsTitle => 'Listas';

  @override
  String get shoppingListsTitle => 'Listas de compras';

  @override
  String get listsPlaceholderSubtitle =>
      'As listas de compras aparecerão aqui em breve.';

  @override
  String get shoppingListsActiveTab => 'Ativas';

  @override
  String get shoppingListsArchiveTab => 'Arquivo';

  @override
  String get shoppingListsEmptyTitle => 'Nenhuma lista ainda';

  @override
  String get shoppingListsEmptySubtitle =>
      'Crie uma lista para marcar itens, controlar o limite e converter em despesa.';

  @override
  String get shoppingListsArchiveEmptyTitle => 'Arquivo vazio';

  @override
  String get shoppingListsArchiveEmptySubtitle =>
      'Listas arquivadas aparecerão aqui.';

  @override
  String get shoppingListCreateTitle => 'Nova lista';

  @override
  String get shoppingListEditTitle => 'Editar lista';

  @override
  String get shoppingListNameLabel => 'Nome da lista';

  @override
  String get shoppingListNameHint => 'ex.: Mercado';

  @override
  String get shoppingListTitleRequired => 'Digite o nome da lista';

  @override
  String get shoppingListLimitLabel => 'Limite de orçamento';

  @override
  String get shoppingListLimitHint => 'Opcional';

  @override
  String get shoppingListWalletLabel => 'Carteira';

  @override
  String shoppingListBoughtProgress(Object checked, Object total) {
    return 'Comprados $checked de $total';
  }

  @override
  String get shoppingListEditAction => 'Editar';

  @override
  String get shoppingListArchiveAction => 'Arquivar';

  @override
  String get shoppingListRestoreAction => 'Restaurar';

  @override
  String get shoppingListLinkedBadge => 'Em despesas';

  @override
  String shoppingProjectedOverage(Object amount) {
    return 'Excesso previsto de $amount';
  }

  @override
  String shoppingListLimitExceededShort(Object amount) {
    return 'Excedido em $amount';
  }

  @override
  String shoppingListLimitWarningShort(Object percent) {
    return '$percent% do limite';
  }

  @override
  String get shoppingListArchivedToast => 'Lista arquivada';

  @override
  String get shoppingListRestoredToast => 'Lista restaurada';

  @override
  String get shoppingListUndoAction => 'Desfazer';

  @override
  String get shoppingListNotFound => 'Lista de compras não encontrada';

  @override
  String get shoppingListCheckedTotalLabel => 'Comprado';

  @override
  String get shoppingListPlannedTotalLabel => 'Total';

  @override
  String get shoppingListAddLimitButton => 'Definir limite';

  @override
  String shoppingListTotalPlannedValue(Object amount) {
    return 'Total na lista: $amount';
  }

  @override
  String shoppingListLimitExceededBanner(Object amount) {
    return 'Limite excedido em $amount';
  }

  @override
  String shoppingListLimitWarningBanner(Object percent, Object remaining) {
    return '$percent% do limite usado · restam $remaining';
  }

  @override
  String shoppingListLimitRemainingText(Object amount) {
    return 'Restante: $amount';
  }

  @override
  String get shoppingListTransferToExpense => 'Mover para despesa';

  @override
  String shoppingListTransferWithAmount(Object amount) {
    return 'Mover para despesa · $amount';
  }

  @override
  String get shoppingListTransferredPrompt => 'Despesa salva e vinculada';

  @override
  String get shoppingListLinkedExpenseTitle => 'Vinculada à despesa';

  @override
  String get shoppingListSyncAmountAction => 'Atualizar valor da despesa';

  @override
  String get shoppingListLinkedAmountUpdated => 'Valor da despesa atualizado';

  @override
  String get shoppingListUnlinkAction => 'Desvincular';

  @override
  String get shoppingListLinkExistingAction => 'Vincular despesa existente';

  @override
  String get shoppingListNoExpensesToLink =>
      'Nenhuma despesa recente nesta carteira';

  @override
  String get shoppingListEmptyItemsTitle => 'A lista está vazia';

  @override
  String get shoppingListEmptyItemsSubtitle =>
      'Adicione itens abaixo — o preço é opcional.';

  @override
  String shoppingListCheckedSection(Object count) {
    return 'Comprados ($count)';
  }

  @override
  String get shoppingItemAddHint => 'Adicionar item...';

  @override
  String get shoppingItemPriceHint => 'Preço';

  @override
  String get shoppingItemEditTitle => 'Editar item';

  @override
  String get shoppingItemNameLabel => 'Nome do item';

  @override
  String get shoppingItemNameRequired => 'Digite o nome do item';

  @override
  String get shoppingItemPriceLabel => 'Preço unitário';

  @override
  String get shoppingListDuplicateAction => 'Duplicar';

  @override
  String get shoppingListDuplicatedToast => 'Lista duplicada';

  @override
  String get shoppingListUncheckAllAction => 'Desmarcar tudo';

  @override
  String get shoppingListClearCheckedAction => 'Limpar comprados';

  @override
  String get shoppingListArchivedBanner => 'Lista arquivada — somente leitura';

  @override
  String get shoppingItemDeletedToast => 'Item removido';

  @override
  String get shoppingItemInvalidNumber => 'Digite um número válido';

  @override
  String get shoppingItemQuantityLabel => 'Qtd';

  @override
  String shoppingItemLineTotal(Object amount) {
    return 'Total: $amount';
  }

  @override
  String get shoppingListLimitReachedText => 'Limite atingido';

  @override
  String get searchListsHint => 'Pesquisar listas...';

  @override
  String get searchLoansHint => 'Pesquisar empréstimos...';

  @override
  String get searchItemsHint => 'Pesquisar itens...';

  @override
  String get searchNothingFound => 'Nada encontrado';

  @override
  String shoppingListCopyTitle(String title) {
    return '$title (cópia)';
  }

  @override
  String get shoppingListDeletedToast => 'Lista excluída';

  @override
  String get shoppingListCheckedClearedToast => 'Itens marcados excluídos';

  @override
  String get shoppingUnitPcs => 'un';

  @override
  String get shoppingUnitKg => 'kg';

  @override
  String get shoppingUnitG => 'g';

  @override
  String get shoppingUnitL => 'L';

  @override
  String get shoppingUnitMl => 'ml';

  @override
  String get shoppingUnitPack => 'pac';

  @override
  String get shoppingItemEditPriceHint => 'Editar preço';

  @override
  String get shoppingItemUnitLabel => 'Unidade';

  @override
  String get shoppingListLinkSearchHint => 'Pesquisar despesas...';

  @override
  String get shoppingItemReorderHint => 'Reordenar item';

  @override
  String get loansTitle => 'Empréstimos';

  @override
  String get loansEmptyTitle => 'Nenhum empréstimo ainda';

  @override
  String get loansEmptySubtitle =>
      'Acompanhe hipotecas, financiamentos, cartões de crédito e dívidas pessoais com cronogramas.';

  @override
  String get loansEmptyFiltered => 'Nada nesta categoria';

  @override
  String get loansTotalDebt => 'Dívida total';

  @override
  String loansActiveCount(int count) {
    return '$count ativos';
  }

  @override
  String get loanMonthlyPayment => 'Parcela mensal';

  @override
  String get loanOwedToMe => 'Me devem';

  @override
  String get loanIOwe => 'Eu devo';

  @override
  String loanUpcomingPayment(String name) {
    return 'Próximo: $name';
  }

  @override
  String get loanDueToday => 'Pagamento vence hoje';

  @override
  String loanDueInDays(int days) {
    return 'Vence em $days d.';
  }

  @override
  String get loanFilterAll => 'Todos';

  @override
  String get loanFilterCredits => 'Créditos';

  @override
  String get loanFilterCreditCards => 'Cartões';

  @override
  String get loanFilterDebts => 'Dívidas';

  @override
  String get loanFilterClosed => 'Fechados';

  @override
  String get loanFormNewTitle => 'Novo empréstimo';

  @override
  String get loanFormEditTitle => 'Editar empréstimo';

  @override
  String get loanTypeAnnuity => 'Price';

  @override
  String get loanTypeDifferentiated => 'SAC';

  @override
  String get loanTypeCreditCard => 'Cartão de crédito';

  @override
  String get loanTypePersonalDebt => 'Dívida pessoal';

  @override
  String get loanFieldName => 'Título';

  @override
  String get loanFieldLender => 'Banco / Credor';

  @override
  String get loanFieldPerson => 'Pessoa';

  @override
  String get loanFieldPrincipal => 'Valor do empréstimo';

  @override
  String get loanFieldCreditLimit => 'Limite de crédito';

  @override
  String get loanFieldRemaining => 'Dívida restante';

  @override
  String get loanFieldRate => 'Taxa anual';

  @override
  String get loanReviewTerm =>
      'Prazo original desconhecido. Confirme o prazo com o banco após excluir o pagamento.';

  @override
  String get loanFieldTermMonths => 'Prazo (meses)';

  @override
  String get loanFieldPaymentDay => 'Dia de pagamento';

  @override
  String get loanFieldGraceEnd => 'Fim da carência';

  @override
  String get loanFieldGraceDays => 'Período de carência (dias)';

  @override
  String get loanFieldNotes => 'Notas';

  @override
  String get loanValidationName => 'Informe um título';

  @override
  String get loanValidationAmount => 'Informe um valor válido';

  @override
  String get loanCreateAction => 'Adicionar empréstimo';

  @override
  String get loanPayAction => 'Pagar';

  @override
  String get loanAvailableCredit => 'Disponível';

  @override
  String get loanClosedBadge => 'Fechado';

  @override
  String get loanArchiveAction => 'Marcar como fechado';

  @override
  String get loanRestoreAction => 'Reabrir';

  @override
  String get loanPaidLabel => 'Pago';

  @override
  String get loanOverpaymentRemaining => 'Juros restantes';

  @override
  String get loanNextPaymentDate => 'Próximo pagamento';

  @override
  String get loanPaymentRegular => 'Regular';

  @override
  String get loanPaymentEarly => 'Antecipado';

  @override
  String get loanPrincipalPart => 'Principal';

  @override
  String get loanInterestPart => 'Juros';

  @override
  String get loanStrategyReduceTerm => 'Reduzir prazo';

  @override
  String get loanStrategyReducePayment => 'Reduzir parcela';

  @override
  String get loanSavedInterest => 'Juros economizados';

  @override
  String get loanMonthsSaved => 'Meses economizados';

  @override
  String get loanNewMonthlyPayment => 'Nova parcela mensal';

  @override
  String get loanCreateTransaction => 'Criar transação na carteira';

  @override
  String get loanScheduleTab => 'Cronograma';

  @override
  String get loanHistoryTab => 'Histórico';

  @override
  String get loanNoSchedule => 'Nenhum pagamento agendado';

  @override
  String get loanNoPayments => 'Nenhum pagamento registrado';

  @override
  String get loanSaveAction => 'Salvar';

  @override
  String get loanEditAction => 'Editar';

  @override
  String get loanDeleteAction => 'Excluir';

  @override
  String loanOverdueDays(int days) {
    return 'Atrasado $days d.';
  }

  @override
  String get loanNotFound => 'Empréstimo não encontrado';

  @override
  String get loanFieldStartDate => 'Data de início';

  @override
  String get loanValidationRemainingExceedsPrincipal =>
      'O restante não pode exceder o principal';

  @override
  String get loanValidationTerm => 'Informe um prazo de 1 a 600 meses';

  @override
  String get loanValidationRate => 'Informe uma taxa de 0 a 999%';

  @override
  String get loanPaymentExceedsBalance =>
      'A amortização excede o saldo devedor';

  @override
  String get loanAddCard => 'Adicionar cartão';

  @override
  String get loanAddDebt => 'Adicionar dívida';

  @override
  String get loanDebtAmount => 'Valor da dívida';

  @override
  String get loanReceiveAction => 'Receber';

  @override
  String get transferFullBalance => 'Saldo total';

  @override
  String get loanPaymentDate => 'Data de pagamento';

  @override
  String loanWalletAmountHint(String amount) {
    return 'Carteira: $amount';
  }

  @override
  String get loanCategoryCredit => 'Empréstimo';

  @override
  String get loanSchemeAnnuityHint => 'Parcelas mensais iguais';

  @override
  String get loanSchemeDifferentiatedHint => 'As parcelas diminuem a cada mês';

  @override
  String get loanSectionMain => 'Básico';

  @override
  String get loanSectionTerms => 'Condições';

  @override
  String get loanSectionSchedule => 'Cronograma e carteira';

  @override
  String get loanNotSet => 'Não definido';

  @override
  String loanPaymentDayValue(int day) {
    return 'Dia $day';
  }

  @override
  String get loanTotalInterest => 'Total de juros';

  @override
  String get shoppingNoWallet => 'Sem carteira';

  @override
  String get loanFullPrincipal => 'Todo o principal';

  @override
  String get loanBalanceAfterPayment => 'Saldo após o pagamento';

  @override
  String get clearAmount => 'Limpar valor';

  @override
  String get shopProduce => 'Frutas e legumes';

  @override
  String get shopDairy => 'Laticínios';

  @override
  String get shopMeat => 'Carne e peixe';

  @override
  String get shopDrinks => 'Bebidas';

  @override
  String get shopPantry => 'Mercearia';

  @override
  String get shopHousehold => 'Casa';

  @override
  String get shopOther => 'Outros';

  @override
  String get shopAdd => 'Adicionar';

  @override
  String get shopMilk => 'Leite';

  @override
  String get shopBread => 'Pão';

  @override
  String get shopEggs => 'Ovos';

  @override
  String get shopRice => 'Arroz';

  @override
  String get shopPasta => 'Massa';

  @override
  String get shopOil => 'Óleo';

  @override
  String get shopSoap => 'Sabão';

  @override
  String get shopDetergent => 'Detergente';

  @override
  String get shopBags => 'Sacos de lixo';

  @override
  String get shopWater => 'Água';

  @override
  String get shopSnacks => 'Lanches';

  @override
  String get shopWipes => 'Lenços umedecidos';

  @override
  String get undoDeleted => 'Removido';

  @override
  String get undoArchived => 'Arquivado';

  @override
  String get undoRestored => 'Restaurado';

  @override
  String get shopBulk => 'Adicionar vários itens';

  @override
  String get shopLiteral => 'Manter nomes';

  @override
  String get shopMerge => 'Aumentar quantidade';

  @override
  String get shopMissing => 'Sem preço';

  @override
  String get shopPlan => 'Plano';

  @override
  String get shopForecast => 'Desvio do plano';

  @override
  String get shopActual => 'Preço unitário real';

  @override
  String get shopMode => 'Modo de compras';

  @override
  String get shopFinish => 'Finalizar compras';

  @override
  String get shopMove => 'Mover itens restantes para uma nova lista';

  @override
  String get shopTemplate => 'Modelo';

  @override
  String get shopRefresh => 'Atualizar preços';

  @override
  String get shopHistory => 'Histórico de preços';

  @override
  String get shopPin => 'Favorito';

  @override
  String get shopClear => 'Limpar sugestões e favoritos';

  @override
  String get shopBarcode => 'Código de barras';

  @override
  String get shopReceipt => 'Recibo';

  @override
  String get shopScanError => 'Não foi possível ler a foto';

  @override
  String get shopManual => 'Manual';

  @override
  String get shopRecent => 'Recentes';

  @override
  String get shopFrequent => 'Frequentes';

  @override
  String get periodLastYear => 'Ano passado';

  @override
  String get profileCurrencyAndRates => 'Moeda e taxas';

  @override
  String get profileSecurity => 'Segurança';

  @override
  String get shopCamera => 'Câmara';

  @override
  String get shopGallery => 'Ficheiro';

  @override
  String get planFree => 'Disponível este mês';

  @override
  String get planDaily => 'Por dia';

  @override
  String get planGoals => 'Metas de poupança';

  @override
  String get planTarget => 'Valor alvo';

  @override
  String get planDeposit => 'Reservar';

  @override
  String get planRelease => 'Liberar';

  @override
  String get planDue => 'Data alvo';

  @override
  String get planNote =>
      'Estimativa desta conta sem receitas futuras. Verifique duplicações entre despesas recorrentes e empréstimos na mesma moeda.';

  @override
  String get planRemove => 'Excluir a meta e liberar a poupança?';

  @override
  String get planPin => 'Fixar modelo';

  @override
  String get planUnpin => 'Desafixar modelo';

  @override
  String get planChange => 'Variação em relação ao período anterior';

  @override
  String get planLargest => 'Maior variação';

  @override
  String get planLeft => 'Restante';

  @override
  String get uxMore => 'Mais';

  @override
  String get uxNav => 'Barra inferior';

  @override
  String get uxHow => 'Como é calculado?';

  @override
  String get uxShort => 'Falta';

  @override
  String get uxOver => 'Excesso';

  @override
  String get uxCreate => 'Criar meta';

  @override
  String get uxLimit => 'Valor disponível';

  @override
  String get uxExtra => 'Excede o saldo disponível. Continuar?';

  @override
  String get uxAgain => 'Salvar e adicionar outra';

  @override
  String get uxDraft => 'Restaurar rascunho?';

  @override
  String get uxOpening => 'Saldo inicial';

  @override
  String get uxSkip => 'Pular';

  @override
  String get uxBackup => 'Último backup';

  @override
  String get uxLargest => 'Maior despesa';

  @override
  String get uxHint =>
      'Segure + para acessar atalhos. Deslize à direita para repetir.';

  @override
  String get uxAfter => 'Após a compra';

  @override
  String get uxTrack => 'O que deseja acompanhar?';

  @override
  String get uxFail => 'Não foi possível salvar. Tente novamente.';

  @override
  String get uxFinish => 'Meta alcançada!';

  @override
  String get uxNew => 'Novo neste período';

  @override
  String get uxGoalsEmpty =>
      'Crie uma meta e reserve dinheiro sem alterar o saldo da conta.';

  @override
  String get uxChart => 'Alterar gráfico';

  @override
  String get uxSaved => 'Transação salva';

  @override
  String get uxRise => 'As despesas aumentaram em';

  @override
  String get uxFall => 'As despesas diminuíram em';

  @override
  String get uxNoBackup => 'Nenhuma cópia';

  @override
  String get walletCurrencyLocked =>
      'Esta carteira já tem dados. Para usar outra moeda, crie uma carteira e transfira o dinheiro.';

  @override
  String get monthPlanTitle => 'Plano mensal';

  @override
  String get missedTransactions => 'Transações em atraso';

  @override
  String get hideKeypad => 'Ocultar teclado';
}
