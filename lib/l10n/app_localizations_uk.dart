// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get betweenWallets => 'Між рахунками';

  @override
  String get shoppingAfterAll => 'Після всіх покупок';

  @override
  String get loanUsed => 'Використано';

  @override
  String get yes => 'Так';

  @override
  String get no => 'Ні';

  @override
  String get bottomSheetClose => 'Закрити';

  @override
  String get light => 'Світла';

  @override
  String get dark => 'Темна';

  @override
  String get homeButtonIncome => 'Дохід';

  @override
  String get homeButtonExpense => 'Витрата';

  @override
  String get profileTitle => 'Налаштування';

  @override
  String get profileTheme => 'Тема';

  @override
  String get profileMainCurrency => 'Основна валюта';

  @override
  String get profileSupport => 'Підтримка';

  @override
  String get profileEdit => 'Редагувати';

  @override
  String get settingWalletTitleAdd => 'Створити гаманець';

  @override
  String get settingWalletTitleUpdate => 'Налаштування поточного гаманця';

  @override
  String get settingWalletName => 'Назва*';

  @override
  String get settingWalletDescription => 'Примітка';

  @override
  String get settingWalletCurrency => 'Валюта*';

  @override
  String get settingWalletShowBalance => 'Показувати баланс на головній';

  @override
  String get settingWalletIsRoundUp => 'Округляти суми до цілих';

  @override
  String get settingWalletButtonAdd => 'Додати гаманець';

  @override
  String get settingWalletButtonSave => 'Зберегти';

  @override
  String get settingWalletErrorName => 'Введіть назву';

  @override
  String get settingWalletErrorCurrency => 'Оберіть валюту';

  @override
  String get walletItemName => 'назва';

  @override
  String get walletItemDescription => 'примітка';

  @override
  String get currentWalletBottomTitle => 'Ваші гаманці';

  @override
  String get tranItemToday => 'сьогодні';

  @override
  String get tranItemYesterday => 'вчора';

  @override
  String get tranItemIncome => 'доходи від';

  @override
  String get tranItemExpense => 'витрати на';

  @override
  String get tranItemErrorAmount => 'Введіть суму';

  @override
  String get tranItemErrorCategory => 'Введіть категорію';

  @override
  String get dialogDeleteTitle => 'Підтвердіть';

  @override
  String get dialogDeleteContent =>
      'Ви впевнені, що хочете видалити цей елемент?';

  @override
  String get dialogDeleteDelete => 'Видалити';

  @override
  String get dialogDeleteCancel => 'Скасувати';

  @override
  String get analyticsTitle => 'Аналітика';

  @override
  String get analyticsCategoryItemCount => 'транзакцій';

  @override
  String analyticsCategoryPeriod(String period) {
    return '$period';
  }

  @override
  String analyticsCategoryEmpty(String period) {
    return 'Немає аналітики за період $period';
  }

  @override
  String get analyticsCategoryEmptyDesc =>
      'Додайте транзакції або виберіть інший період для побудови детальних графіків аналітики.';

  @override
  String get analyticsIncome => 'Доходи';

  @override
  String get analyticsExpenses => 'Витрати';

  @override
  String get analyticsTotal => 'Загалом';

  @override
  String get analyticsTurnover => 'Загальний оборот';

  @override
  String get analyticsTotalPeriod => 'Разом';

  @override
  String get walletFieldEmpty => 'Виберіть гаманець';

  @override
  String get transferTitle => 'Переказ між гаманцями';

  @override
  String get transferAmount => 'Сума';

  @override
  String get transferExchangeRate => 'Обмінний курс';

  @override
  String get transferTotal => 'Всього';

  @override
  String get transferDone => 'Готово';

  @override
  String get transferErrorWallet => 'Виберіть різні гаманці';

  @override
  String transferDescription(String from, String to, String rate) {
    return 'переказ з $from до $to, обмінний курс $rate';
  }

  @override
  String get from => 'З';

  @override
  String get to => 'До';

  @override
  String get rfcSalary => 'Зарплата';

  @override
  String get rfcBonuses => 'Бонуси';

  @override
  String get rfcGifts => 'Подарунки';

  @override
  String get rfcSales => 'Продажі';

  @override
  String get rfcInvestments => 'Інвестиції';

  @override
  String get rfcRent => 'Оренда';

  @override
  String get rfcFreelance => 'Фриланс';

  @override
  String get rfcDividends => 'Дивіденди';

  @override
  String get rfcTaxRefunds => 'Податкові повернення';

  @override
  String get rfcCashback => 'Кешбек';

  @override
  String get rfcOtherIncome => 'Інші доходи';

  @override
  String get rfcFoodAndDrinks => 'Їжа та напої';

  @override
  String get rfcGroceries => 'Продукти';

  @override
  String get rfcRestaurantsAndCafes => 'Ресторани та кафе';

  @override
  String get rfcTransport => 'Транспорт';

  @override
  String get rfcPublicTransport => 'Громадський транспорт';

  @override
  String get rfcPrivateTransport => 'Приватний транспорт';

  @override
  String get rfcFuel => 'Паливо';

  @override
  String get rfcParking => 'Паркування';

  @override
  String get rfcHousing => 'Житло';

  @override
  String get rfcRentExpenses => 'Оренда';

  @override
  String get rfcMortgage => 'Іпотека';

  @override
  String get rfcUtilities => 'Комунальні послуги';

  @override
  String get rfcRepairsAndMaintenance => 'Ремонт та обслуговування';

  @override
  String get rfcClothingAndFootwear => 'Одяг та взуття';

  @override
  String get rfcHealth => 'Здоров\'я';

  @override
  String get rfcMedicine => 'Ліки';

  @override
  String get rfcInsurance => 'Страхування';

  @override
  String get rfcDoctorVisits => 'Візити до лікаря';

  @override
  String get rfcEntertainment => 'Розваги';

  @override
  String get rfcMoviesAndTheater => 'Фільми та театр';

  @override
  String get rfcTravelAndVacations => 'Подорожі та відпустки';

  @override
  String get rfcHobbies => 'Хобі';

  @override
  String get rfcSportsAndFitness => 'Спорт та фітнес';

  @override
  String get rfcGymMemberships => 'Абонементи в спортзал';

  @override
  String get rfcSportsEvents => 'Спортивні події';

  @override
  String get rfcEducation => 'Освіта';

  @override
  String get rfcCoursesAndTraining => 'Курси та тренінги';

  @override
  String get rfcLearningMaterials => 'Навчальні матеріали';

  @override
  String get rfcLoansAndDebts => 'Позики та борги';

  @override
  String get rfcLoanPayments => 'Погашення позик';

  @override
  String get rfcLoanInterest => 'Відсотки за позиками';

  @override
  String get rfcPets => 'Домашні тварини';

  @override
  String get rfcFoodAndCare => 'Їжа та догляд';

  @override
  String get rfcVeterinary => 'Ветеринар';

  @override
  String get rfcGiftsAndCharity => 'Подарунки та благодійність';

  @override
  String get rfcInternetAndCommunication => 'Інтернет та зв\'язок';

  @override
  String get rfcPersonalExpenses => 'Особисті витрати';

  @override
  String get rfcInvestmentsExpenses => 'Інвестиції';

  @override
  String get rfcOtherExpenses => 'Інші витрати';

  @override
  String get rfcTransfer => 'Переказ';

  @override
  String get rfcAuto => 'Авто';

  @override
  String get rfcAutoFuel => 'Паливо';

  @override
  String get rfcAutoMaintenance => 'Обслуговування';

  @override
  String get rfcAutoInsurance => 'Страхування';

  @override
  String get rfcAutoRepairs => 'Ремонт';

  @override
  String get rfcAutoParking => 'Паркування';

  @override
  String get rfcAutoCarTolls => 'Дорожні збори';

  @override
  String get rfcAutoCarWash => 'Мийка авто';

  @override
  String get rfcAutoTires => 'Шини';

  @override
  String get rfcAutoRegistration => 'Реєстрація';

  @override
  String get settingTranTitle => 'Редагування';

  @override
  String get settingTranTitleNew => 'Нова транзакція';

  @override
  String get settingTranSave => 'Зберегти';

  @override
  String get settingTranIncome => 'Дохід';

  @override
  String get settingTranExpenses => 'Витрата';

  @override
  String get settingTranDescription => 'Примітка';

  @override
  String get totalSum => 'Поточний баланс';

  @override
  String get incomesSum => 'Доходи';

  @override
  String get expensesSum => 'Витрати';

  @override
  String get backupTitle => 'Архівація та відновлення';

  @override
  String get backupButton => 'Архівація та відновлення';

  @override
  String get backupFilename => 'Ім\'я файлу';

  @override
  String get backupSize => 'Розмір';

  @override
  String get backupArchiving => 'Створити резервну копію';

  @override
  String get backupRecovery => 'Відновити з копії';

  @override
  String get walletsTitle => 'Мої гаманці';

  @override
  String get walletsButton => 'Мої гаманці';

  @override
  String get transactionsTitle => 'Транзакції';

  @override
  String get error => 'Помилка';

  @override
  String get success => 'Успіх';

  @override
  String get backupSavedSuccess => 'Резервну копію успішно збережено';

  @override
  String get backupRestoredSuccess => 'Дані успішно відновлено';

  @override
  String get backupCancelled => 'Збереження резервної копії скасовано';

  @override
  String get backupErrorMsg =>
      'Обраний файл не є коректною резервною копією Pecunia';

  @override
  String get backupRestoreConfirmTitle => 'Відновити дані?';

  @override
  String get backupRestoreConfirmContent =>
      'Поточні дані будуть повністю замінені вибраною резервною копією. Цю дію неможливо скасувати.';

  @override
  String get appLockTitle => 'Застосунок заблоковано';

  @override
  String get appLockSubtitle => 'Розблокуйте, щоб відкрити фінанси';

  @override
  String get appLockPinLabel => 'PIN';

  @override
  String get appLockPinError => 'Неправильний PIN';

  @override
  String get appLockUnlock => 'Розблокувати';

  @override
  String get appLockUseBiometric => 'Використати біометрію';

  @override
  String get appLockBiometricReason => 'Розблокувати Pecunia';

  @override
  String get appLockEnable => 'Блокування застосунку';

  @override
  String get appLockSetPinTitle => 'Встановіть PIN';

  @override
  String get appLockSetPinContent => 'Оберіть PIN щонайменше з 4 цифр';

  @override
  String get appLockSavePin => 'Зберегти PIN';

  @override
  String get appLockBiometricEnable => 'Вхід за біометрією';

  @override
  String get appLockChangePin => 'Змінити PIN';

  @override
  String get appLockChangePinTitle => 'Змінити PIN';

  @override
  String get appLockBiometricError => 'Не вдалося підтвердити біометрію';

  @override
  String get labelSubcategory => 'Підкатегорія';

  @override
  String get startupErrorTitle => 'Не вдалося запустити застосунок';

  @override
  String get startupErrorRetry => 'Повторити';

  @override
  String get dataLoadError => 'Не вдалося завантажити дані';

  @override
  String get routeErrorTitle => 'Сторінку не знайдено';

  @override
  String get routeErrorHome => 'На головну';

  @override
  String get walletDeleteLastError => 'Неможливо видалити останній гаманець';

  @override
  String get monthlySummary => 'Зведення за місяць';

  @override
  String get searchPlaceholder => 'Пошук за описом, категорією або сумою...';

  @override
  String get emptySearchTitle => 'Нічого не знайдено';

  @override
  String get emptySearchDesc =>
      'Спробуйте змінити пошуковий запит або скинути фільтри.';

  @override
  String get emptyTransactionsTitle => 'Транзакції відсутні';

  @override
  String get emptyTransactionsDesc =>
      'У цій категорії за вибраний період не знайдено жодної операції.';

  @override
  String get totalForPeriod => 'Всього за період';

  @override
  String get dateToday => 'Сьогодні';

  @override
  String get dateTomorrow => 'Завтра';

  @override
  String get timeLabel => 'Час';

  @override
  String get dateYesterday => 'Вчора';

  @override
  String get emptyHistoryTitle => 'Історія порожня';

  @override
  String get emptyHistoryDesc =>
      'Тут відображатимуться ваші нещодавні транзакції для цього гаманця.';

  @override
  String get profileDonate => 'Підтримати проєкт';

  @override
  String get donateTitle => 'Підтримка проєкту';

  @override
  String get donateThanks => 'Дякуємо за використання Pecunia!';

  @override
  String get donateDescription =>
      'Якщо вам подобається застосунок, ви можете підтримати автора за допомогою донату або написати свої відгуки та побажання на пошту.';

  @override
  String get donateContactAuthor => 'Зв\'язатися з автором';

  @override
  String get donateCrypto => 'Донат криптовалютою';

  @override
  String get donateCopied => 'Адресу скопійовано в буфер обміну';

  @override
  String get categoriesTitle => 'Категорії';

  @override
  String get categoriesButton => 'Категорії';

  @override
  String get categoriesCustomSection => 'Мої категорії';

  @override
  String get categoriesBuiltInSection => 'Вбудовані категорії';

  @override
  String get categoriesAdd => 'Нова категорія';

  @override
  String get categoriesAddSubcategory => 'Нова підкатегорія';

  @override
  String get categoriesEdit => 'Редагувати категорію';

  @override
  String get categoriesEditSubcategory => 'Редагувати підкатегорію';

  @override
  String get categoriesNameHint => 'Назва категорії';

  @override
  String get categoriesNameEmptyError => 'Введіть назву категорії';

  @override
  String get categoriesIconLabel => 'Іконка';

  @override
  String get categoriesArchive => 'В архів';

  @override
  String get categoriesRestore => 'Відновити';

  @override
  String get categoriesArchivedBadge => 'В архіві';

  @override
  String get categoriesShowArchived => 'Показати архів';

  @override
  String get categoriesEmptyCustom => 'Користувацьких категорій поки немає';

  @override
  String get homeButtonTransfer => 'Переказ';

  @override
  String get profileLanguage => 'Мова';

  @override
  String get profileAppearance => 'Оформлення';

  @override
  String get profileManagement => 'Керування';

  @override
  String get profileAbout => 'Про застосунок';

  @override
  String get themeSystem => 'Система';

  @override
  String get analyticsPeriodYear => 'Рік';

  @override
  String get analyticsPeriodMonth => 'Місяць';

  @override
  String get analyticsPeriodDay => 'День';

  @override
  String get analyticsPrevPeriod => 'Попередній період';

  @override
  String get analyticsNextPeriod => 'Наступний період';

  @override
  String transactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count транзакцій',
      few: '$count транзакції',
      one: '$count транзакція',
    );
    return '$_temp0';
  }

  @override
  String get transferNeedTwoWallets =>
      'Для переказу потрібно щонайменше два гаманці';

  @override
  String get swapWallets => 'Поміняти гаманці місцями';

  @override
  String get transferRateDirection => 'Змінити напрямок курсу';

  @override
  String get backupDescription =>
      'Збережіть копію бази даних на пристрій або відновіть дані з файлу .db.';

  @override
  String get backupRestoreConfirmAction => 'Відновити';

  @override
  String get balanceHidden => 'Приховано';

  @override
  String get categoryHide => 'Приховати категорію';

  @override
  String get categoryShow => 'Показати категорію';

  @override
  String get walletEdit => 'Редагувати гаманець';

  @override
  String get searchClear => 'Очистити пошук';

  @override
  String get navHome => 'Головна';

  @override
  String get periodThisMonth => 'Цей місяць';

  @override
  String get periodLastMonth => 'Минулий';

  @override
  String get periodCustom => 'Період';

  @override
  String get categoryAddShort => 'Додати';

  @override
  String get transactionDeleted => 'Операцію видалено';

  @override
  String get undoAction => 'Скасувати';

  @override
  String analyticsVsPrevious(String delta) {
    return '$delta до попер. періоду';
  }

  @override
  String get analyticsAllWallets => 'Усі гаманці';

  @override
  String budgetDialogTitle(String category) {
    return 'Ліміт на місяць: $category';
  }

  @override
  String get budgetMonthlyLimit => 'Місячний ліміт';

  @override
  String get budgetClear => 'Прибрати';

  @override
  String get backupWrongPassword => 'Неправильний пароль резервної копії';

  @override
  String get backupPasswordCreateTitle => 'Пароль для резервної копії';

  @override
  String get backupPasswordCreateHint =>
      'Введіть пароль. Він знадобиться для відновлення копії на іншому пристрої або після перевстановлення.';

  @override
  String get backupPasswordRestoreTitle => 'Пароль резервної копії';

  @override
  String get backupPasswordRestoreHint =>
      'Введіть пароль, вказаний під час створення цієї резервної копії.';

  @override
  String get backupPasswordLabel => 'Пароль';

  @override
  String get backupPasswordConfirmLabel => 'Підтвердіть пароль';

  @override
  String get backupPasswordEmptyError => 'Введіть пароль';

  @override
  String get backupPasswordMismatchError => 'Паролі не збігаються';

  @override
  String get backupPasswordSubmit => 'Продовжити';

  @override
  String get tranRepeatLabel => 'Повтор';

  @override
  String get tranRepeatNone => 'Без повтору';

  @override
  String get tranRepeatWeekly => 'Щотижня';

  @override
  String get tranRepeatMonthly => 'Щомісяця';

  @override
  String budgetWarningAlert(String category, int percent) {
    return 'Бюджет «$category» досягнуто на $percent%';
  }

  @override
  String budgetExceededAlert(String category, int percent) {
    return 'Бюджет «$category» перевищено ($percent%)';
  }

  @override
  String get backupExportCsv => 'Експорт у CSV';

  @override
  String get recurringTitle => 'Регулярні операції';

  @override
  String get recurringEmptyTitle => 'Немає регулярних операцій';

  @override
  String get recurringEmptySubtitle =>
      'Додайте розклад для підписок, оренди або зарплати';

  @override
  String get recurringAdd => 'Нове правило';

  @override
  String get recurringEdit => 'Редагувати правило';

  @override
  String get recurringPause => 'Пауза';

  @override
  String get recurringResume => 'Відновити';

  @override
  String get recurringPaused => 'На паузі';

  @override
  String recurringNextRun(String date) {
    return 'Наступна: $date';
  }

  @override
  String get currencyRatesTitle => 'Курси валют';

  @override
  String get currencyRatesSubtitle =>
      'Використовуються для перерахунку балансів в основну валюту';

  @override
  String currencyRatesBaseInfo(String currency) {
    return 'Основна валюта: $currency';
  }

  @override
  String get currencyRatesActiveSection => 'Валюти гаманців та власні';

  @override
  String get currencyRatesOtherSection => 'Інші валюти';

  @override
  String get currencyRatesCustomBadge => 'Власний';

  @override
  String currencyRatesEditTitle(String from, String to) {
    return 'Курс $from до $to';
  }

  @override
  String get currencyRatesUseDefault => 'За замовчуванням';

  @override
  String get currencyRatesResetAll => 'Скинути всі';

  @override
  String get currencyRatesResetConfirm =>
      'Скинути всі власні курси до значень за замовчуванням?';

  @override
  String get currencyRatesAdd => 'Додати валюту';

  @override
  String get backupImportCsv => 'Імпорт CSV';

  @override
  String get backupImportCsvAction => 'Імпортувати';

  @override
  String get backupCsvEmpty => 'У CSV не знайдено коректних операцій';

  @override
  String backupCsvPreviewCount(int count) {
    return 'Операцій до імпорту: $count';
  }

  @override
  String backupCsvPreviewNewWallets(String wallets) {
    return 'Будуть створені гаманці: $wallets';
  }

  @override
  String backupCsvPreviewSkipped(int count) {
    return 'Пропущено рядків з помилками: $count';
  }

  @override
  String backupCsvImported(int count) {
    return 'Імпортовано операцій: $count';
  }

  @override
  String get walletLabel => 'Гаманець';

  @override
  String get currencyRatesSourceSection => 'Джерело курсів';

  @override
  String get currencyRatesSourceFawaz => 'Fawaz Ahmed API';

  @override
  String get currencyRatesSourceFawazDesc => 'jsDelivr CDN · 150+ валют, щодня';

  @override
  String get currencyRatesSourceExchangeRate => 'ExchangeRate-API';

  @override
  String get currencyRatesSourceExchangeRateDesc =>
      'Open Access · 150+ валют, щодня';

  @override
  String get currencyRatesSourceManual => 'Вручну (офлайн)';

  @override
  String get currencyRatesSourceManualDesc =>
      'Без запитів у мережу, вбудовані та власні курси';

  @override
  String get currencyRatesUpdating => 'Оновлення курсів...';

  @override
  String currencyRatesUpdatedAt(String date) {
    return 'Оновлено: $date';
  }

  @override
  String get currencyRatesNeverUpdated => 'Ще не оновлювалося';

  @override
  String get currencyRatesOfflineHint => 'Автооновлення вимкнено';

  @override
  String get currencyRatesUpdateNow => 'Оновити';

  @override
  String get currencyRatesRetry => 'Повторити';

  @override
  String get currencyRatesUpdateError =>
      'Не вдалося оновити курси. Використовується кеш.';

  @override
  String currencyRatesFallbackNotice(String source) {
    return 'Оновлено через резервне джерело ($source)';
  }

  @override
  String get currencyRatesApiBadge => 'API';

  @override
  String get currencyRatesAttribution => 'Курси від ExchangeRate-API';

  @override
  String currencyRatesMarketHint(String from, String rate, String to) {
    return 'Ринковий курс: 1 $from = $rate $to';
  }

  @override
  String transferDescriptionSameCurrency(String from, String to) {
    return 'переказ з $from до $to';
  }

  @override
  String get currencyRatesUpdateErrorNoCache =>
      'Не вдалося оновити курси. Використовуються вбудовані курси.';

  @override
  String get currencyRatesInvalidError => 'Введіть коректний курс';

  @override
  String get currencyRatesNoRateBadge => 'Немає курсу';

  @override
  String currencyRatesDefaultHint(String from, String rate, String to) {
    return 'Вбудований курс: 1 $from = $rate $to';
  }

  @override
  String get resetFilters => 'Скинути фільтри';

  @override
  String get appLockDelay => 'Автоблокування';

  @override
  String get appLockDelayImmediate => 'Одразу';

  @override
  String appLockDelaySeconds(int seconds) {
    return '$seconds сек';
  }

  @override
  String appLockDelayMinutes(int minutes) {
    return '$minutes хв';
  }

  @override
  String get walletEditTooltip => 'Редагувати гаманець';

  @override
  String get dateRangeLast7Days => 'За 7 днів';

  @override
  String get dateRangeLast30Days => 'За 30 днів';

  @override
  String get dateRangeThisYear => 'Цей рік';

  @override
  String get datePickerSelectRange => 'Виберіть період';

  @override
  String get datePickerSelectDate => 'Виберіть дату';

  @override
  String get datePickerApply => 'Застосувати';

  @override
  String get listsTitle => 'Списки';

  @override
  String get shoppingListsTitle => 'Списки покупок';

  @override
  String get listsPlaceholderSubtitle =>
      'Тут скоро з\'являться списки покупок.';

  @override
  String get shoppingListsActiveTab => 'Активні';

  @override
  String get shoppingListsArchiveTab => 'Архів';

  @override
  String get shoppingListsEmptyTitle => 'Списків поки немає';

  @override
  String get shoppingListsEmptySubtitle =>
      'Створіть список, щоб позначати покупки, стежити за лімітом і переносити підсумок у витрату.';

  @override
  String get shoppingListsArchiveEmptyTitle => 'Архів порожній';

  @override
  String get shoppingListsArchiveEmptySubtitle =>
      'Тут з\'являться завершені та архівовані списки.';

  @override
  String get shoppingListCreateTitle => 'Новий список';

  @override
  String get shoppingListEditTitle => 'Редагувати список';

  @override
  String get shoppingListNameLabel => 'Назва списку';

  @override
  String get shoppingListNameHint => 'Наприклад, Продукти';

  @override
  String get shoppingListTitleRequired => 'Введіть назву списку';

  @override
  String get shoppingListLimitLabel => 'Ліміт';

  @override
  String get shoppingListLimitHint => 'Необов\'язково';

  @override
  String get shoppingListWalletLabel => 'Гаманець';

  @override
  String shoppingListBoughtProgress(Object checked, Object total) {
    return 'Куплено $checked з $total';
  }

  @override
  String get shoppingListEditAction => 'Змінити';

  @override
  String get shoppingListArchiveAction => 'В архів';

  @override
  String get shoppingListRestoreAction => 'Відновити';

  @override
  String get shoppingListLinkedBadge => 'У витратах';

  @override
  String shoppingProjectedOverage(Object amount) {
    return 'За планом понад ліміт $amount';
  }

  @override
  String shoppingListLimitExceededShort(Object amount) {
    return 'Перевищення $amount';
  }

  @override
  String shoppingListLimitWarningShort(Object percent) {
    return '$percent% ліміту';
  }

  @override
  String get shoppingListArchivedToast => 'Список переміщено в архів';

  @override
  String get shoppingListRestoredToast => 'Список відновлено';

  @override
  String get shoppingListUndoAction => 'Скасувати';

  @override
  String get shoppingListNotFound => 'Список покупок не знайдено';

  @override
  String get shoppingListCheckedTotalLabel => 'Куплено';

  @override
  String get shoppingListPlannedTotalLabel => 'Усього за списком';

  @override
  String get shoppingListAddLimitButton => 'Задати ліміт';

  @override
  String shoppingListTotalPlannedValue(Object amount) {
    return 'Усього за списком: $amount';
  }

  @override
  String shoppingListLimitExceededBanner(Object amount) {
    return 'Ліміт перевищено на $amount';
  }

  @override
  String shoppingListLimitWarningBanner(Object percent, Object remaining) {
    return 'Використано $percent% ліміту · залишилось $remaining';
  }

  @override
  String shoppingListLimitRemainingText(Object amount) {
    return 'Залишилось до ліміту: $amount';
  }

  @override
  String get shoppingListTransferToExpense => 'Перенести у витрату';

  @override
  String shoppingListTransferWithAmount(Object amount) {
    return 'Перенести у витрату · $amount';
  }

  @override
  String get shoppingListTransferredPrompt =>
      'Витрату збережено та прив\'язано до списку';

  @override
  String get shoppingListLinkedExpenseTitle => 'Прив\'язано до витрати';

  @override
  String get shoppingListSyncAmountAction => 'Оновити суму у витраті';

  @override
  String get shoppingListLinkedAmountUpdated => 'Суму витрати оновлено';

  @override
  String get shoppingListUnlinkAction => 'Відв\'язати';

  @override
  String get shoppingListLinkExistingAction => 'Прив\'язати наявну витрату';

  @override
  String get shoppingListNoExpensesToLink =>
      'У цьому гаманці поки немає витрат';

  @override
  String get shoppingListEmptyItemsTitle => 'Список порожній';

  @override
  String get shoppingListEmptyItemsSubtitle =>
      'Додайте товари нижче — ціну можна вказати пізніше.';

  @override
  String shoppingListCheckedSection(Object count) {
    return 'Куплено ($count)';
  }

  @override
  String get shoppingItemAddHint => 'Додати товар...';

  @override
  String get shoppingItemPriceHint => 'Ціна';

  @override
  String get shoppingItemEditTitle => 'Товар';

  @override
  String get shoppingItemNameLabel => 'Назва';

  @override
  String get shoppingItemNameRequired => 'Введіть назву товару';

  @override
  String get shoppingItemPriceLabel => 'Ціна за одиницю';

  @override
  String get shoppingListDuplicateAction => 'Дублювати';

  @override
  String get shoppingListDuplicatedToast => 'Список дубльовано';

  @override
  String get shoppingListUncheckAllAction => 'Зняти всі позначки';

  @override
  String get shoppingListClearCheckedAction => 'Видалити куплені';

  @override
  String get shoppingListArchivedBanner => 'Список в архіві — лише перегляд';

  @override
  String get shoppingItemDeletedToast => 'Товар видалено';

  @override
  String get shoppingItemInvalidNumber => 'Введіть коректне число';

  @override
  String get shoppingItemQuantityLabel => 'К-сть';

  @override
  String shoppingItemLineTotal(Object amount) {
    return 'Разом: $amount';
  }

  @override
  String get shoppingListLimitReachedText => 'Ліміт досягнуто';

  @override
  String get searchListsHint => 'Пошук списків...';

  @override
  String get searchLoansHint => 'Пошук кредитів...';

  @override
  String get searchItemsHint => 'Пошук товарів...';

  @override
  String get searchNothingFound => 'Нічого не знайдено';

  @override
  String shoppingListCopyTitle(String title) {
    return '$title (копія)';
  }

  @override
  String get shoppingListDeletedToast => 'Список видалено';

  @override
  String get shoppingListCheckedClearedToast => 'Куплені товари видалено';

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
  String get shoppingItemEditPriceHint => 'Змінити ціну';

  @override
  String get shoppingItemUnitLabel => 'Одиниця';

  @override
  String get shoppingListLinkSearchHint => 'Пошук витрат...';

  @override
  String get shoppingItemReorderHint => 'Перемістити товар';

  @override
  String get loansTitle => 'Кредити';

  @override
  String get loansEmptyTitle => 'Кредитів і боргів немає';

  @override
  String get loansEmptySubtitle =>
      'Ведіть облік іпотеки, кредитів, кредитних карток і особистих боргів із графіком платежів.';

  @override
  String get loansEmptyFiltered => 'У цій категорії нічого немає';

  @override
  String get loansTotalDebt => 'Загальний борг';

  @override
  String loansActiveCount(int count) {
    return 'Активних: $count';
  }

  @override
  String get loanMonthlyPayment => 'Платіж на місяць';

  @override
  String get loanOwedToMe => 'Мені винні';

  @override
  String get loanIOwe => 'Я винен';

  @override
  String loanUpcomingPayment(String name) {
    return 'Скоро платіж: $name';
  }

  @override
  String get loanDueToday => 'Платіж сьогодні';

  @override
  String loanDueInDays(int days) {
    return 'Через $days дн.';
  }

  @override
  String get loanFilterAll => 'Усі';

  @override
  String get loanFilterCredits => 'Кредити';

  @override
  String get loanFilterCreditCards => 'Картки';

  @override
  String get loanFilterDebts => 'Борги';

  @override
  String get loanFilterClosed => 'Закриті';

  @override
  String get loanFormNewTitle => 'Новий кредит';

  @override
  String get loanFormEditTitle => 'Редагувати кредит';

  @override
  String get loanTypeAnnuity => 'Ануїтет';

  @override
  String get loanTypeDifferentiated => 'Диференційований';

  @override
  String get loanTypeCreditCard => 'Кредитка';

  @override
  String get loanTypePersonalDebt => 'Особистий борг';

  @override
  String get loanFieldName => 'Назва';

  @override
  String get loanFieldLender => 'Банк або кредитор';

  @override
  String get loanFieldPerson => 'Людина';

  @override
  String get loanFieldPrincipal => 'Сума кредиту';

  @override
  String get loanFieldCreditLimit => 'Кредитний ліміт';

  @override
  String get loanFieldRemaining => 'Залишок боргу';

  @override
  String get loanFieldRate => 'Річна ставка';

  @override
  String get loanReviewTerm =>
      'Початковий строк невідомий. Після видалення звірте строк із банком.';

  @override
  String get loanFieldTermMonths => 'Термін (міс.)';

  @override
  String get loanFieldPaymentDay => 'День платежу';

  @override
  String get loanFieldGraceEnd => 'Кінець пільгового періоду';

  @override
  String get loanFieldGraceDays => 'Пільговий період (днів)';

  @override
  String get loanFieldNotes => 'Нотатка';

  @override
  String get loanValidationName => 'Введіть назву';

  @override
  String get loanValidationAmount => 'Введіть суму більше 0';

  @override
  String get loanCreateAction => 'Додати кредит';

  @override
  String get loanPayAction => 'Сплатити';

  @override
  String get loanAvailableCredit => 'Доступно';

  @override
  String get loanClosedBadge => 'Закрито';

  @override
  String get loanArchiveAction => 'Позначити закритим';

  @override
  String get loanRestoreAction => 'Відновити';

  @override
  String get loanPaidLabel => 'Погашено';

  @override
  String get loanOverpaymentRemaining => 'Залишок відсотків';

  @override
  String get loanNextPaymentDate => 'Наступний платіж';

  @override
  String get loanPaymentRegular => 'Звичайний';

  @override
  String get loanPaymentEarly => 'Достроково';

  @override
  String get loanPrincipalPart => 'Основний борг';

  @override
  String get loanInterestPart => 'Відсотки';

  @override
  String get loanStrategyReduceTerm => 'Скоротити термін';

  @override
  String get loanStrategyReducePayment => 'Зменшити платіж';

  @override
  String get loanSavedInterest => 'Економія на відсотках';

  @override
  String get loanMonthsSaved => 'Зекономлено місяців';

  @override
  String get loanNewMonthlyPayment => 'Новий платіж на місяць';

  @override
  String get loanCreateTransaction => 'Створити транзакцію в гаманці';

  @override
  String get loanScheduleTab => 'Графік';

  @override
  String get loanHistoryTab => 'Історія';

  @override
  String get loanNoSchedule => 'Графік платежів не сформовано';

  @override
  String get loanNoPayments => 'Платежів поки немає';

  @override
  String get loanSaveAction => 'Зберегти';

  @override
  String get loanEditAction => 'Редагувати';

  @override
  String get loanDeleteAction => 'Видалити';

  @override
  String loanOverdueDays(int days) {
    return 'Прострочено на $days дн.';
  }

  @override
  String get loanNotFound => 'Кредит не знайдено';

  @override
  String get loanFieldStartDate => 'Дата початку';

  @override
  String get loanValidationRemainingExceedsPrincipal =>
      'Залишок не може перевищувати суму';

  @override
  String get loanValidationTerm => 'Укажіть строк від 1 до 600 місяців';

  @override
  String get loanValidationRate => 'Укажіть ставку від 0 до 999%';

  @override
  String get loanPaymentExceedsBalance =>
      'Сума погашення перевищує залишок боргу';

  @override
  String get loanAddCard => 'Додати картку';

  @override
  String get loanAddDebt => 'Додати борг';

  @override
  String get loanDebtAmount => 'Сума боргу';

  @override
  String get loanReceiveAction => 'Отримати';

  @override
  String get transferFullBalance => 'Весь баланс';

  @override
  String get loanPaymentDate => 'Дата платежу';

  @override
  String loanWalletAmountHint(String amount) {
    return 'У гаманці: $amount';
  }

  @override
  String get loanCategoryCredit => 'Кредит';

  @override
  String get loanSchemeAnnuityHint => 'Рівні платежі щомісяця';

  @override
  String get loanSchemeDifferentiatedHint => 'Платіж зменшується щомісяця';

  @override
  String get loanSectionMain => 'Основне';

  @override
  String get loanSectionTerms => 'Умови';

  @override
  String get loanSectionSchedule => 'Графік і гаманець';

  @override
  String get loanNotSet => 'Не вказано';

  @override
  String loanPaymentDayValue(int day) {
    return '$day-го числа';
  }

  @override
  String get loanTotalInterest => 'Переплата';

  @override
  String get shoppingNoWallet => 'Без гаманця';

  @override
  String get loanFullPrincipal => 'Увесь борг';

  @override
  String get loanBalanceAfterPayment => 'Залишок після платежу';

  @override
  String get clearAmount => 'Очистити суму';

  @override
  String get shopProduce => 'Овочі та фрукти';

  @override
  String get shopDairy => 'Молочні продукти';

  @override
  String get shopMeat => 'М’ясо та риба';

  @override
  String get shopDrinks => 'Напої';

  @override
  String get shopPantry => 'Бакалія';

  @override
  String get shopHousehold => 'Для дому';

  @override
  String get shopOther => 'Інше';

  @override
  String get shopAdd => 'Додати';

  @override
  String get shopMilk => 'Молоко';

  @override
  String get shopBread => 'Хліб';

  @override
  String get shopEggs => 'Яйця';

  @override
  String get shopRice => 'Рис';

  @override
  String get shopPasta => 'Макарони';

  @override
  String get shopOil => 'Олія';

  @override
  String get shopSoap => 'Мило';

  @override
  String get shopDetergent => 'Пральний порошок';

  @override
  String get shopBags => 'Пакети для сміття';

  @override
  String get shopWater => 'Вода';

  @override
  String get shopSnacks => 'Перекус';

  @override
  String get shopWipes => 'Вологі серветки';

  @override
  String get undoDeleted => 'Видалено';

  @override
  String get undoArchived => 'В архіві';

  @override
  String get undoRestored => 'Відновлено';

  @override
  String get shopBulk => 'Додати кілька товарів';

  @override
  String get shopLiteral => 'Залишити назви як є';

  @override
  String get shopMerge => 'Збільшити кількість';

  @override
  String get shopMissing => 'Без ціни';

  @override
  String get shopPlan => 'План';

  @override
  String get shopForecast => 'До плану';

  @override
  String get shopActual => 'Фактична ціна за одиницю';

  @override
  String get shopMode => 'У магазині';

  @override
  String get shopFinish => 'Завершити покупки';

  @override
  String get shopMove => 'Перенести решту товарів у новий список';

  @override
  String get shopTemplate => 'Шаблон';

  @override
  String get shopRefresh => 'Оновити ціни';

  @override
  String get shopHistory => 'Історія цін';

  @override
  String get shopPin => 'Обране';

  @override
  String get shopClear => 'Очистити підказки й обране';

  @override
  String get shopBarcode => 'Штрихкод';

  @override
  String get shopReceipt => 'Чек';

  @override
  String get shopScanError => 'Не вдалося прочитати фото';

  @override
  String get shopManual => 'Вручну';

  @override
  String get shopRecent => 'Нещодавні';

  @override
  String get shopFrequent => 'Часті';

  @override
  String get periodLastYear => 'Минулий рік';

  @override
  String get profileCurrencyAndRates => 'Валюта і курси';

  @override
  String get profileSecurity => 'Безпека';

  @override
  String get shopCamera => 'Камера';

  @override
  String get shopGallery => 'Файл';

  @override
  String get planFree => 'Вільно до кінця місяця';

  @override
  String get planDaily => 'На день';

  @override
  String get planGoals => 'Цілі накопичень';

  @override
  String get planTarget => 'Сума цілі';

  @override
  String get planDeposit => 'Відкласти';

  @override
  String get planRelease => 'Повернути';

  @override
  String get planDue => 'Термін';

  @override
  String get planNote =>
      'Оцінка для цього гаманця без майбутніх доходів. Перевірте регулярні витрати й кредити у валюті гаманця на дублікати.';

  @override
  String get planRemove => 'Видалити ціль і вивільнити кошти?';

  @override
  String get planPin => 'Закріпити шаблон';

  @override
  String get planUnpin => 'Відкріпити шаблон';

  @override
  String get planChange => 'Зміна до попереднього періоду';

  @override
  String get planLargest => 'Найбільша зміна';

  @override
  String get planLeft => 'Залишилось';

  @override
  String get uxMore => 'Ще';

  @override
  String get uxNav => 'Нижня панель';

  @override
  String get uxHow => 'Як розраховано?';

  @override
  String get uxShort => 'Бракує';

  @override
  String get uxOver => 'Перевищення на';

  @override
  String get uxCreate => 'Створити ціль';

  @override
  String get uxLimit => 'Доступно для переказу';

  @override
  String get uxExtra => 'Сума перевищує вільний залишок. Продовжити?';

  @override
  String get uxAgain => 'Зберегти й додати ще';

  @override
  String get uxDraft => 'Відновити чернетку?';

  @override
  String get uxOpening => 'Початковий баланс';

  @override
  String get uxSkip => 'Пропустити';

  @override
  String get uxBackup => 'Остання резервна копія';

  @override
  String get uxLargest => 'Найбільша витрата';

  @override
  String get uxHint =>
      'Утримуйте «+» для швидких дій. Змахніть операцію вправо, щоб повторити.';

  @override
  String get uxAfter => 'Після покупки';

  @override
  String get uxTrack => 'Що відстежувати?';

  @override
  String get uxFail => 'Не вдалося зберегти зміни. Спробуйте ще раз.';

  @override
  String get uxFinish => 'Цілі досягнуто!';

  @override
  String get uxNew => 'Нове за період';

  @override
  String get uxGoalsEmpty =>
      'Створіть ціль і відкладайте гроші. Баланс гаманця не зміниться.';

  @override
  String get uxChart => 'Змінити діаграму';

  @override
  String get uxSaved => 'Операцію збережено';

  @override
  String get uxRise => 'Витрати зросли на';

  @override
  String get uxFall => 'Витрати зменшилися на';

  @override
  String get uxNoBackup => 'Копій ще немає';

  @override
  String get walletCurrencyLocked =>
      'У гаманці вже є дані. Для іншої валюти створіть гаманець і перекажіть кошти.';

  @override
  String get monthPlanTitle => 'План на місяць';

  @override
  String get missedTransactions => 'Пропущені операції';

  @override
  String get hideKeypad => 'Сховати клавіатуру';
}
