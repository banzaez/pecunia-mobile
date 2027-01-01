// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get betweenWallets => 'Между счетами';

  @override
  String get shoppingAfterAll => 'Остаток с учётом всего списка';

  @override
  String get loanUsed => 'Использовано';

  @override
  String get yes => 'Да';

  @override
  String get no => 'Нет';

  @override
  String get bottomSheetClose => 'Закрыть';

  @override
  String get light => 'Светлая';

  @override
  String get dark => 'Тёмная';

  @override
  String get homeButtonIncome => 'Доход';

  @override
  String get homeButtonExpense => 'Расход';

  @override
  String get profileTitle => 'Настройки';

  @override
  String get profileTheme => 'Тема';

  @override
  String get profileMainCurrency => 'Основная валюта';

  @override
  String get profileSupport => 'Поддержка';

  @override
  String get profileEdit => 'Редактировать';

  @override
  String get settingWalletTitleAdd => 'Создать кошелёк';

  @override
  String get settingWalletTitleUpdate => 'Настройки текущего кошелька';

  @override
  String get settingWalletName => 'Название*';

  @override
  String get settingWalletDescription => 'Примечание';

  @override
  String get settingWalletCurrency => 'Валюта*';

  @override
  String get settingWalletShowBalance => 'Показывать баланс на главной';

  @override
  String get settingWalletIsRoundUp => 'Округлять суммы до целых';

  @override
  String get settingWalletButtonAdd => 'Добавить кошелёк';

  @override
  String get settingWalletButtonSave => 'Сохранить';

  @override
  String get settingWalletErrorName => 'Введите название';

  @override
  String get settingWalletErrorCurrency => 'Выберите валюту';

  @override
  String get walletItemName => 'название';

  @override
  String get walletItemDescription => 'примечание';

  @override
  String get currentWalletBottomTitle => 'Ваши кошельки';

  @override
  String get tranItemToday => 'сегодня';

  @override
  String get tranItemYesterday => 'вчера';

  @override
  String get tranItemIncome => 'доходы от';

  @override
  String get tranItemExpense => 'расходы на';

  @override
  String get tranItemErrorAmount => 'Введите сумму';

  @override
  String get tranItemErrorCategory => 'Выберите категорию';

  @override
  String get dialogDeleteTitle => 'Подтвердите';

  @override
  String get dialogDeleteContent =>
      'Вы уверены, что хотите удалить этот элемент?';

  @override
  String get dialogDeleteDelete => 'Удалить';

  @override
  String get dialogDeleteCancel => 'Отменить';

  @override
  String get analyticsTitle => 'Аналитика';

  @override
  String get analyticsCategoryItemCount => 'транзакций';

  @override
  String analyticsCategoryPeriod(String period) {
    return '$period';
  }

  @override
  String analyticsCategoryEmpty(String period) {
    return 'Нет аналитики за период $period';
  }

  @override
  String get analyticsCategoryEmptyDesc =>
      'Добавьте транзакции или выберите другой период для построения детальных графиков аналитики.';

  @override
  String get analyticsIncome => 'Доходы';

  @override
  String get analyticsExpenses => 'Расходы';

  @override
  String get analyticsTotal => 'Суммарно';

  @override
  String get analyticsTurnover => 'Общий оборот';

  @override
  String get analyticsTotalPeriod => 'Итого';

  @override
  String get walletFieldEmpty => 'Выберите кошелёк';

  @override
  String get transferTitle => 'Перевод между кошельками';

  @override
  String get transferAmount => 'Сумма';

  @override
  String get transferExchangeRate => 'Обменный курс';

  @override
  String get transferTotal => 'Итого';

  @override
  String get transferDone => 'Готово';

  @override
  String get transferErrorWallet => 'Выберите разные кошельки';

  @override
  String transferDescription(String from, String to, String rate) {
    return 'перевод с $from на $to, обменный курс $rate';
  }

  @override
  String get from => 'Откуда';

  @override
  String get to => 'Куда';

  @override
  String get rfcSalary => 'Зарплата';

  @override
  String get rfcBonuses => 'Бонусы';

  @override
  String get rfcGifts => 'Подарки';

  @override
  String get rfcSales => 'Продажи';

  @override
  String get rfcInvestments => 'Инвестиции';

  @override
  String get rfcRent => 'Аренда';

  @override
  String get rfcFreelance => 'Фриланс';

  @override
  String get rfcDividends => 'Дивиденды';

  @override
  String get rfcTaxRefunds => 'Возврат налогов';

  @override
  String get rfcCashback => 'Кэшбэк';

  @override
  String get rfcOtherIncome => 'Другие доходы';

  @override
  String get rfcFoodAndDrinks => 'Еда и напитки';

  @override
  String get rfcGroceries => 'Продукты';

  @override
  String get rfcRestaurantsAndCafes => 'Рестораны и кафе';

  @override
  String get rfcTransport => 'Транспорт';

  @override
  String get rfcPublicTransport => 'Общественный транспорт';

  @override
  String get rfcPrivateTransport => 'Частный транспорт';

  @override
  String get rfcFuel => 'Топливо';

  @override
  String get rfcParking => 'Парковка';

  @override
  String get rfcHousing => 'Жилищные расходы';

  @override
  String get rfcRentExpenses => 'Аренда';

  @override
  String get rfcMortgage => 'Ипотека';

  @override
  String get rfcUtilities => 'Коммунальные услуги';

  @override
  String get rfcRepairsAndMaintenance => 'Ремонт и обслуживание';

  @override
  String get rfcClothingAndFootwear => 'Одежда и обувь';

  @override
  String get rfcHealth => 'Здоровье';

  @override
  String get rfcMedicine => 'Медицина';

  @override
  String get rfcInsurance => 'Страхование';

  @override
  String get rfcDoctorVisits => 'Визиты к врачу';

  @override
  String get rfcEntertainment => 'Развлечения';

  @override
  String get rfcMoviesAndTheater => 'Фильмы и театр';

  @override
  String get rfcTravelAndVacations => 'Путешествия и отпуска';

  @override
  String get rfcHobbies => 'Хобби';

  @override
  String get rfcSportsAndFitness => 'Спорт и фитнес';

  @override
  String get rfcGymMemberships => 'Абонементы в спортзал';

  @override
  String get rfcSportsEvents => 'Спортивные события';

  @override
  String get rfcEducation => 'Образование';

  @override
  String get rfcCoursesAndTraining => 'Курсы и тренинги';

  @override
  String get rfcLearningMaterials => 'Учебные материалы';

  @override
  String get rfcLoansAndDebts => 'Займы и долги';

  @override
  String get rfcLoanPayments => 'Погашение займов';

  @override
  String get rfcLoanInterest => 'Проценты по займам';

  @override
  String get rfcPets => 'Домашние животные';

  @override
  String get rfcFoodAndCare => 'Питание и уход';

  @override
  String get rfcVeterinary => 'Ветеринар';

  @override
  String get rfcGiftsAndCharity => 'Подарки и помощь';

  @override
  String get rfcInternetAndCommunication => 'Интернет и связь';

  @override
  String get rfcPersonalExpenses => 'Личные расходы';

  @override
  String get rfcInvestmentsExpenses => 'Инвестиции';

  @override
  String get rfcOtherExpenses => 'Другие расходы';

  @override
  String get rfcTransfer => 'Перевод';

  @override
  String get rfcAuto => 'Авто';

  @override
  String get rfcAutoFuel => 'Топливо';

  @override
  String get rfcAutoMaintenance => 'Техническое обслуживание';

  @override
  String get rfcAutoInsurance => 'Страховка';

  @override
  String get rfcAutoRepairs => 'Ремонт';

  @override
  String get rfcAutoParking => 'Парковка';

  @override
  String get rfcAutoCarTolls => 'Дорожные сборы';

  @override
  String get rfcAutoCarWash => 'Мойка автомобиля';

  @override
  String get rfcAutoTires => 'Шины';

  @override
  String get rfcAutoRegistration => 'Регистрация';

  @override
  String get settingTranTitle => 'Редактирование';

  @override
  String get settingTranTitleNew => 'Новая операция';

  @override
  String get settingTranSave => 'Сохранить';

  @override
  String get settingTranIncome => 'Доход';

  @override
  String get settingTranExpenses => 'Расход';

  @override
  String get settingTranDescription => 'Примечание';

  @override
  String get totalSum => 'Текущий баланс';

  @override
  String get incomesSum => 'Доходы';

  @override
  String get expensesSum => 'Расходы';

  @override
  String get backupTitle => 'Архивация и восстановление';

  @override
  String get backupButton => 'Архивация и восстановление';

  @override
  String get backupFilename => 'Имя файла';

  @override
  String get backupSize => 'Размер';

  @override
  String get backupArchiving => 'Создать резервную копию';

  @override
  String get backupRecovery => 'Восстановить из копии';

  @override
  String get walletsTitle => 'Мои кошельки';

  @override
  String get walletsButton => 'Мои кошельки';

  @override
  String get transactionsTitle => 'Транзакции';

  @override
  String get error => 'Ошибка';

  @override
  String get success => 'Успешно';

  @override
  String get backupSavedSuccess => 'Резервная копия успешно сохранена';

  @override
  String get backupRestoredSuccess => 'Данные успешно восстановлены';

  @override
  String get backupCancelled => 'Сохранение резервной копии отменено';

  @override
  String get backupErrorMsg =>
      'Выбранный файл не является корректной резервной копией Pecunia';

  @override
  String get backupRestoreConfirmTitle => 'Восстановить данные?';

  @override
  String get backupRestoreConfirmContent =>
      'Текущие данные будут полностью заменены выбранной резервной копией. Это действие нельзя отменить.';

  @override
  String get appLockTitle => 'Приложение заблокировано';

  @override
  String get appLockSubtitle => 'Разблокируйте, чтобы открыть финансы';

  @override
  String get appLockPinLabel => 'PIN';

  @override
  String get appLockPinError => 'Неверный PIN';

  @override
  String get appLockUnlock => 'Разблокировать';

  @override
  String get appLockUseBiometric => 'Использовать биометрию';

  @override
  String get appLockBiometricReason => 'Разблокировать Pecunia';

  @override
  String get appLockEnable => 'Блокировка приложения';

  @override
  String get appLockSetPinTitle => 'Задайте PIN';

  @override
  String get appLockSetPinContent => 'Выберите PIN не короче 4 цифр';

  @override
  String get appLockSavePin => 'Сохранить PIN';

  @override
  String get appLockBiometricEnable => 'Вход по биометрии';

  @override
  String get appLockChangePin => 'Изменить PIN';

  @override
  String get appLockChangePinTitle => 'Изменить PIN';

  @override
  String get appLockBiometricError => 'Не удалось подтвердить биометрию';

  @override
  String get labelSubcategory => 'Подкатегория';

  @override
  String get startupErrorTitle => 'Не удалось запустить приложение';

  @override
  String get startupErrorRetry => 'Повторить';

  @override
  String get dataLoadError => 'Не удалось загрузить данные';

  @override
  String get routeErrorTitle => 'Страница не найдена';

  @override
  String get routeErrorHome => 'На главную';

  @override
  String get walletDeleteLastError => 'Нельзя удалить последний кошелёк';

  @override
  String get monthlySummary => 'Сводка за месяц';

  @override
  String get searchPlaceholder => 'Поиск по описанию, категории или сумме...';

  @override
  String get emptySearchTitle => 'Ничего не найдено';

  @override
  String get emptySearchDesc =>
      'Попробуйте изменить поисковый запрос или сбросить фильтры.';

  @override
  String get emptyTransactionsTitle => 'Транзакции отсутствуют';

  @override
  String get emptyTransactionsDesc =>
      'В этой категории за выбранный период не найдено ни одной операции.';

  @override
  String get totalForPeriod => 'Всего за период';

  @override
  String get dateToday => 'Сегодня';

  @override
  String get dateTomorrow => 'Завтра';

  @override
  String get timeLabel => 'Время';

  @override
  String get dateYesterday => 'Вчера';

  @override
  String get emptyHistoryTitle => 'История пуста';

  @override
  String get emptyHistoryDesc =>
      'Здесь будут отображаться ваши недавние транзакции по этому кошельку.';

  @override
  String get profileDonate => 'Поддержать проект';

  @override
  String get donateTitle => 'Поддержка проекта';

  @override
  String get donateThanks => 'Спасибо за использование Pecunia!';

  @override
  String get donateDescription =>
      'Если вам нравится приложение, вы можете поддержать автора с помощью доната или написать свои отзывы и пожелания на почту.';

  @override
  String get donateContactAuthor => 'Связаться с автором';

  @override
  String get donateCrypto => 'Донат криптовалютой';

  @override
  String get donateCopied => 'Адрес скопирован в буфер обмена';

  @override
  String get categoriesTitle => 'Категории';

  @override
  String get categoriesButton => 'Категории';

  @override
  String get categoriesCustomSection => 'Мои категории';

  @override
  String get categoriesBuiltInSection => 'Встроенные категории';

  @override
  String get categoriesAdd => 'Новая категория';

  @override
  String get categoriesAddSubcategory => 'Новая подкатегория';

  @override
  String get categoriesEdit => 'Редактировать категорию';

  @override
  String get categoriesEditSubcategory => 'Редактировать подкатегорию';

  @override
  String get categoriesNameHint => 'Название категории';

  @override
  String get categoriesNameEmptyError => 'Введите название категории';

  @override
  String get categoriesIconLabel => 'Иконка';

  @override
  String get categoriesArchive => 'В архив';

  @override
  String get categoriesRestore => 'Восстановить';

  @override
  String get categoriesArchivedBadge => 'В архиве';

  @override
  String get categoriesShowArchived => 'Показать архив';

  @override
  String get categoriesEmptyCustom => 'Пользовательских категорий пока нет';

  @override
  String get homeButtonTransfer => 'Перевод';

  @override
  String get profileLanguage => 'Язык';

  @override
  String get profileAppearance => 'Оформление';

  @override
  String get profileManagement => 'Управление';

  @override
  String get profileAbout => 'О приложении';

  @override
  String get themeSystem => 'Система';

  @override
  String get analyticsPeriodYear => 'Год';

  @override
  String get analyticsPeriodMonth => 'Месяц';

  @override
  String get analyticsPeriodDay => 'День';

  @override
  String get analyticsPrevPeriod => 'Предыдущий период';

  @override
  String get analyticsNextPeriod => 'Следующий период';

  @override
  String transactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count транзакций',
      few: '$count транзакции',
      one: '$count транзакция',
    );
    return '$_temp0';
  }

  @override
  String get transferNeedTwoWallets =>
      'Для перевода нужно минимум два кошелька';

  @override
  String get swapWallets => 'Поменять кошельки местами';

  @override
  String get transferRateDirection => 'Изменить направление курса';

  @override
  String get backupDescription =>
      'Сохраните копию базы данных на устройство или восстановите данные из файла .db.';

  @override
  String get backupRestoreConfirmAction => 'Восстановить';

  @override
  String get balanceHidden => 'Скрыто';

  @override
  String get categoryHide => 'Скрыть категорию';

  @override
  String get categoryShow => 'Показать категорию';

  @override
  String get walletEdit => 'Редактировать кошелёк';

  @override
  String get searchClear => 'Очистить поиск';

  @override
  String get navHome => 'Главная';

  @override
  String get periodThisMonth => 'Этот месяц';

  @override
  String get periodLastMonth => 'Прошлый';

  @override
  String get periodCustom => 'Период';

  @override
  String get categoryAddShort => 'Добавить';

  @override
  String get transactionDeleted => 'Операция удалена';

  @override
  String get undoAction => 'Отменить';

  @override
  String analyticsVsPrevious(String delta) {
    return '$delta к пред. периоду';
  }

  @override
  String get analyticsAllWallets => 'Все кошельки';

  @override
  String budgetDialogTitle(String category) {
    return 'Лимит на месяц: $category';
  }

  @override
  String get budgetMonthlyLimit => 'Месячный лимит';

  @override
  String get budgetClear => 'Убрать';

  @override
  String get backupWrongPassword => 'Неверный пароль резервной копии';

  @override
  String get backupPasswordCreateTitle => 'Пароль для резервной копии';

  @override
  String get backupPasswordCreateHint =>
      'Введите пароль. Он понадобится для восстановления копии на другом устройстве или после переустановки.';

  @override
  String get backupPasswordRestoreTitle => 'Пароль резервной копии';

  @override
  String get backupPasswordRestoreHint =>
      'Введите пароль, указанный при создании этой резервной копии.';

  @override
  String get backupPasswordLabel => 'Пароль';

  @override
  String get backupPasswordConfirmLabel => 'Подтвердите пароль';

  @override
  String get backupPasswordEmptyError => 'Введите пароль';

  @override
  String get backupPasswordMismatchError => 'Пароли не совпадают';

  @override
  String get backupPasswordSubmit => 'Продолжить';

  @override
  String get tranRepeatLabel => 'Повтор';

  @override
  String get tranRepeatNone => 'Без повтора';

  @override
  String get tranRepeatWeekly => 'Еженедельно';

  @override
  String get tranRepeatMonthly => 'Ежемесячно';

  @override
  String budgetWarningAlert(String category, int percent) {
    return 'Бюджет «$category» достигнут на $percent%';
  }

  @override
  String budgetExceededAlert(String category, int percent) {
    return 'Бюджет «$category» превышен ($percent%)';
  }

  @override
  String get backupExportCsv => 'Экспорт в CSV';

  @override
  String get recurringTitle => 'Регулярные операции';

  @override
  String get recurringEmptyTitle => 'Нет регулярных операций';

  @override
  String get recurringEmptySubtitle =>
      'Добавьте расписание для подписок, аренды или зарплаты';

  @override
  String get recurringAdd => 'Новое правило';

  @override
  String get recurringEdit => 'Редактировать правило';

  @override
  String get recurringPause => 'Пауза';

  @override
  String get recurringResume => 'Возобновить';

  @override
  String get recurringPaused => 'На паузе';

  @override
  String recurringNextRun(String date) {
    return 'Следующая: $date';
  }

  @override
  String get currencyRatesTitle => 'Курсы валют';

  @override
  String get currencyRatesSubtitle =>
      'Используются для пересчёта балансов в основную валюту';

  @override
  String currencyRatesBaseInfo(String currency) {
    return 'Основная валюта: $currency';
  }

  @override
  String get currencyRatesActiveSection => 'Валюты кошельков и свои';

  @override
  String get currencyRatesOtherSection => 'Другие валюты';

  @override
  String get currencyRatesCustomBadge => 'Свой';

  @override
  String currencyRatesEditTitle(String from, String to) {
    return 'Курс $from к $to';
  }

  @override
  String get currencyRatesUseDefault => 'По умолчанию';

  @override
  String get currencyRatesResetAll => 'Сбросить все';

  @override
  String get currencyRatesResetConfirm =>
      'Сбросить все пользовательские курсы к значениям по умолчанию?';

  @override
  String get currencyRatesAdd => 'Добавить валюту';

  @override
  String get backupImportCsv => 'Импорт CSV';

  @override
  String get backupImportCsvAction => 'Импортировать';

  @override
  String get backupCsvEmpty => 'В CSV не найдено корректных операций';

  @override
  String backupCsvPreviewCount(int count) {
    return 'Операций к импорту: $count';
  }

  @override
  String backupCsvPreviewNewWallets(String wallets) {
    return 'Будут созданы кошельки: $wallets';
  }

  @override
  String backupCsvPreviewSkipped(int count) {
    return 'Пропущено строк с ошибками: $count';
  }

  @override
  String backupCsvImported(int count) {
    return 'Импортировано операций: $count';
  }

  @override
  String get walletLabel => 'Кошелёк';

  @override
  String get currencyRatesSourceSection => 'Источник курсов';

  @override
  String get currencyRatesSourceFawaz => 'Fawaz Ahmed API';

  @override
  String get currencyRatesSourceFawazDesc =>
      'jsDelivr CDN · 150+ валют, ежедневно';

  @override
  String get currencyRatesSourceExchangeRate => 'ExchangeRate-API';

  @override
  String get currencyRatesSourceExchangeRateDesc =>
      'Open Access · 150+ валют, ежедневно';

  @override
  String get currencyRatesSourceManual => 'Вручную (оффлайн)';

  @override
  String get currencyRatesSourceManualDesc =>
      'Без запросов в сеть, встроенные и свои курсы';

  @override
  String get currencyRatesUpdating => 'Обновление курсов...';

  @override
  String currencyRatesUpdatedAt(String date) {
    return 'Обновлено: $date';
  }

  @override
  String get currencyRatesNeverUpdated => 'Ещё не обновлялось';

  @override
  String get currencyRatesOfflineHint => 'Автообновление отключено';

  @override
  String get currencyRatesUpdateNow => 'Обновить';

  @override
  String get currencyRatesRetry => 'Повторить';

  @override
  String get currencyRatesUpdateError =>
      'Не удалось обновить курсы. Используется кэш.';

  @override
  String currencyRatesFallbackNotice(String source) {
    return 'Обновлено через резервный источник ($source)';
  }

  @override
  String get currencyRatesApiBadge => 'API';

  @override
  String get currencyRatesAttribution => 'Курсы от ExchangeRate-API';

  @override
  String currencyRatesMarketHint(String from, String rate, String to) {
    return 'Рыночный курс: 1 $from = $rate $to';
  }

  @override
  String transferDescriptionSameCurrency(String from, String to) {
    return 'перевод с $from на $to';
  }

  @override
  String get currencyRatesUpdateErrorNoCache =>
      'Не удалось обновить курсы. Используются встроенные курсы.';

  @override
  String get currencyRatesInvalidError => 'Введите корректный курс';

  @override
  String get currencyRatesNoRateBadge => 'Нет курса';

  @override
  String currencyRatesDefaultHint(String from, String rate, String to) {
    return 'Встроенный курс: 1 $from = $rate $to';
  }

  @override
  String get resetFilters => 'Сбросить фильтры';

  @override
  String get appLockDelay => 'Автоблокировка';

  @override
  String get appLockDelayImmediate => 'Сразу';

  @override
  String appLockDelaySeconds(int seconds) {
    return '$seconds сек';
  }

  @override
  String appLockDelayMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get walletEditTooltip => 'Редактировать кошелёк';

  @override
  String get dateRangeLast7Days => 'За 7 дней';

  @override
  String get dateRangeLast30Days => 'За 30 дней';

  @override
  String get dateRangeThisYear => 'Этот год';

  @override
  String get datePickerSelectRange => 'Выберите период';

  @override
  String get datePickerSelectDate => 'Выберите дату';

  @override
  String get datePickerApply => 'Применить';

  @override
  String get listsTitle => 'Списки';

  @override
  String get shoppingListsTitle => 'Списки покупок';

  @override
  String get listsPlaceholderSubtitle => 'Здесь скоро появятся списки покупок.';

  @override
  String get shoppingListsActiveTab => 'Активные';

  @override
  String get shoppingListsArchiveTab => 'Архив';

  @override
  String get shoppingListsEmptyTitle => 'Списков пока нет';

  @override
  String get shoppingListsEmptySubtitle =>
      'Создайте список, чтобы отмечать покупки, следить за лимитом и переносить итог в расход.';

  @override
  String get shoppingListsArchiveEmptyTitle => 'Архив пуст';

  @override
  String get shoppingListsArchiveEmptySubtitle =>
      'Здесь появятся завершённые и отправленные в архив списки.';

  @override
  String get shoppingListCreateTitle => 'Новый список';

  @override
  String get shoppingListEditTitle => 'Редактировать список';

  @override
  String get shoppingListNameLabel => 'Название списка';

  @override
  String get shoppingListNameHint => 'Например, Продукты';

  @override
  String get shoppingListTitleRequired => 'Введите название списка';

  @override
  String get shoppingListLimitLabel => 'Лимит';

  @override
  String get shoppingListLimitHint => 'Необязательно';

  @override
  String get shoppingListWalletLabel => 'Кошелёк';

  @override
  String shoppingListBoughtProgress(Object checked, Object total) {
    return 'Куплено $checked из $total';
  }

  @override
  String get shoppingListEditAction => 'Изменить';

  @override
  String get shoppingListArchiveAction => 'В архив';

  @override
  String get shoppingListRestoreAction => 'Восстановить';

  @override
  String get shoppingListLinkedBadge => 'В расходах';

  @override
  String shoppingProjectedOverage(Object amount) {
    return 'По плану сверх лимита $amount';
  }

  @override
  String shoppingListLimitExceededShort(Object amount) {
    return 'Превышение $amount';
  }

  @override
  String shoppingListLimitWarningShort(Object percent) {
    return '$percent% лимита';
  }

  @override
  String get shoppingListArchivedToast => 'Список отправлен в архив';

  @override
  String get shoppingListRestoredToast => 'Список восстановлен';

  @override
  String get shoppingListUndoAction => 'Отменить';

  @override
  String get shoppingListNotFound => 'Список покупок не найден';

  @override
  String get shoppingListCheckedTotalLabel => 'Куплено';

  @override
  String get shoppingListPlannedTotalLabel => 'Всего по списку';

  @override
  String get shoppingListAddLimitButton => 'Задать лимит';

  @override
  String shoppingListTotalPlannedValue(Object amount) {
    return 'Всего по списку: $amount';
  }

  @override
  String shoppingListLimitExceededBanner(Object amount) {
    return 'Лимит превышен на $amount';
  }

  @override
  String shoppingListLimitWarningBanner(Object percent, Object remaining) {
    return 'Использовано $percent% лимита · осталось $remaining';
  }

  @override
  String shoppingListLimitRemainingText(Object amount) {
    return 'Осталось до лимита: $amount';
  }

  @override
  String get shoppingListTransferToExpense => 'Перенести в расход';

  @override
  String shoppingListTransferWithAmount(Object amount) {
    return 'Перенести в расход · $amount';
  }

  @override
  String get shoppingListTransferredPrompt =>
      'Расход сохранён и привязан к списку';

  @override
  String get shoppingListLinkedExpenseTitle => 'Привязано к расходу';

  @override
  String get shoppingListSyncAmountAction => 'Обновить сумму в расходе';

  @override
  String get shoppingListLinkedAmountUpdated => 'Сумма расхода обновлена';

  @override
  String get shoppingListUnlinkAction => 'Отвязать';

  @override
  String get shoppingListLinkExistingAction => 'Привязать существующий расход';

  @override
  String get shoppingListNoExpensesToLink =>
      'В этом кошельке пока нет расходов';

  @override
  String get shoppingListEmptyItemsTitle => 'Список пуст';

  @override
  String get shoppingListEmptyItemsSubtitle =>
      'Добавьте товары ниже — цену можно указать позже.';

  @override
  String shoppingListCheckedSection(Object count) {
    return 'Куплено ($count)';
  }

  @override
  String get shoppingItemAddHint => 'Добавить товар...';

  @override
  String get shoppingItemPriceHint => 'Цена';

  @override
  String get shoppingItemEditTitle => 'Товар';

  @override
  String get shoppingItemNameLabel => 'Название';

  @override
  String get shoppingItemNameRequired => 'Введите название товара';

  @override
  String get shoppingItemPriceLabel => 'Цена за единицу';

  @override
  String get shoppingListDuplicateAction => 'Дублировать';

  @override
  String get shoppingListDuplicatedToast => 'Список дублирован';

  @override
  String get shoppingListUncheckAllAction => 'Снять все отметки';

  @override
  String get shoppingListClearCheckedAction => 'Удалить купленные';

  @override
  String get shoppingListArchivedBanner => 'Список в архиве — только просмотр';

  @override
  String get shoppingItemDeletedToast => 'Товар удалён';

  @override
  String get shoppingItemInvalidNumber => 'Введите корректное число';

  @override
  String get shoppingItemQuantityLabel => 'Кол-во';

  @override
  String shoppingItemLineTotal(Object amount) {
    return 'Итого: $amount';
  }

  @override
  String get shoppingListLimitReachedText => 'Лимит достигнут';

  @override
  String get searchListsHint => 'Поиск списков...';

  @override
  String get searchLoansHint => 'Поиск кредитов...';

  @override
  String get searchItemsHint => 'Поиск товаров...';

  @override
  String get searchNothingFound => 'Ничего не найдено';

  @override
  String shoppingListCopyTitle(String title) {
    return '$title (копия)';
  }

  @override
  String get shoppingListDeletedToast => 'Список удалён';

  @override
  String get shoppingListCheckedClearedToast => 'Купленные товары удалены';

  @override
  String get shoppingUnitPcs => 'шт';

  @override
  String get shoppingUnitKg => 'кг';

  @override
  String get shoppingUnitG => 'г';

  @override
  String get shoppingUnitL => 'л';

  @override
  String get shoppingUnitMl => 'мл';

  @override
  String get shoppingUnitPack => 'упак';

  @override
  String get shoppingItemEditPriceHint => 'Изменить цену';

  @override
  String get shoppingItemUnitLabel => 'Единица';

  @override
  String get shoppingListLinkSearchHint => 'Поиск расходов...';

  @override
  String get shoppingItemReorderHint => 'Переместить товар';

  @override
  String get loansTitle => 'Кредиты';

  @override
  String get loansEmptyTitle => 'Кредитов и долгов нет';

  @override
  String get loansEmptySubtitle =>
      'Ведите учёт ипотеки, кредитов, кредитных карт и личных долгов с графиком платежей.';

  @override
  String get loansEmptyFiltered => 'В этой категории ничего нет';

  @override
  String get loansTotalDebt => 'Общий долг';

  @override
  String loansActiveCount(int count) {
    return 'Активных: $count';
  }

  @override
  String get loanMonthlyPayment => 'Платёж в месяц';

  @override
  String get loanOwedToMe => 'Мне должны';

  @override
  String get loanIOwe => 'Я должен';

  @override
  String loanUpcomingPayment(String name) {
    return 'Скоро платёж: $name';
  }

  @override
  String get loanDueToday => 'Платёж сегодня';

  @override
  String loanDueInDays(int days) {
    return 'Через $days дн.';
  }

  @override
  String get loanFilterAll => 'Все';

  @override
  String get loanFilterCredits => 'Кредиты';

  @override
  String get loanFilterCreditCards => 'Карты';

  @override
  String get loanFilterDebts => 'Долги';

  @override
  String get loanFilterClosed => 'Закрытые';

  @override
  String get loanFormNewTitle => 'Новый кредит';

  @override
  String get loanFormEditTitle => 'Редактировать кредит';

  @override
  String get loanTypeAnnuity => 'Аннуитет';

  @override
  String get loanTypeDifferentiated => 'Дифференцированный';

  @override
  String get loanTypeCreditCard => 'Кредитка';

  @override
  String get loanTypePersonalDebt => 'Личный долг';

  @override
  String get loanFieldName => 'Название';

  @override
  String get loanFieldLender => 'Банк или кредитор';

  @override
  String get loanFieldPerson => 'Имя человека';

  @override
  String get loanFieldPrincipal => 'Сумма кредита';

  @override
  String get loanFieldCreditLimit => 'Кредитный лимит';

  @override
  String get loanFieldRemaining => 'Остаток долга';

  @override
  String get loanFieldRate => 'Годовая ставка';

  @override
  String get loanReviewTerm =>
      'Исходный срок неизвестен. После удаления сверьте срок с банком.';

  @override
  String get loanFieldTermMonths => 'Срок (мес.)';

  @override
  String get loanFieldPaymentDay => 'День платежа';

  @override
  String get loanFieldGraceEnd => 'Конец льготного периода';

  @override
  String get loanFieldGraceDays => 'Льготный период (дней)';

  @override
  String get loanFieldNotes => 'Заметка';

  @override
  String get loanValidationName => 'Введите название';

  @override
  String get loanValidationAmount => 'Введите сумму больше 0';

  @override
  String get loanCreateAction => 'Добавить кредит';

  @override
  String get loanPayAction => 'Внести платёж';

  @override
  String get loanAvailableCredit => 'Доступно';

  @override
  String get loanClosedBadge => 'Закрыт';

  @override
  String get loanArchiveAction => 'Отметить закрытым';

  @override
  String get loanRestoreAction => 'Восстановить';

  @override
  String get loanPaidLabel => 'Погашено';

  @override
  String get loanOverpaymentRemaining => 'Остаток процентов';

  @override
  String get loanNextPaymentDate => 'Следующий платёж';

  @override
  String get loanPaymentRegular => 'Обычный';

  @override
  String get loanPaymentEarly => 'Досрочно';

  @override
  String get loanPrincipalPart => 'Основной долг';

  @override
  String get loanInterestPart => 'Проценты';

  @override
  String get loanStrategyReduceTerm => 'Сократить срок';

  @override
  String get loanStrategyReducePayment => 'Снизить платёж';

  @override
  String get loanSavedInterest => 'Экономия на процентах';

  @override
  String get loanMonthsSaved => 'Сокращение срока (мес.)';

  @override
  String get loanNewMonthlyPayment => 'Новый платёж в месяц';

  @override
  String get loanCreateTransaction => 'Создать транзакцию в кошельке';

  @override
  String get loanScheduleTab => 'График';

  @override
  String get loanHistoryTab => 'История';

  @override
  String get loanNoSchedule => 'График платежей не сформирован';

  @override
  String get loanNoPayments => 'Платежей пока нет';

  @override
  String get loanSaveAction => 'Сохранить';

  @override
  String get loanEditAction => 'Редактировать';

  @override
  String get loanDeleteAction => 'Удалить';

  @override
  String loanOverdueDays(int days) {
    return 'Просрочено на $days дн.';
  }

  @override
  String get loanNotFound => 'Кредит не найден';

  @override
  String get loanFieldStartDate => 'Дата начала';

  @override
  String get loanValidationRemainingExceedsPrincipal =>
      'Остаток не может превышать сумму';

  @override
  String get loanValidationTerm => 'Укажите срок от 1 до 600 месяцев';

  @override
  String get loanValidationRate => 'Укажите ставку от 0 до 999%';

  @override
  String get loanPaymentExceedsBalance =>
      'Сумма погашения больше остатка долга';

  @override
  String get loanAddCard => 'Добавить карту';

  @override
  String get loanAddDebt => 'Добавить долг';

  @override
  String get loanDebtAmount => 'Сумма долга';

  @override
  String get loanReceiveAction => 'Получить';

  @override
  String get transferFullBalance => 'Весь баланс';

  @override
  String get loanPaymentDate => 'Дата платежа';

  @override
  String loanWalletAmountHint(String amount) {
    return 'В кошельке: $amount';
  }

  @override
  String get loanCategoryCredit => 'Кредит';

  @override
  String get loanSchemeAnnuityHint => 'Равные платежи каждый месяц';

  @override
  String get loanSchemeDifferentiatedHint => 'Платёж уменьшается каждый месяц';

  @override
  String get loanSectionMain => 'Основное';

  @override
  String get loanSectionTerms => 'Условия';

  @override
  String get loanSectionSchedule => 'График и кошелёк';

  @override
  String get loanNotSet => 'Не указано';

  @override
  String loanPaymentDayValue(int day) {
    return '$day-го числа';
  }

  @override
  String get loanTotalInterest => 'Переплата';

  @override
  String get shoppingNoWallet => 'Без кошелька';

  @override
  String get loanFullPrincipal => 'Весь долг';

  @override
  String get loanBalanceAfterPayment => 'Остаток после платежа';

  @override
  String get clearAmount => 'Очистить сумму';

  @override
  String get shopProduce => 'Овощи и фрукты';

  @override
  String get shopDairy => 'Молочные продукты';

  @override
  String get shopMeat => 'Мясо и рыба';

  @override
  String get shopDrinks => 'Напитки';

  @override
  String get shopPantry => 'Бакалея';

  @override
  String get shopHousehold => 'Для дома';

  @override
  String get shopOther => 'Другое';

  @override
  String get shopAdd => 'Добавить';

  @override
  String get shopMilk => 'Молоко';

  @override
  String get shopBread => 'Хлеб';

  @override
  String get shopEggs => 'Яйца';

  @override
  String get shopRice => 'Рис';

  @override
  String get shopPasta => 'Макароны';

  @override
  String get shopOil => 'Масло';

  @override
  String get shopSoap => 'Мыло';

  @override
  String get shopDetergent => 'Стиральный порошок';

  @override
  String get shopBags => 'Мусорные пакеты';

  @override
  String get shopWater => 'Вода';

  @override
  String get shopSnacks => 'Перекус';

  @override
  String get shopWipes => 'Влажные салфетки';

  @override
  String get undoDeleted => 'Удалено';

  @override
  String get undoArchived => 'В архиве';

  @override
  String get undoRestored => 'Восстановлено';

  @override
  String get shopBulk => 'Добавить несколько товаров';

  @override
  String get shopLiteral => 'Оставить названия как есть';

  @override
  String get shopMerge => 'Увеличить количество';

  @override
  String get shopMissing => 'Без цены';

  @override
  String get shopPlan => 'План';

  @override
  String get shopForecast => 'К плану';

  @override
  String get shopActual => 'Фактическая цена за единицу';

  @override
  String get shopMode => 'В магазине';

  @override
  String get shopFinish => 'Завершить покупки';

  @override
  String get shopMove => 'Перенести оставшиеся товары в новый список';

  @override
  String get shopTemplate => 'Шаблон';

  @override
  String get shopRefresh => 'Обновить цены';

  @override
  String get shopHistory => 'История цен';

  @override
  String get shopPin => 'Избранное';

  @override
  String get shopClear => 'Очистить подсказки и избранное';

  @override
  String get shopBarcode => 'Штрихкод';

  @override
  String get shopReceipt => 'Чек';

  @override
  String get shopScanError => 'Не удалось прочитать фото';

  @override
  String get shopManual => 'Вручную';

  @override
  String get shopRecent => 'Недавние';

  @override
  String get shopFrequent => 'Частые';

  @override
  String get periodLastYear => 'Прошлый год';

  @override
  String get profileCurrencyAndRates => 'Валюта и курсы';

  @override
  String get profileSecurity => 'Безопасность';

  @override
  String get shopCamera => 'Камера';

  @override
  String get shopGallery => 'Файл';

  @override
  String get planFree => 'Свободно до конца месяца';

  @override
  String get planDaily => 'Можно тратить в день';

  @override
  String get planGoals => 'Цели накоплений';

  @override
  String get planTarget => 'Сумма цели';

  @override
  String get planDeposit => 'Отложить';

  @override
  String get planRelease => 'Вернуть в кошелёк';

  @override
  String get planDue => 'Срок';

  @override
  String get planNote =>
      'Из баланса вычитаем накопления, будущие расходы и платежи по кредитам в валюте кошелька. Делим остаток на число дней до конца месяца, включая сегодня. Будущие доходы не учитываем.';

  @override
  String get planRemove =>
      'Удалить цель и вернуть накопления в свободный остаток?';

  @override
  String get planPin => 'Закрепить шаблон';

  @override
  String get planUnpin => 'Открепить шаблон';

  @override
  String get planChange => 'Изменение к прошлому периоду';

  @override
  String get planLargest => 'Наибольшее изменение';

  @override
  String get planLeft => 'Осталось';

  @override
  String get uxMore => 'Ещё';

  @override
  String get uxNav => 'Нижняя панель';

  @override
  String get uxHow => 'Как рассчитано?';

  @override
  String get uxShort => 'Не хватает';

  @override
  String get uxOver => 'Превышение на';

  @override
  String get uxCreate => 'Создать цель';

  @override
  String get uxLimit => 'Доступно';

  @override
  String get uxExtra => 'Сумма больше свободного остатка. Продолжить?';

  @override
  String get uxAgain => 'Сохранить и добавить ещё';

  @override
  String get uxDraft => 'Восстановить черновик?';

  @override
  String get uxOpening => 'Начальный баланс';

  @override
  String get uxSkip => 'Пропустить';

  @override
  String get uxBackup => 'Последняя резервная копия';

  @override
  String get uxLargest => 'Крупнейший расход';

  @override
  String get uxHint =>
      'Удерживайте «+» для быстрых действий. Смахните операцию вправо, чтобы повторить её.';

  @override
  String get uxAfter => 'После покупки';

  @override
  String get uxTrack => 'Что хотите отслеживать?';

  @override
  String get uxFail => 'Не удалось сохранить изменения. Попробуйте ещё раз.';

  @override
  String get uxFinish => 'Цель достигнута!';

  @override
  String get uxNew => 'В прошлом периоде не было';

  @override
  String get uxGoalsEmpty =>
      'Создайте цель и откладывайте на неё деньги. Баланс кошелька не изменится.';

  @override
  String get uxChart => 'Сменить вид диаграммы';

  @override
  String get uxSaved => 'Операция сохранена';

  @override
  String get uxRise => 'Расходы выросли на';

  @override
  String get uxFall => 'Расходы снизились на';

  @override
  String get uxNoBackup => 'Копий пока нет';

  @override
  String get walletCurrencyLocked =>
      'В этом кошельке уже есть данные. Для другой валюты создайте кошелёк и переведите в него деньги.';

  @override
  String get monthPlanTitle => 'План и цели';

  @override
  String get missedTransactions => 'Пропущенные операции';

  @override
  String get hideKeypad => 'Скрыть клавиатуру';
}
