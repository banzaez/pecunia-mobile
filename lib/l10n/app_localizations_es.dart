// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get betweenWallets => 'Entre cuentas';

  @override
  String get shoppingAfterAll => 'Tras las compras';

  @override
  String get loanUsed => 'Utilizado';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get bottomSheetClose => 'Cerrar';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Oscuro';

  @override
  String get homeButtonIncome => 'Ingreso';

  @override
  String get homeButtonExpense => 'Gasto';

  @override
  String get profileTitle => 'Ajustes';

  @override
  String get profileTheme => 'Tema';

  @override
  String get profileMainCurrency => 'Moneda principal';

  @override
  String get profileSupport => 'Soporte';

  @override
  String get profileEdit => 'Editar';

  @override
  String get settingWalletTitleAdd => 'Crear billetera';

  @override
  String get settingWalletTitleUpdate => 'Configuración de la billetera actual';

  @override
  String get settingWalletName => 'Nombre*';

  @override
  String get settingWalletDescription => 'Nota';

  @override
  String get settingWalletCurrency => 'Moneda*';

  @override
  String get settingWalletShowBalance => 'Mostrar saldo en la página principal';

  @override
  String get settingWalletIsRoundUp => 'Redondear cantidades a enteros';

  @override
  String get settingWalletButtonAdd => 'Añadir billetera';

  @override
  String get settingWalletButtonSave => 'Guardar';

  @override
  String get settingWalletErrorName => 'Introduce el nombre';

  @override
  String get settingWalletErrorCurrency => 'Selecciona una moneda';

  @override
  String get walletItemName => 'nombre';

  @override
  String get walletItemDescription => 'nota';

  @override
  String get currentWalletBottomTitle => 'Tus billeteras';

  @override
  String get tranItemToday => 'hoy';

  @override
  String get tranItemYesterday => 'ayer';

  @override
  String get tranItemIncome => 'ingresos de';

  @override
  String get tranItemExpense => 'gastos en';

  @override
  String get tranItemErrorAmount => 'Introduce la cantidad';

  @override
  String get tranItemErrorCategory => 'Introduce la categoría';

  @override
  String get dialogDeleteTitle => 'Confirmar';

  @override
  String get dialogDeleteContent =>
      '¿Estás seguro de que deseas eliminar este elemento?';

  @override
  String get dialogDeleteDelete => 'Eliminar';

  @override
  String get dialogDeleteCancel => 'Cancelar';

  @override
  String get analyticsTitle => 'Análisis';

  @override
  String get analyticsCategoryItemCount => 'transacciones';

  @override
  String analyticsCategoryPeriod(String period) {
    return '$period';
  }

  @override
  String analyticsCategoryEmpty(String period) {
    return 'No hay análisis para el período $period';
  }

  @override
  String get analyticsCategoryEmptyDesc =>
      'Añade transacciones o selecciona otro período para ver gráficos analíticos detallados.';

  @override
  String get analyticsIncome => 'Ingresos';

  @override
  String get analyticsExpenses => 'Gastos';

  @override
  String get analyticsTotal => 'Total';

  @override
  String get analyticsTurnover => 'Entradas y salidas';

  @override
  String get analyticsTotalPeriod => 'Total acumulado';

  @override
  String get walletFieldEmpty => 'Elige una billetera';

  @override
  String get transferTitle => 'Transferencia entre billeteras';

  @override
  String get transferAmount => 'Cantidad';

  @override
  String get transferExchangeRate => 'Tasa de cambio';

  @override
  String get transferTotal => 'Total';

  @override
  String get transferDone => 'Listo';

  @override
  String get transferErrorWallet => 'Selecciona billeteras diferentes';

  @override
  String transferDescription(String from, String to, String rate) {
    return 'transferencia de $from a $to, tasa de cambio $rate';
  }

  @override
  String get from => 'De';

  @override
  String get to => 'A';

  @override
  String get rfcSalary => 'Salario';

  @override
  String get rfcBonuses => 'Bonificaciones';

  @override
  String get rfcGifts => 'Regalos';

  @override
  String get rfcSales => 'Ventas';

  @override
  String get rfcInvestments => 'Inversiones';

  @override
  String get rfcRent => 'Renta';

  @override
  String get rfcFreelance => 'Freelance';

  @override
  String get rfcDividends => 'Dividendos';

  @override
  String get rfcTaxRefunds => 'Reembolsos de impuestos';

  @override
  String get rfcCashback => 'Reembolso';

  @override
  String get rfcOtherIncome => 'Otros ingresos';

  @override
  String get rfcFoodAndDrinks => 'Comida y bebidas';

  @override
  String get rfcGroceries => 'Abarrotes';

  @override
  String get rfcRestaurantsAndCafes => 'Restaurantes y cafeterías';

  @override
  String get rfcTransport => 'Transporte';

  @override
  String get rfcPublicTransport => 'Transporte público';

  @override
  String get rfcPrivateTransport => 'Transporte privado';

  @override
  String get rfcFuel => 'Combustible';

  @override
  String get rfcParking => 'Estacionamiento';

  @override
  String get rfcHousing => 'Vivienda';

  @override
  String get rfcRentExpenses => 'Renta';

  @override
  String get rfcMortgage => 'Hipoteca';

  @override
  String get rfcUtilities => 'Servicios';

  @override
  String get rfcRepairsAndMaintenance => 'Reparaciones y mantenimiento';

  @override
  String get rfcClothingAndFootwear => 'Ropa y calzado';

  @override
  String get rfcHealth => 'Salud';

  @override
  String get rfcMedicine => 'Medicamentos';

  @override
  String get rfcInsurance => 'Seguro';

  @override
  String get rfcDoctorVisits => 'Visitas al médico';

  @override
  String get rfcEntertainment => 'Entretenimiento';

  @override
  String get rfcMoviesAndTheater => 'Películas y teatro';

  @override
  String get rfcTravelAndVacations => 'Viajes y vacaciones';

  @override
  String get rfcHobbies => 'Hobbies';

  @override
  String get rfcSportsAndFitness => 'Deportes y fitness';

  @override
  String get rfcGymMemberships => 'Membresías de gimnasio';

  @override
  String get rfcSportsEvents => 'Eventos deportivos';

  @override
  String get rfcEducation => 'Educación';

  @override
  String get rfcCoursesAndTraining => 'Cursos y capacitación';

  @override
  String get rfcLearningMaterials => 'Materiales educativos';

  @override
  String get rfcLoansAndDebts => 'Préstamos y deudas';

  @override
  String get rfcLoanPayments => 'Pagos de préstamos';

  @override
  String get rfcLoanInterest => 'Intereses de préstamos';

  @override
  String get rfcPets => 'Mascotas';

  @override
  String get rfcFoodAndCare => 'Comida y cuidado';

  @override
  String get rfcVeterinary => 'Veterinario';

  @override
  String get rfcGiftsAndCharity => 'Regalos y caridad';

  @override
  String get rfcInternetAndCommunication => 'Internet y comunicación';

  @override
  String get rfcPersonalExpenses => 'Gastos personales';

  @override
  String get rfcInvestmentsExpenses => 'Inversiones';

  @override
  String get rfcOtherExpenses => 'Otros gastos';

  @override
  String get rfcTransfer => 'Transferencia';

  @override
  String get rfcAuto => 'Auto';

  @override
  String get rfcAutoFuel => 'Combustible';

  @override
  String get rfcAutoMaintenance => 'Mantenimiento';

  @override
  String get rfcAutoInsurance => 'Seguro';

  @override
  String get rfcAutoRepairs => 'Reparaciones';

  @override
  String get rfcAutoParking => 'Estacionamiento';

  @override
  String get rfcAutoCarTolls => 'Peajes';

  @override
  String get rfcAutoCarWash => 'Lavado de autos';

  @override
  String get rfcAutoTires => 'Neumáticos';

  @override
  String get rfcAutoRegistration => 'Registro';

  @override
  String get settingTranTitle => 'Edición';

  @override
  String get settingTranTitleNew => 'Nueva transacción';

  @override
  String get settingTranSave => 'Guardar';

  @override
  String get settingTranIncome => 'Ingreso';

  @override
  String get settingTranExpenses => 'Gasto';

  @override
  String get settingTranDescription => 'Nota';

  @override
  String get totalSum => 'Saldo actual';

  @override
  String get incomesSum => 'Ingresos';

  @override
  String get expensesSum => 'Gastos';

  @override
  String get backupTitle => 'Archivado y recuperación';

  @override
  String get backupButton => 'Archivado y recuperación';

  @override
  String get backupFilename => 'Nombre del archivo';

  @override
  String get backupSize => 'Tamaño';

  @override
  String get backupArchiving => 'Crear copia de seguridad';

  @override
  String get backupRecovery => 'Restaurar desde copia';

  @override
  String get walletsTitle => 'Mis billeteras';

  @override
  String get walletsButton => 'Mis billeteras';

  @override
  String get transactionsTitle => 'Transacciones';

  @override
  String get error => 'Error';

  @override
  String get success => 'Éxito';

  @override
  String get backupSavedSuccess => 'Copia de seguridad guardada con éxito';

  @override
  String get backupRestoredSuccess => 'Datos restaurados con éxito';

  @override
  String get backupCancelled => 'Guardado de copia de seguridad cancelado';

  @override
  String get backupErrorMsg =>
      'El archivo seleccionado no es una copia de seguridad válida de Pecunia';

  @override
  String get backupRestoreConfirmTitle => '¿Restaurar datos?';

  @override
  String get backupRestoreConfirmContent =>
      'Los datos actuales serán reemplazados por la copia de seguridad seleccionada. Esta acción no se puede deshacer.';

  @override
  String get appLockTitle => 'App bloqueada';

  @override
  String get appLockSubtitle => 'Desbloquea para abrir tus finanzas';

  @override
  String get appLockPinLabel => 'PIN';

  @override
  String get appLockPinError => 'PIN incorrecto';

  @override
  String get appLockUnlock => 'Desbloquear';

  @override
  String get appLockUseBiometric => 'Usar biometría';

  @override
  String get appLockBiometricReason => 'Desbloquear Pecunia';

  @override
  String get appLockEnable => 'Bloqueo de app';

  @override
  String get appLockSetPinTitle => 'Definir PIN';

  @override
  String get appLockSetPinContent => 'Elige un PIN de al menos 4 dígitos';

  @override
  String get appLockSavePin => 'Guardar PIN';

  @override
  String get appLockBiometricEnable => 'Desbloquear con biometría';

  @override
  String get appLockChangePin => 'Cambiar PIN';

  @override
  String get appLockChangePinTitle => 'Cambiar PIN';

  @override
  String get appLockBiometricError => 'Error de autenticación biométrica';

  @override
  String get labelSubcategory => 'Subcategoría';

  @override
  String get startupErrorTitle => 'No se pudo iniciar la aplicación';

  @override
  String get startupErrorRetry => 'Reintentar';

  @override
  String get dataLoadError => 'No se pudieron cargar los datos';

  @override
  String get routeErrorTitle => 'Página no encontrada';

  @override
  String get routeErrorHome => 'Ir al inicio';

  @override
  String get walletDeleteLastError =>
      'No se puede eliminar la última billetera';

  @override
  String get monthlySummary => 'Resumen mensual';

  @override
  String get searchPlaceholder =>
      'Buscar por descripción, categoría o monto...';

  @override
  String get emptySearchTitle => 'No se encontraron resultados';

  @override
  String get emptySearchDesc =>
      'Intenta cambiar el término de búsqueda o restablecer los filtros.';

  @override
  String get emptyTransactionsTitle => 'No hay transacciones';

  @override
  String get emptyTransactionsDesc =>
      'No se encontraron operaciones en esta categoría para el período seleccionado.';

  @override
  String get totalForPeriod => 'Total del periodo';

  @override
  String get dateToday => 'Hoy';

  @override
  String get dateTomorrow => 'Mañana';

  @override
  String get timeLabel => 'Hora';

  @override
  String get dateYesterday => 'Ayer';

  @override
  String get emptyHistoryTitle => 'El historial está vacío';

  @override
  String get emptyHistoryDesc =>
      'Aquí se mostrarán tus transacciones recientes para esta billetera.';

  @override
  String get profileDonate => 'Apoyar proyecto';

  @override
  String get donateTitle => 'Apoyar el proyecto';

  @override
  String get donateThanks => '¡Gracias por usar Pecunia!';

  @override
  String get donateDescription =>
      'Si te gusta la aplicación, puedes apoyar al autor con una donación o escribir tus comentarios y sugerencias al correo.';

  @override
  String get donateContactAuthor => 'Contactar al autor';

  @override
  String get donateCrypto => 'Donar cripto';

  @override
  String get donateCopied => 'Dirección copiada al portapapeles';

  @override
  String get categoriesTitle => 'Categorías';

  @override
  String get categoriesButton => 'Categorías';

  @override
  String get categoriesCustomSection => 'Categorías personalizadas';

  @override
  String get categoriesBuiltInSection => 'Categorías integradas';

  @override
  String get categoriesAdd => 'Nueva categoría';

  @override
  String get categoriesAddSubcategory => 'Nueva subcategoría';

  @override
  String get categoriesEdit => 'Editar categoría';

  @override
  String get categoriesEditSubcategory => 'Editar subcategoría';

  @override
  String get categoriesNameHint => 'Nombre de la categoría';

  @override
  String get categoriesNameEmptyError => 'Introduce el nombre de la categoría';

  @override
  String get categoriesIconLabel => 'Icono';

  @override
  String get categoriesArchive => 'Archivar';

  @override
  String get categoriesRestore => 'Restaurar';

  @override
  String get categoriesArchivedBadge => 'Archivada';

  @override
  String get categoriesShowArchived => 'Mostrar archivadas';

  @override
  String get categoriesEmptyCustom => 'Aún no hay categorías personalizadas';

  @override
  String get homeButtonTransfer => 'Transferir';

  @override
  String get profileLanguage => 'Idioma';

  @override
  String get profileAppearance => 'Apariencia';

  @override
  String get profileManagement => 'Gestión';

  @override
  String get profileAbout => 'Acerca de';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get analyticsPeriodYear => 'Año';

  @override
  String get analyticsPeriodMonth => 'Mes';

  @override
  String get analyticsPeriodDay => 'Día';

  @override
  String get analyticsPrevPeriod => 'Período anterior';

  @override
  String get analyticsNextPeriod => 'Período siguiente';

  @override
  String transactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacciones',
      one: '$count transacción',
    );
    return '$_temp0';
  }

  @override
  String get transferNeedTwoWallets =>
      'Se necesitan al menos dos billeteras para transferir';

  @override
  String get swapWallets => 'Intercambiar billeteras';

  @override
  String get transferRateDirection => 'Invertir dirección del tipo de cambio';

  @override
  String get backupDescription =>
      'Guarda una copia de seguridad de la base de datos o restaura datos desde un archivo .db.';

  @override
  String get backupRestoreConfirmAction => 'Restaurar';

  @override
  String get balanceHidden => 'Oculto';

  @override
  String get categoryHide => 'Ocultar categoría';

  @override
  String get categoryShow => 'Mostrar categoría';

  @override
  String get walletEdit => 'Editar billetera';

  @override
  String get searchClear => 'Limpiar búsqueda';

  @override
  String get navHome => 'Inicio';

  @override
  String get periodThisMonth => 'Este mes';

  @override
  String get periodLastMonth => 'Mes pasado';

  @override
  String get periodCustom => 'Personalizado';

  @override
  String get categoryAddShort => 'Añadir';

  @override
  String get transactionDeleted => 'Transacción eliminada';

  @override
  String get undoAction => 'Deshacer';

  @override
  String analyticsVsPrevious(String delta) {
    return '$delta vs anterior';
  }

  @override
  String get analyticsAllWallets => 'Todas las billeteras';

  @override
  String budgetDialogTitle(String category) {
    return 'Límite mensual: $category';
  }

  @override
  String get budgetMonthlyLimit => 'Límite mensual';

  @override
  String get budgetClear => 'Quitar';

  @override
  String get backupWrongPassword =>
      'Contraseña de la copia de seguridad incorrecta';

  @override
  String get backupPasswordCreateTitle => 'Proteger copia de seguridad';

  @override
  String get backupPasswordCreateHint =>
      'Introduce una contraseña. La necesitarás para restaurar esta copia de seguridad en otro dispositivo o tras reinstalar.';

  @override
  String get backupPasswordRestoreTitle =>
      'Contraseña de la copia de seguridad';

  @override
  String get backupPasswordRestoreHint =>
      'Introduce la contraseña que usaste al crear esta copia de seguridad.';

  @override
  String get backupPasswordLabel => 'Contraseña';

  @override
  String get backupPasswordConfirmLabel => 'Confirmar contraseña';

  @override
  String get backupPasswordEmptyError => 'Introduce una contraseña';

  @override
  String get backupPasswordMismatchError => 'Las contraseñas no coinciden';

  @override
  String get backupPasswordSubmit => 'Continuar';

  @override
  String get tranRepeatLabel => 'Repetir';

  @override
  String get tranRepeatNone => 'No repetir';

  @override
  String get tranRepeatWeekly => 'Semanal';

  @override
  String get tranRepeatMonthly => 'Mensual';

  @override
  String budgetWarningAlert(String category, int percent) {
    return 'Presupuesto de $category al $percent%';
  }

  @override
  String budgetExceededAlert(String category, int percent) {
    return 'Presupuesto de $category excedido ($percent%)';
  }

  @override
  String get backupExportCsv => 'Exportar CSV';

  @override
  String get recurringTitle => 'Transacciones recurrentes';

  @override
  String get recurringEmptyTitle => 'Sin transacciones recurrentes';

  @override
  String get recurringEmptySubtitle =>
      'Añade un calendario para suscripciones, alquiler o salario';

  @override
  String get recurringAdd => 'Nueva regla recurrente';

  @override
  String get recurringEdit => 'Editar regla';

  @override
  String get recurringPause => 'Pausar';

  @override
  String get recurringResume => 'Reanudar';

  @override
  String get recurringPaused => 'En pausa';

  @override
  String recurringNextRun(String date) {
    return 'Siguiente: $date';
  }

  @override
  String get currencyRatesTitle => 'Tipos de cambio';

  @override
  String get currencyRatesSubtitle =>
      'Se usan para convertir los saldos a tu moneda principal';

  @override
  String currencyRatesBaseInfo(String currency) {
    return 'Moneda base: $currency';
  }

  @override
  String get currencyRatesActiveSection => 'Monedas activas y personalizadas';

  @override
  String get currencyRatesOtherSection => 'Otras monedas';

  @override
  String get currencyRatesCustomBadge => 'Personalizado';

  @override
  String currencyRatesEditTitle(String from, String to) {
    return 'Tasa $from a $to';
  }

  @override
  String get currencyRatesUseDefault => 'Por defecto';

  @override
  String get currencyRatesResetAll => 'Restablecer todo';

  @override
  String get currencyRatesResetConfirm =>
      '¿Restablecer todos los tipos de cambio personalizados?';

  @override
  String get currencyRatesAdd => 'Añadir moneda';

  @override
  String get backupImportCsv => 'Importar CSV';

  @override
  String get backupImportCsvAction => 'Importar';

  @override
  String get backupCsvEmpty =>
      'No se encontraron transacciones válidas en el CSV';

  @override
  String backupCsvPreviewCount(int count) {
    return 'Transacciones a importar: $count';
  }

  @override
  String backupCsvPreviewNewWallets(String wallets) {
    return 'Nuevas carteras a crear: $wallets';
  }

  @override
  String backupCsvPreviewSkipped(int count) {
    return 'Filas omitidas: $count';
  }

  @override
  String backupCsvImported(int count) {
    return 'Se importaron $count transacciones';
  }

  @override
  String get walletLabel => 'Cartera';

  @override
  String get currencyRatesSourceSection => 'Fuente de tipos';

  @override
  String get currencyRatesSourceFawaz => 'Fawaz Ahmed API';

  @override
  String get currencyRatesSourceFawazDesc =>
      'jsDelivr CDN · 150+ monedas, diario';

  @override
  String get currencyRatesSourceExchangeRate => 'ExchangeRate-API';

  @override
  String get currencyRatesSourceExchangeRateDesc =>
      'Open Access · 150+ monedas, diario';

  @override
  String get currencyRatesSourceManual => 'Manual (sin conexión)';

  @override
  String get currencyRatesSourceManualDesc =>
      'Sin red, tipos integrados y personalizados';

  @override
  String get currencyRatesUpdating => 'Actualizando tipos...';

  @override
  String currencyRatesUpdatedAt(String date) {
    return 'Actualizado: $date';
  }

  @override
  String get currencyRatesNeverUpdated => 'Aún no actualizado';

  @override
  String get currencyRatesOfflineHint => 'Actualización automática desactivada';

  @override
  String get currencyRatesUpdateNow => 'Actualizar ahora';

  @override
  String get currencyRatesRetry => 'Reintentar';

  @override
  String get currencyRatesUpdateError =>
      'No se pudieron actualizar los tipos. Usando caché.';

  @override
  String currencyRatesFallbackNotice(String source) {
    return 'Actualizado vía fuente de respaldo ($source)';
  }

  @override
  String get currencyRatesApiBadge => 'API';

  @override
  String get currencyRatesAttribution => 'Tipos por ExchangeRate-API';

  @override
  String currencyRatesMarketHint(String from, String rate, String to) {
    return 'Tipo de mercado: 1 $from = $rate $to';
  }

  @override
  String transferDescriptionSameCurrency(String from, String to) {
    return 'transferencia de $from a $to';
  }

  @override
  String get currencyRatesUpdateErrorNoCache =>
      'No se pudieron actualizar los tipos. Usando tasas integradas.';

  @override
  String get currencyRatesInvalidError => 'Introduce una tasa positiva válida';

  @override
  String get currencyRatesNoRateBadge => 'Sin tasa';

  @override
  String currencyRatesDefaultHint(String from, String rate, String to) {
    return 'Tasa integrada: 1 $from = $rate $to';
  }

  @override
  String get resetFilters => 'Restablecer filtros';

  @override
  String get appLockDelay => 'Bloqueo automático';

  @override
  String get appLockDelayImmediate => 'Inmediatamente';

  @override
  String appLockDelaySeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String appLockDelayMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get walletEditTooltip => 'Editar billetera';

  @override
  String get dateRangeLast7Days => 'Últimos 7 días';

  @override
  String get dateRangeLast30Days => 'Últimos 30 días';

  @override
  String get dateRangeThisYear => 'Este año';

  @override
  String get datePickerSelectRange => 'Seleccionar período';

  @override
  String get datePickerSelectDate => 'Seleccionar fecha';

  @override
  String get datePickerApply => 'Aplicar';

  @override
  String get listsTitle => 'Listas';

  @override
  String get shoppingListsTitle => 'Listas de compras';

  @override
  String get listsPlaceholderSubtitle =>
      'Las listas de compras aparecerán aquí pronto.';

  @override
  String get shoppingListsActiveTab => 'Activas';

  @override
  String get shoppingListsArchiveTab => 'Archivo';

  @override
  String get shoppingListsEmptyTitle => 'Aún no hay listas';

  @override
  String get shoppingListsEmptySubtitle =>
      'Crea una lista para marcar compras, controlar el límite y convertirla en gasto.';

  @override
  String get shoppingListsArchiveEmptyTitle => 'El archivo está vacío';

  @override
  String get shoppingListsArchiveEmptySubtitle =>
      'Las listas archivadas aparecerán aquí.';

  @override
  String get shoppingListCreateTitle => 'Nueva lista';

  @override
  String get shoppingListEditTitle => 'Editar lista';

  @override
  String get shoppingListNameLabel => 'Nombre de la lista';

  @override
  String get shoppingListNameHint => 'p. ej., Supermercado';

  @override
  String get shoppingListTitleRequired => 'Ingresa un nombre';

  @override
  String get shoppingListLimitLabel => 'Límite de presupuesto';

  @override
  String get shoppingListLimitHint => 'Opcional';

  @override
  String get shoppingListWalletLabel => 'Billetera';

  @override
  String shoppingListBoughtProgress(Object checked, Object total) {
    return 'Comprados $checked de $total';
  }

  @override
  String get shoppingListEditAction => 'Editar';

  @override
  String get shoppingListArchiveAction => 'Archivar';

  @override
  String get shoppingListRestoreAction => 'Restaurar';

  @override
  String get shoppingListLinkedBadge => 'En gastos';

  @override
  String shoppingProjectedOverage(Object amount) {
    return 'Exceso previsto de $amount';
  }

  @override
  String shoppingListLimitExceededShort(Object amount) {
    return 'Excedido por $amount';
  }

  @override
  String shoppingListLimitWarningShort(Object percent) {
    return '$percent% del límite';
  }

  @override
  String get shoppingListArchivedToast => 'Lista archivada';

  @override
  String get shoppingListRestoredToast => 'Lista restaurada';

  @override
  String get shoppingListUndoAction => 'Deshacer';

  @override
  String get shoppingListNotFound => 'Lista de compras no encontrada';

  @override
  String get shoppingListCheckedTotalLabel => 'Comprado';

  @override
  String get shoppingListPlannedTotalLabel => 'Total';

  @override
  String get shoppingListAddLimitButton => 'Fijar límite';

  @override
  String shoppingListTotalPlannedValue(Object amount) {
    return 'Total en lista: $amount';
  }

  @override
  String shoppingListLimitExceededBanner(Object amount) {
    return 'Límite superado por $amount';
  }

  @override
  String shoppingListLimitWarningBanner(Object percent, Object remaining) {
    return '$percent% del límite usado · quedan $remaining';
  }

  @override
  String shoppingListLimitRemainingText(Object amount) {
    return 'Restante: $amount';
  }

  @override
  String get shoppingListTransferToExpense => 'Pasar a gasto';

  @override
  String shoppingListTransferWithAmount(Object amount) {
    return 'Pasar a gasto · $amount';
  }

  @override
  String get shoppingListTransferredPrompt => 'Gasto guardado y vinculado';

  @override
  String get shoppingListLinkedExpenseTitle => 'Vinculada a gasto';

  @override
  String get shoppingListSyncAmountAction => 'Actualizar monto del gasto';

  @override
  String get shoppingListLinkedAmountUpdated => 'Monto del gasto actualizado';

  @override
  String get shoppingListUnlinkAction => 'Desvincular';

  @override
  String get shoppingListLinkExistingAction => 'Vincular gasto existente';

  @override
  String get shoppingListNoExpensesToLink =>
      'No hay gastos recientes en esta billetera';

  @override
  String get shoppingListEmptyItemsTitle => 'La lista está vacía';

  @override
  String get shoppingListEmptyItemsSubtitle =>
      'Agrega artículos abajo — el precio es opcional.';

  @override
  String shoppingListCheckedSection(Object count) {
    return 'Comprados ($count)';
  }

  @override
  String get shoppingItemAddHint => 'Agregar artículo...';

  @override
  String get shoppingItemPriceHint => 'Precio';

  @override
  String get shoppingItemEditTitle => 'Editar artículo';

  @override
  String get shoppingItemNameLabel => 'Nombre';

  @override
  String get shoppingItemNameRequired => 'Ingresa el nombre del artículo';

  @override
  String get shoppingItemPriceLabel => 'Precio unitario';

  @override
  String get shoppingListDuplicateAction => 'Duplicar';

  @override
  String get shoppingListDuplicatedToast => 'Lista duplicada';

  @override
  String get shoppingListUncheckAllAction => 'Desmarcar todo';

  @override
  String get shoppingListClearCheckedAction => 'Borrar comprados';

  @override
  String get shoppingListArchivedBanner => 'Lista archivada — solo lectura';

  @override
  String get shoppingItemDeletedToast => 'Artículo eliminado';

  @override
  String get shoppingItemInvalidNumber => 'Ingresa un número válido';

  @override
  String get shoppingItemQuantityLabel => 'Cant.';

  @override
  String shoppingItemLineTotal(Object amount) {
    return 'Total: $amount';
  }

  @override
  String get shoppingListLimitReachedText => 'Límite alcanzado';

  @override
  String get searchListsHint => 'Buscar listas...';

  @override
  String get searchLoansHint => 'Buscar préstamos...';

  @override
  String get searchItemsHint => 'Buscar artículos...';

  @override
  String get searchNothingFound => 'No se encontró nada';

  @override
  String shoppingListCopyTitle(String title) {
    return '$title (copia)';
  }

  @override
  String get shoppingListDeletedToast => 'Lista eliminada';

  @override
  String get shoppingListCheckedClearedToast => 'Artículos marcados eliminados';

  @override
  String get shoppingUnitPcs => 'uds';

  @override
  String get shoppingUnitKg => 'kg';

  @override
  String get shoppingUnitG => 'g';

  @override
  String get shoppingUnitL => 'L';

  @override
  String get shoppingUnitMl => 'ml';

  @override
  String get shoppingUnitPack => 'paq';

  @override
  String get shoppingItemEditPriceHint => 'Editar precio';

  @override
  String get shoppingItemUnitLabel => 'Unidad';

  @override
  String get shoppingListLinkSearchHint => 'Buscar gastos...';

  @override
  String get shoppingItemReorderHint => 'Reordenar artículo';

  @override
  String get loansTitle => 'Préstamos';

  @override
  String get loansEmptyTitle => 'Aún no hay préstamos';

  @override
  String get loansEmptySubtitle =>
      'Controla hipotecas, préstamos de coche, tarjetas de crédito y deudas personales con calendarios de pago.';

  @override
  String get loansEmptyFiltered => 'Nada en esta categoría';

  @override
  String get loansTotalDebt => 'Deuda total';

  @override
  String loansActiveCount(int count) {
    return '$count activos';
  }

  @override
  String get loanMonthlyPayment => 'Cuota mensual';

  @override
  String get loanOwedToMe => 'Me deben';

  @override
  String get loanIOwe => 'Debo';

  @override
  String loanUpcomingPayment(String name) {
    return 'Próximo: $name';
  }

  @override
  String get loanDueToday => 'Pago vence hoy';

  @override
  String loanDueInDays(int days) {
    return 'Vence en $days d.';
  }

  @override
  String get loanFilterAll => 'Todos';

  @override
  String get loanFilterCredits => 'Créditos';

  @override
  String get loanFilterCreditCards => 'Tarjetas';

  @override
  String get loanFilterDebts => 'Deudas';

  @override
  String get loanFilterClosed => 'Cerrados';

  @override
  String get loanFormNewTitle => 'Nuevo préstamo';

  @override
  String get loanFormEditTitle => 'Editar préstamo';

  @override
  String get loanTypeAnnuity => 'Anualidad';

  @override
  String get loanTypeDifferentiated => 'Decreciente';

  @override
  String get loanTypeCreditCard => 'Tarjeta de crédito';

  @override
  String get loanTypePersonalDebt => 'Deuda personal';

  @override
  String get loanFieldName => 'Título';

  @override
  String get loanFieldLender => 'Banco / Prestamista';

  @override
  String get loanFieldPerson => 'Persona';

  @override
  String get loanFieldPrincipal => 'Importe del préstamo';

  @override
  String get loanFieldCreditLimit => 'Límite de crédito';

  @override
  String get loanFieldRemaining => 'Deuda restante';

  @override
  String get loanFieldRate => 'Tasa anual';

  @override
  String get loanReviewTerm =>
      'Se desconoce el plazo original. Confirma el plazo con tu banco tras eliminar el pago.';

  @override
  String get loanFieldTermMonths => 'Plazo (meses)';

  @override
  String get loanFieldPaymentDay => 'Día de pago';

  @override
  String get loanFieldGraceEnd => 'Fin del período de gracia';

  @override
  String get loanFieldGraceDays => 'Período de gracia (días)';

  @override
  String get loanFieldNotes => 'Notas';

  @override
  String get loanValidationName => 'Introduce un título';

  @override
  String get loanValidationAmount => 'Introduce un importe válido';

  @override
  String get loanCreateAction => 'Añadir préstamo';

  @override
  String get loanPayAction => 'Pagar';

  @override
  String get loanAvailableCredit => 'Disponible';

  @override
  String get loanClosedBadge => 'Cerrado';

  @override
  String get loanArchiveAction => 'Marcar como cerrado';

  @override
  String get loanRestoreAction => 'Reabrir';

  @override
  String get loanPaidLabel => 'Pagado';

  @override
  String get loanOverpaymentRemaining => 'Intereses restantes';

  @override
  String get loanNextPaymentDate => 'Próximo pago';

  @override
  String get loanPaymentRegular => 'Regular';

  @override
  String get loanPaymentEarly => 'Anticipado';

  @override
  String get loanPrincipalPart => 'Capital';

  @override
  String get loanInterestPart => 'Intereses';

  @override
  String get loanStrategyReduceTerm => 'Reducir plazo';

  @override
  String get loanStrategyReducePayment => 'Reducir cuota';

  @override
  String get loanSavedInterest => 'Intereses ahorrados';

  @override
  String get loanMonthsSaved => 'Meses ahorrados';

  @override
  String get loanNewMonthlyPayment => 'Nueva cuota mensual';

  @override
  String get loanCreateTransaction => 'Crear transacción en cartera';

  @override
  String get loanScheduleTab => 'Calendario';

  @override
  String get loanHistoryTab => 'Historial';

  @override
  String get loanNoSchedule => 'No hay pagos programados';

  @override
  String get loanNoPayments => 'Aún no hay pagos registrados';

  @override
  String get loanSaveAction => 'Guardar';

  @override
  String get loanEditAction => 'Editar';

  @override
  String get loanDeleteAction => 'Eliminar';

  @override
  String loanOverdueDays(int days) {
    return 'Vencido hace $days d.';
  }

  @override
  String get loanNotFound => 'Préstamo no encontrado';

  @override
  String get loanFieldStartDate => 'Fecha de inicio';

  @override
  String get loanValidationRemainingExceedsPrincipal =>
      'El restante no puede superar el principal';

  @override
  String get loanValidationTerm => 'Introduce un plazo de 1 a 600 meses';

  @override
  String get loanValidationRate => 'Introduce una tasa del 0 al 999 %';

  @override
  String get loanPaymentExceedsBalance =>
      'El capital supera la deuda pendiente';

  @override
  String get loanAddCard => 'Añadir tarjeta';

  @override
  String get loanAddDebt => 'Añadir deuda';

  @override
  String get loanDebtAmount => 'Importe de la deuda';

  @override
  String get loanReceiveAction => 'Recibir';

  @override
  String get transferFullBalance => 'Saldo total';

  @override
  String get loanPaymentDate => 'Fecha de pago';

  @override
  String loanWalletAmountHint(String amount) {
    return 'Cartera: $amount';
  }

  @override
  String get loanCategoryCredit => 'Préstamo';

  @override
  String get loanSchemeAnnuityHint => 'Cuotas mensuales iguales';

  @override
  String get loanSchemeDifferentiatedHint => 'Las cuotas disminuyen cada mes';

  @override
  String get loanSectionMain => 'Básicos';

  @override
  String get loanSectionTerms => 'Condiciones';

  @override
  String get loanSectionSchedule => 'Calendario y cartera';

  @override
  String get loanNotSet => 'No establecido';

  @override
  String loanPaymentDayValue(int day) {
    return 'Día $day';
  }

  @override
  String get loanTotalInterest => 'Intereses totales';

  @override
  String get shoppingNoWallet => 'Sin cartera';

  @override
  String get loanFullPrincipal => 'Todo el capital';

  @override
  String get loanBalanceAfterPayment => 'Saldo tras el pago';

  @override
  String get clearAmount => 'Borrar importe';

  @override
  String get shopProduce => 'Frutas y verduras';

  @override
  String get shopDairy => 'Lácteos';

  @override
  String get shopMeat => 'Carne y pescado';

  @override
  String get shopDrinks => 'Bebidas';

  @override
  String get shopPantry => 'Despensa';

  @override
  String get shopHousehold => 'Hogar';

  @override
  String get shopOther => 'Otros';

  @override
  String get shopAdd => 'Añadir';

  @override
  String get shopMilk => 'Leche';

  @override
  String get shopBread => 'Pan';

  @override
  String get shopEggs => 'Huevos';

  @override
  String get shopRice => 'Arroz';

  @override
  String get shopPasta => 'Pasta';

  @override
  String get shopOil => 'Aceite';

  @override
  String get shopSoap => 'Jabón';

  @override
  String get shopDetergent => 'Detergente';

  @override
  String get shopBags => 'Bolsas de basura';

  @override
  String get shopWater => 'Agua';

  @override
  String get shopSnacks => 'Aperitivos';

  @override
  String get shopWipes => 'Toallitas';

  @override
  String get undoDeleted => 'Eliminado';

  @override
  String get undoArchived => 'Archivado';

  @override
  String get undoRestored => 'Restaurado';

  @override
  String get shopBulk => 'Añadir varios productos';

  @override
  String get shopLiteral => 'Conservar nombres';

  @override
  String get shopMerge => 'Aumentar cantidad';

  @override
  String get shopMissing => 'Sin precio';

  @override
  String get shopPlan => 'Plan';

  @override
  String get shopForecast => 'Diferencia';

  @override
  String get shopActual => 'Precio unitario real';

  @override
  String get shopMode => 'Modo de compra';

  @override
  String get shopFinish => 'Finalizar compra';

  @override
  String get shopMove => 'Mover pendientes a una lista nueva';

  @override
  String get shopTemplate => 'Plantilla';

  @override
  String get shopRefresh => 'Actualizar precios';

  @override
  String get shopHistory => 'Historial de precios';

  @override
  String get shopPin => 'Favorito';

  @override
  String get shopClear => 'Borrar sugerencias y favoritos';

  @override
  String get shopBarcode => 'Código de barras';

  @override
  String get shopReceipt => 'Recibo';

  @override
  String get shopScanError => 'No se pudo leer la foto';

  @override
  String get shopManual => 'Manual';

  @override
  String get shopRecent => 'Recientes';

  @override
  String get shopFrequent => 'Frecuentes';

  @override
  String get periodLastYear => 'El año pasado';

  @override
  String get profileCurrencyAndRates => 'Moneda y tasas';

  @override
  String get profileSecurity => 'Seguridad';

  @override
  String get shopCamera => 'Cámara';

  @override
  String get shopGallery => 'Archivo';

  @override
  String get planFree => 'Disponible este mes';

  @override
  String get planDaily => 'Por día';

  @override
  String get planGoals => 'Metas de ahorro';

  @override
  String get planTarget => 'Importe objetivo';

  @override
  String get planDeposit => 'Reservar';

  @override
  String get planRelease => 'Liberar';

  @override
  String get planDue => 'Fecha objetivo';

  @override
  String get planNote =>
      'Estimación para esta cuenta sin ingresos futuros. Revisa duplicados entre gastos recurrentes y préstamos en la misma moneda.';

  @override
  String get planRemove => '¿Eliminar la meta y liberar el ahorro?';

  @override
  String get planPin => 'Fijar plantilla';

  @override
  String get planUnpin => 'Desfijar plantilla';

  @override
  String get planChange => 'Cambio respecto al período anterior';

  @override
  String get planLargest => 'Mayor cambio';

  @override
  String get planLeft => 'Restante';

  @override
  String get uxMore => 'Más';

  @override
  String get uxNav => 'Barra inferior';

  @override
  String get uxHow => '¿Cómo se calcula?';

  @override
  String get uxShort => 'Faltan';

  @override
  String get uxOver => 'Exceso';

  @override
  String get uxCreate => 'Crear meta';

  @override
  String get uxLimit => 'Disponible para mover';

  @override
  String get uxExtra => 'Supera el saldo disponible. ¿Continuar?';

  @override
  String get uxAgain => 'Guardar y añadir otra';

  @override
  String get uxDraft => '¿Recuperar borrador?';

  @override
  String get uxOpening => 'Saldo inicial';

  @override
  String get uxSkip => 'Omitir';

  @override
  String get uxBackup => 'Última copia';

  @override
  String get uxLargest => 'Mayor gasto';

  @override
  String get uxHint =>
      'Mantén + para ver atajos. Desliza a la derecha para repetir.';

  @override
  String get uxAfter => 'Tras la compra';

  @override
  String get uxTrack => '¿Qué quieres controlar?';

  @override
  String get uxFail => 'No se pudo guardar. Vuelve a intentarlo.';

  @override
  String get uxFinish => '¡Meta alcanzada!';

  @override
  String get uxNew => 'Nuevo en este período';

  @override
  String get uxGoalsEmpty =>
      'Crea una meta y aparta dinero sin cambiar el saldo de la cuenta.';

  @override
  String get uxChart => 'Cambiar gráfico';

  @override
  String get uxSaved => 'Operación guardada';

  @override
  String get uxRise => 'Los gastos aumentaron en';

  @override
  String get uxFall => 'Los gastos bajaron en';

  @override
  String get uxNoBackup => 'Aún no hay copias';

  @override
  String get walletCurrencyLocked =>
      'Esta cartera ya tiene datos. Para usar otra moneda, crea una cartera y transfiere el dinero.';

  @override
  String get monthPlanTitle => 'Plan mensual';

  @override
  String get missedTransactions => 'Transacciones pendientes';

  @override
  String get hideKeypad => 'Ocultar teclado';
}
