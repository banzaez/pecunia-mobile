// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get betweenWallets => 'بين الحسابات';

  @override
  String get shoppingAfterAll => 'بعد كل المشتريات';

  @override
  String get loanUsed => 'المستخدم';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get bottomSheetClose => 'إغلاق';

  @override
  String get light => 'فاتح';

  @override
  String get dark => 'داكن';

  @override
  String get homeButtonIncome => 'دخل';

  @override
  String get homeButtonExpense => 'مصروف';

  @override
  String get profileTitle => 'الإعدادات';

  @override
  String get profileTheme => 'المظهر';

  @override
  String get profileMainCurrency => 'العملة الرئيسية';

  @override
  String get profileSupport => 'الدعم';

  @override
  String get profileEdit => 'تعديل';

  @override
  String get settingWalletTitleAdd => 'إنشاء محفظة';

  @override
  String get settingWalletTitleUpdate => 'إعدادات المحفظة الحالية';

  @override
  String get settingWalletName => 'الاسم*';

  @override
  String get settingWalletDescription => 'الوصف';

  @override
  String get settingWalletCurrency => 'العملة*';

  @override
  String get settingWalletShowBalance => 'إظهار الرصيد في الرئيسية';

  @override
  String get settingWalletIsRoundUp => 'تقريب المبالغ إلى أعداد صحيحة';

  @override
  String get settingWalletButtonAdd => 'إضافة محفظة';

  @override
  String get settingWalletButtonSave => 'حفظ';

  @override
  String get settingWalletErrorName => 'أدخل الاسم';

  @override
  String get settingWalletErrorCurrency => 'اختر عملة';

  @override
  String get walletItemName => 'الاسم';

  @override
  String get walletItemDescription => 'الوصف';

  @override
  String get currentWalletBottomTitle => 'محافظك';

  @override
  String get tranItemToday => 'اليوم';

  @override
  String get tranItemYesterday => 'أمس';

  @override
  String get tranItemIncome => 'دخل من';

  @override
  String get tranItemExpense => 'مصروف على';

  @override
  String get tranItemErrorAmount => 'أدخل المبلغ';

  @override
  String get tranItemErrorCategory => 'أدخل الفئة';

  @override
  String get dialogDeleteTitle => 'تأكيد';

  @override
  String get dialogDeleteContent => 'هل أنت متأكد أنك تريد حذف هذا العنصر؟';

  @override
  String get dialogDeleteDelete => 'حذف';

  @override
  String get dialogDeleteCancel => 'إلغاء';

  @override
  String get analyticsTitle => 'التحليلات';

  @override
  String get analyticsCategoryItemCount => 'معاملات';

  @override
  String analyticsCategoryPeriod(String period) {
    return '$period';
  }

  @override
  String analyticsCategoryEmpty(String period) {
    return 'لا توجد تحليلات للفترة $period';
  }

  @override
  String get analyticsCategoryEmptyDesc =>
      'أضف معاملات أو اختر فترة أخرى لعرض رسوم التحليلات التفصيلية.';

  @override
  String get analyticsIncome => 'الدخل';

  @override
  String get analyticsExpenses => 'المصاريف';

  @override
  String get analyticsTotal => 'الإجمالي';

  @override
  String get analyticsTurnover => 'إجمالي التدفقات';

  @override
  String get analyticsTotalPeriod => 'الإجمالي';

  @override
  String get walletFieldEmpty => 'اختر محفظة';

  @override
  String get transferTitle => 'تحويل بين المحافظ';

  @override
  String get transferAmount => 'المبلغ';

  @override
  String get transferExchangeRate => 'سعر الصرف';

  @override
  String get transferTotal => 'الإجمالي';

  @override
  String get transferDone => 'تم';

  @override
  String get transferErrorWallet => 'اختر محافظ مختلفة';

  @override
  String transferDescription(String from, String to, String rate) {
    return 'تحويل من $from إلى $to، سعر الصرف $rate';
  }

  @override
  String get from => 'من';

  @override
  String get to => 'إلى';

  @override
  String get rfcSalary => 'الراتب';

  @override
  String get rfcBonuses => 'المكافآت';

  @override
  String get rfcGifts => 'الهدايا';

  @override
  String get rfcSales => 'المبيعات';

  @override
  String get rfcInvestments => 'الاستثمارات';

  @override
  String get rfcRent => 'الإيجار';

  @override
  String get rfcFreelance => 'العمل الحر';

  @override
  String get rfcDividends => 'توزيعات الأرباح';

  @override
  String get rfcTaxRefunds => 'استرداد الضرائب';

  @override
  String get rfcCashback => 'استرداد نقدي';

  @override
  String get rfcOtherIncome => 'دخل آخر';

  @override
  String get rfcFoodAndDrinks => 'الطعام والمشروبات';

  @override
  String get rfcGroceries => 'البقالة';

  @override
  String get rfcRestaurantsAndCafes => 'المطاعم والمقاهي';

  @override
  String get rfcTransport => 'المواصلات';

  @override
  String get rfcPublicTransport => 'المواصلات العامة';

  @override
  String get rfcPrivateTransport => 'المواصلات الخاصة';

  @override
  String get rfcFuel => 'الوقود';

  @override
  String get rfcParking => 'مواقف السيارات';

  @override
  String get rfcHousing => 'السكن';

  @override
  String get rfcRentExpenses => 'الإيجار';

  @override
  String get rfcMortgage => 'الرهن العقاري';

  @override
  String get rfcUtilities => 'المرافق';

  @override
  String get rfcRepairsAndMaintenance => 'الإصلاحات والصيانة';

  @override
  String get rfcClothingAndFootwear => 'الملابس والأحذية';

  @override
  String get rfcHealth => 'الصحة';

  @override
  String get rfcMedicine => 'الأدوية';

  @override
  String get rfcInsurance => 'التأمين';

  @override
  String get rfcDoctorVisits => 'زيارات الطبيب';

  @override
  String get rfcEntertainment => 'الترفيه';

  @override
  String get rfcMoviesAndTheater => 'السينما والمسرح';

  @override
  String get rfcTravelAndVacations => 'السفر والإجازات';

  @override
  String get rfcHobbies => 'الهوايات';

  @override
  String get rfcSportsAndFitness => 'الرياضة واللياقة';

  @override
  String get rfcGymMemberships => 'اشتراكات النادي الرياضي';

  @override
  String get rfcSportsEvents => 'الفعاليات الرياضية';

  @override
  String get rfcEducation => 'التعليم';

  @override
  String get rfcCoursesAndTraining => 'الدورات والتدريب';

  @override
  String get rfcLearningMaterials => 'المواد التعليمية';

  @override
  String get rfcLoansAndDebts => 'القروض والديون';

  @override
  String get rfcLoanPayments => 'أقساط القروض';

  @override
  String get rfcLoanInterest => 'فوائد القروض';

  @override
  String get rfcPets => 'الحيوانات الأليفة';

  @override
  String get rfcFoodAndCare => 'الطعام والعناية';

  @override
  String get rfcVeterinary => 'الطبيب البيطري';

  @override
  String get rfcGiftsAndCharity => 'الهدايا والصدقات';

  @override
  String get rfcInternetAndCommunication => 'الإنترنت والاتصالات';

  @override
  String get rfcPersonalExpenses => 'المصاريف الشخصية';

  @override
  String get rfcInvestmentsExpenses => 'الاستثمارات';

  @override
  String get rfcOtherExpenses => 'مصاريف أخرى';

  @override
  String get rfcTransfer => 'تحويل';

  @override
  String get rfcAuto => 'السيارة';

  @override
  String get rfcAutoFuel => 'الوقود';

  @override
  String get rfcAutoMaintenance => 'الصيانة';

  @override
  String get rfcAutoInsurance => 'التأمين';

  @override
  String get rfcAutoRepairs => 'الإصلاحات';

  @override
  String get rfcAutoParking => 'مواقف السيارات';

  @override
  String get rfcAutoCarTolls => 'رسوم الطرق';

  @override
  String get rfcAutoCarWash => 'غسيل السيارة';

  @override
  String get rfcAutoTires => 'الإطارات';

  @override
  String get rfcAutoRegistration => 'التسجيل';

  @override
  String get settingTranTitle => 'تعديل';

  @override
  String get settingTranTitleNew => 'معاملة جديدة';

  @override
  String get settingTranSave => 'حفظ';

  @override
  String get settingTranIncome => 'دخل';

  @override
  String get settingTranExpenses => 'مصروف';

  @override
  String get settingTranDescription => 'الوصف';

  @override
  String get totalSum => 'الرصيد الحالي';

  @override
  String get incomesSum => 'الدخل';

  @override
  String get expensesSum => 'المصاريف';

  @override
  String get backupTitle => 'النسخ الاحتياطي والاستعادة';

  @override
  String get backupButton => 'النسخ الاحتياطي والاستعادة';

  @override
  String get backupFilename => 'اسم الملف';

  @override
  String get backupSize => 'الحجم';

  @override
  String get backupArchiving => 'إنشاء نسخة احتياطية';

  @override
  String get backupRecovery => 'استعادة من نسخة احتياطية';

  @override
  String get walletsTitle => 'محافظي';

  @override
  String get walletsButton => 'محافظي';

  @override
  String get transactionsTitle => 'المعاملات';

  @override
  String get error => 'خطأ';

  @override
  String get success => 'تم بنجاح';

  @override
  String get backupSavedSuccess => 'تم حفظ النسخة الاحتياطية بنجاح';

  @override
  String get backupRestoredSuccess => 'تمت استعادة البيانات بنجاح';

  @override
  String get backupCancelled => 'تم إلغاء حفظ النسخة الاحتياطية';

  @override
  String get backupErrorMsg =>
      'الملف المحدد ليس نسخة احتياطية صالحة لـ Pecunia';

  @override
  String get backupRestoreConfirmTitle => 'استعادة البيانات؟';

  @override
  String get backupRestoreConfirmContent =>
      'سيتم استبدال البيانات الحالية بالكامل بملف النسخة الاحتياطية المحدد. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get appLockTitle => 'التطبيق مقفل';

  @override
  String get appLockSubtitle => 'افتح القفل للوصول إلى أموالك';

  @override
  String get appLockPinLabel => 'رمز PIN';

  @override
  String get appLockPinError => 'رمز PIN غير صحيح';

  @override
  String get appLockUnlock => 'فتح القفل';

  @override
  String get appLockUseBiometric => 'استخدام القياسات الحيوية';

  @override
  String get appLockBiometricReason => 'فتح قفل Pecunia';

  @override
  String get appLockEnable => 'قفل التطبيق';

  @override
  String get appLockSetPinTitle => 'تعيين رمز PIN للتطبيق';

  @override
  String get appLockSetPinContent => 'اختر رمز PIN مكوّن من 4 أرقام على الأقل';

  @override
  String get appLockSavePin => 'حفظ رمز PIN';

  @override
  String get appLockBiometricEnable => 'الفتح بالقياسات الحيوية';

  @override
  String get appLockChangePin => 'تغيير رمز PIN';

  @override
  String get appLockChangePinTitle => 'تغيير رمز PIN للتطبيق';

  @override
  String get appLockBiometricError => 'فشل التحقق البيومتري';

  @override
  String get labelSubcategory => 'فئة فرعية';

  @override
  String get startupErrorTitle => 'فشل تشغيل التطبيق';

  @override
  String get startupErrorRetry => 'إعادة المحاولة';

  @override
  String get dataLoadError => 'فشل تحميل البيانات';

  @override
  String get routeErrorTitle => 'الصفحة غير موجودة';

  @override
  String get routeErrorHome => 'العودة إلى الرئيسية';

  @override
  String get walletDeleteLastError => 'لا يمكن حذف المحفظة الأخيرة';

  @override
  String get monthlySummary => 'الملخص الشهري';

  @override
  String get searchPlaceholder => 'ابحث حسب الوصف أو الفئة أو المبلغ...';

  @override
  String get emptySearchTitle => 'لا توجد نتائج';

  @override
  String get emptySearchDesc => 'جرّب تغيير عبارة البحث أو مسح الفلتر.';

  @override
  String get emptyTransactionsTitle => 'لا توجد معاملات';

  @override
  String get emptyTransactionsDesc =>
      'لم يتم العثور على عمليات في هذه الفئة للفترة المحددة.';

  @override
  String get totalForPeriod => 'إجمالي الفترة';

  @override
  String get dateToday => 'اليوم';

  @override
  String get dateTomorrow => 'غدًا';

  @override
  String get timeLabel => 'الوقت';

  @override
  String get dateYesterday => 'أمس';

  @override
  String get emptyHistoryTitle => 'السجل فارغ';

  @override
  String get emptyHistoryDesc => 'ستظهر معاملاتك الأخيرة لهذه المحفظة هنا.';

  @override
  String get profileDonate => 'دعم المشروع';

  @override
  String get donateTitle => 'دعم المشروع';

  @override
  String get donateThanks => 'شكراً لاستخدامك Pecunia!';

  @override
  String get donateDescription =>
      'إذا أعجبك التطبيق، يمكنك دعم المطور بتبرع أو إرسال ملاحظاتك واقتراحاتك عبر البريد الإلكتروني.';

  @override
  String get donateContactAuthor => 'تواصل مع المطور';

  @override
  String get donateCrypto => 'التبرع بالعملات الرقمية';

  @override
  String get donateCopied => 'تم نسخ العنوان إلى الحافظة';

  @override
  String get categoriesTitle => 'الفئات';

  @override
  String get categoriesButton => 'الفئات';

  @override
  String get categoriesCustomSection => 'فئات مخصصة';

  @override
  String get categoriesBuiltInSection => 'فئات مدمجة';

  @override
  String get categoriesAdd => 'فئة جديدة';

  @override
  String get categoriesAddSubcategory => 'فئة فرعية جديدة';

  @override
  String get categoriesEdit => 'تعديل الفئة';

  @override
  String get categoriesEditSubcategory => 'تعديل الفئة الفرعية';

  @override
  String get categoriesNameHint => 'اسم الفئة';

  @override
  String get categoriesNameEmptyError => 'أدخل اسم الفئة';

  @override
  String get categoriesIconLabel => 'الأيقونة';

  @override
  String get categoriesArchive => 'أرشفة';

  @override
  String get categoriesRestore => 'استعادة';

  @override
  String get categoriesArchivedBadge => 'مؤرشفة';

  @override
  String get categoriesShowArchived => 'إظهار المؤرشفة';

  @override
  String get categoriesEmptyCustom => 'لا توجد فئات مخصصة بعد';

  @override
  String get homeButtonTransfer => 'تحويل';

  @override
  String get profileLanguage => 'اللغة';

  @override
  String get profileAppearance => 'المظهر';

  @override
  String get profileManagement => 'الإدارة';

  @override
  String get profileAbout => 'حول التطبيق';

  @override
  String get themeSystem => 'النظام';

  @override
  String get analyticsPeriodYear => 'سنة';

  @override
  String get analyticsPeriodMonth => 'شهر';

  @override
  String get analyticsPeriodDay => 'يوم';

  @override
  String get analyticsPrevPeriod => 'الفترة السابقة';

  @override
  String get analyticsNextPeriod => 'الفترة التالية';

  @override
  String transactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معاملة',
      many: '$count معاملة',
      few: '$count معاملات',
      two: 'معاملتان',
      one: 'معاملة واحدة',
      zero: '0 معاملة',
    );
    return '$_temp0';
  }

  @override
  String get transferNeedTwoWallets => 'يلزم وجود محفظتين على الأقل للتحويل';

  @override
  String get swapWallets => 'تبديل المحافظ';

  @override
  String get transferRateDirection => 'عكس اتجاه سعر الصرف';

  @override
  String get backupDescription =>
      'احفظ نسخة من قاعدة البيانات على جهازك أو استعد البيانات من ملف .db.';

  @override
  String get backupRestoreConfirmAction => 'استعادة';

  @override
  String get balanceHidden => 'مخفي';

  @override
  String get categoryHide => 'إخفاء الفئة';

  @override
  String get categoryShow => 'إظهار الفئة';

  @override
  String get walletEdit => 'تعديل المحفظة';

  @override
  String get searchClear => 'مسح البحث';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get periodThisMonth => 'هذا الشهر';

  @override
  String get periodLastMonth => 'الشهر الماضي';

  @override
  String get periodCustom => 'مخصص';

  @override
  String get categoryAddShort => 'إضافة';

  @override
  String get transactionDeleted => 'تم حذف المعاملة';

  @override
  String get undoAction => 'تراجع';

  @override
  String analyticsVsPrevious(String delta) {
    return '$delta عن السابق';
  }

  @override
  String get analyticsAllWallets => 'جميع المحافظ';

  @override
  String budgetDialogTitle(String category) {
    return 'الحد الشهري: $category';
  }

  @override
  String get budgetMonthlyLimit => 'الحد الشهري';

  @override
  String get budgetClear => 'إزالة';

  @override
  String get backupWrongPassword => 'كلمة مرور النسخة الاحتياطية غير صحيحة';

  @override
  String get backupPasswordCreateTitle => 'حماية النسخة الاحتياطية';

  @override
  String get backupPasswordCreateHint =>
      'أدخل كلمة مرور. ستحتاج إليها لاستعادة هذه النسخة الاحتياطية على جهاز آخر أو بعد إعادة التثبيت.';

  @override
  String get backupPasswordRestoreTitle => 'أدخل كلمة مرور النسخة الاحتياطية';

  @override
  String get backupPasswordRestoreHint =>
      'أدخل كلمة المرور التي استخدمتها عند إنشاء هذه النسخة الاحتياطية.';

  @override
  String get backupPasswordLabel => 'كلمة المرور';

  @override
  String get backupPasswordConfirmLabel => 'تأكيد كلمة المرور';

  @override
  String get backupPasswordEmptyError => 'أدخل كلمة مرور';

  @override
  String get backupPasswordMismatchError => 'كلمتا المرور غير متطابقتين';

  @override
  String get backupPasswordSubmit => 'متابعة';

  @override
  String get tranRepeatLabel => 'تكرار';

  @override
  String get tranRepeatNone => 'بدون تكرار';

  @override
  String get tranRepeatWeekly => 'أسبوعيًا';

  @override
  String get tranRepeatMonthly => 'شهريًا';

  @override
  String budgetWarningAlert(String category, int percent) {
    return 'وصلت ميزانية $category إلى $percent%';
  }

  @override
  String budgetExceededAlert(String category, int percent) {
    return 'تم تجاوز ميزانية $category ($percent%)';
  }

  @override
  String get backupExportCsv => 'تصدير CSV';

  @override
  String get recurringTitle => 'المعاملات المتكررة';

  @override
  String get recurringEmptyTitle => 'لا توجد معاملات متكررة';

  @override
  String get recurringEmptySubtitle =>
      'أضف جدولاً للاشتراكات أو الإيجار أو الراتب';

  @override
  String get recurringAdd => 'قاعدة متكررة جديدة';

  @override
  String get recurringEdit => 'تعديل القاعدة';

  @override
  String get recurringPause => 'إيقاف مؤقت';

  @override
  String get recurringResume => 'استئناف';

  @override
  String get recurringPaused => 'متوقف مؤقتاً';

  @override
  String recurringNextRun(String date) {
    return 'التالي: $date';
  }

  @override
  String get currencyRatesTitle => 'أسعار الصرف';

  @override
  String get currencyRatesSubtitle =>
      'تُستخدم لتحويل أرصدة المحافظ إلى عملتك الرئيسية';

  @override
  String currencyRatesBaseInfo(String currency) {
    return 'العملة الأساسية: $currency';
  }

  @override
  String get currencyRatesActiveSection => 'عملات المحافظ والمخصصة';

  @override
  String get currencyRatesOtherSection => 'عملات أخرى';

  @override
  String get currencyRatesCustomBadge => 'مخصص';

  @override
  String currencyRatesEditTitle(String from, String to) {
    return 'سعر $from إلى $to';
  }

  @override
  String get currencyRatesUseDefault => 'الافتراضي';

  @override
  String get currencyRatesResetAll => 'إعادة تعيين الكل';

  @override
  String get currencyRatesResetConfirm =>
      'إعادة تعيين جميع أسعار الصرف المخصصة إلى الافتراضي؟';

  @override
  String get currencyRatesAdd => 'إضافة عملة';

  @override
  String get backupImportCsv => 'استيراد CSV';

  @override
  String get backupImportCsvAction => 'استيراد';

  @override
  String get backupCsvEmpty => 'لم يتم العثور على معاملات صالحة في CSV';

  @override
  String backupCsvPreviewCount(int count) {
    return 'المعاملات للاستيراد: $count';
  }

  @override
  String backupCsvPreviewNewWallets(String wallets) {
    return 'محافظ جديدة سيتم إنشاؤها: $wallets';
  }

  @override
  String backupCsvPreviewSkipped(int count) {
    return 'صفوف تم تخطيها: $count';
  }

  @override
  String backupCsvImported(int count) {
    return 'تم استيراد $count معاملة';
  }

  @override
  String get walletLabel => 'المحفظة';

  @override
  String get currencyRatesSourceSection => 'مصدر أسعار الصرف';

  @override
  String get currencyRatesSourceFawaz => 'Fawaz Ahmed API';

  @override
  String get currencyRatesSourceFawazDesc =>
      'jsDelivr CDN · أكثر من 150 عملة، يومياً';

  @override
  String get currencyRatesSourceExchangeRate => 'ExchangeRate-API';

  @override
  String get currencyRatesSourceExchangeRateDesc =>
      'Open Access · أكثر من 150 عملة، يومياً';

  @override
  String get currencyRatesSourceManual => 'يدوي (بدون إنترنت)';

  @override
  String get currencyRatesSourceManualDesc =>
      'بدون اتصال بالشبكة، أسعار مدمجة ومخصصة';

  @override
  String get currencyRatesUpdating => 'جاري تحديث الأسعار...';

  @override
  String currencyRatesUpdatedAt(String date) {
    return 'آخر تحديث: $date';
  }

  @override
  String get currencyRatesNeverUpdated => 'لم يتم التحديث بعد';

  @override
  String get currencyRatesOfflineHint => 'التحديث التلقائي معطل';

  @override
  String get currencyRatesUpdateNow => 'تحديث الآن';

  @override
  String get currencyRatesRetry => 'إعادة المحاولة';

  @override
  String get currencyRatesUpdateError =>
      'تعذر تحديث الأسعار. يتم استخدام الذاكرة المؤقتة.';

  @override
  String currencyRatesFallbackNotice(String source) {
    return 'تم التحديث عبر المصدر الاحتياطي ($source)';
  }

  @override
  String get currencyRatesApiBadge => 'API';

  @override
  String get currencyRatesAttribution => 'الأسعار بواسطة ExchangeRate-API';

  @override
  String currencyRatesMarketHint(String from, String rate, String to) {
    return 'سعر السوق: 1 $from = $rate $to';
  }

  @override
  String transferDescriptionSameCurrency(String from, String to) {
    return 'تحويل من $from إلى $to';
  }

  @override
  String get currencyRatesUpdateErrorNoCache =>
      'تعذر تحديث الأسعار. يتم استخدام الأسعار المدمجة.';

  @override
  String get currencyRatesInvalidError => 'أدخل سعر صرف موجبًا صالحًا';

  @override
  String get currencyRatesNoRateBadge => 'لا يوجد سعر';

  @override
  String currencyRatesDefaultHint(String from, String rate, String to) {
    return 'السعر المدمج: 1 $from = $rate $to';
  }

  @override
  String get resetFilters => 'إعادة تعيين الفلاتر';

  @override
  String get appLockDelay => 'تأخير القفل التلقائي';

  @override
  String get appLockDelayImmediate => 'فوراً';

  @override
  String appLockDelaySeconds(int seconds) {
    return '$seconds ث';
  }

  @override
  String appLockDelayMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String get walletEditTooltip => 'تعديل المحفظة';

  @override
  String get dateRangeLast7Days => 'آخر 7 أيام';

  @override
  String get dateRangeLast30Days => 'آخر 30 يوماً';

  @override
  String get dateRangeThisYear => 'هذا العام';

  @override
  String get datePickerSelectRange => 'اختر الفترة';

  @override
  String get datePickerSelectDate => 'اختر التاريخ';

  @override
  String get datePickerApply => 'تطبيق';

  @override
  String get listsTitle => 'القوائم';

  @override
  String get shoppingListsTitle => 'قوائم التسوق';

  @override
  String get listsPlaceholderSubtitle => 'ستظهر قوائم التسوق هنا قريباً.';

  @override
  String get shoppingListsActiveTab => 'النشطة';

  @override
  String get shoppingListsArchiveTab => 'الأرشيف';

  @override
  String get shoppingListsEmptyTitle => 'لا توجد قوائم تسوق بعد';

  @override
  String get shoppingListsEmptySubtitle =>
      'أنشئ قائمة لتحديد المشتريات ومتابعة الميزانية وتحويلها إلى مصروف.';

  @override
  String get shoppingListsArchiveEmptyTitle => 'الأرشيف فارغ';

  @override
  String get shoppingListsArchiveEmptySubtitle =>
      'ستظهر قوائم التسوق المؤرشفة هنا.';

  @override
  String get shoppingListCreateTitle => 'قائمة جديدة';

  @override
  String get shoppingListEditTitle => 'تعديل القائمة';

  @override
  String get shoppingListNameLabel => 'اسم القائمة';

  @override
  String get shoppingListNameHint => 'مثال: البقالة';

  @override
  String get shoppingListTitleRequired => 'أدخل اسم القائمة';

  @override
  String get shoppingListLimitLabel => 'حد الميزانية';

  @override
  String get shoppingListLimitHint => 'اختياري';

  @override
  String get shoppingListWalletLabel => 'المحفظة';

  @override
  String shoppingListBoughtProgress(Object checked, Object total) {
    return 'تم شراء $checked من $total';
  }

  @override
  String get shoppingListEditAction => 'تعديل';

  @override
  String get shoppingListArchiveAction => 'أرشفة';

  @override
  String get shoppingListRestoreAction => 'استعادة';

  @override
  String get shoppingListLinkedBadge => 'في المصروفات';

  @override
  String shoppingProjectedOverage(Object amount) {
    return 'تجاوز متوقع بمقدار $amount';
  }

  @override
  String shoppingListLimitExceededShort(Object amount) {
    return 'تجاوز بمقدار $amount';
  }

  @override
  String shoppingListLimitWarningShort(Object percent) {
    return '$percent% من الحد';
  }

  @override
  String get shoppingListArchivedToast => 'تمت أرشفة القائمة';

  @override
  String get shoppingListRestoredToast => 'تمت استعادة القائمة';

  @override
  String get shoppingListUndoAction => 'تراجع';

  @override
  String get shoppingListNotFound => 'قائمة التسوق غير موجودة';

  @override
  String get shoppingListCheckedTotalLabel => 'تم شراؤه';

  @override
  String get shoppingListPlannedTotalLabel => 'الإجمالي';

  @override
  String get shoppingListAddLimitButton => 'تحديد الحد';

  @override
  String shoppingListTotalPlannedValue(Object amount) {
    return 'إجمالي القائمة: $amount';
  }

  @override
  String shoppingListLimitExceededBanner(Object amount) {
    return 'تم تجاوز الحد بمقدار $amount';
  }

  @override
  String shoppingListLimitWarningBanner(Object percent, Object remaining) {
    return 'تم استخدام $percent% من الحد · المتبقي $remaining';
  }

  @override
  String shoppingListLimitRemainingText(Object amount) {
    return 'المتبقي: $amount';
  }

  @override
  String get shoppingListTransferToExpense => 'تحويل إلى مصروف';

  @override
  String shoppingListTransferWithAmount(Object amount) {
    return 'تحويل إلى مصروف · $amount';
  }

  @override
  String get shoppingListTransferredPrompt => 'تم حفظ المصروف وربطه';

  @override
  String get shoppingListLinkedExpenseTitle => 'مرتبط بمصروف';

  @override
  String get shoppingListSyncAmountAction => 'تحديث مبلغ المصروف';

  @override
  String get shoppingListLinkedAmountUpdated => 'تم تحديث مبلغ المصروف';

  @override
  String get shoppingListUnlinkAction => 'إلغاء الربط';

  @override
  String get shoppingListLinkExistingAction => 'ربط مصروف حالي';

  @override
  String get shoppingListNoExpensesToLink =>
      'لا توجد مصروفات حديثة في هذه المحفظة';

  @override
  String get shoppingListEmptyItemsTitle => 'القائمة فارغة';

  @override
  String get shoppingListEmptyItemsSubtitle =>
      'أضف عناصر بالأسفل — السعر اختياري.';

  @override
  String shoppingListCheckedSection(Object count) {
    return 'تم شراؤه ($count)';
  }

  @override
  String get shoppingItemAddHint => 'إضافة عنصر...';

  @override
  String get shoppingItemPriceHint => 'السعر';

  @override
  String get shoppingItemEditTitle => 'تعديل العنصر';

  @override
  String get shoppingItemNameLabel => 'اسم العنصر';

  @override
  String get shoppingItemNameRequired => 'أدخل اسم العنصر';

  @override
  String get shoppingItemPriceLabel => 'سعر الوحدة';

  @override
  String get shoppingListDuplicateAction => 'تكرار';

  @override
  String get shoppingListDuplicatedToast => 'تم تكرار القائمة';

  @override
  String get shoppingListUncheckAllAction => 'إلغاء تحديد الكل';

  @override
  String get shoppingListClearCheckedAction => 'حذف المشتراة';

  @override
  String get shoppingListArchivedBanner => 'قائمة مؤرشفة — للعرض فقط';

  @override
  String get shoppingItemDeletedToast => 'تم حذف العنصر';

  @override
  String get shoppingItemInvalidNumber => 'أدخل رقماً صحيحاً';

  @override
  String get shoppingItemQuantityLabel => 'الكمية';

  @override
  String shoppingItemLineTotal(Object amount) {
    return 'الإجمالي: $amount';
  }

  @override
  String get shoppingListLimitReachedText => 'تم الوصول للحد';

  @override
  String get searchListsHint => 'البحث في القوائم...';

  @override
  String get searchLoansHint => 'البحث في القروض...';

  @override
  String get searchItemsHint => 'البحث في العناصر...';

  @override
  String get searchNothingFound => 'لم يتم العثور على نتائج';

  @override
  String shoppingListCopyTitle(String title) {
    return '$title (نسخة)';
  }

  @override
  String get shoppingListDeletedToast => 'تم حذف القائمة';

  @override
  String get shoppingListCheckedClearedToast => 'تم حذف العناصر المحددة';

  @override
  String get shoppingUnitPcs => 'قطعة';

  @override
  String get shoppingUnitKg => 'كجم';

  @override
  String get shoppingUnitG => 'جم';

  @override
  String get shoppingUnitL => 'ل';

  @override
  String get shoppingUnitMl => 'مل';

  @override
  String get shoppingUnitPack => 'عبوة';

  @override
  String get shoppingItemEditPriceHint => 'تعديل السعر';

  @override
  String get shoppingItemUnitLabel => 'الوحدة';

  @override
  String get shoppingListLinkSearchHint => 'البحث في النفقات...';

  @override
  String get shoppingItemReorderHint => 'إعادة ترتيب العنصر';

  @override
  String get loansTitle => 'القروض';

  @override
  String get loansEmptyTitle => 'لا توجد قروض بعد';

  @override
  String get loansEmptySubtitle =>
      'تتبع الرهون العقارية وقروض السيارات وبطاقات الائتمان والديون الشخصية مع جداول السداد.';

  @override
  String get loansEmptyFiltered => 'لا يوجد شيء في هذه الفئة';

  @override
  String get loansTotalDebt => 'إجمالي الدين';

  @override
  String loansActiveCount(int count) {
    return '$count نشط';
  }

  @override
  String get loanMonthlyPayment => 'القسط الشهري';

  @override
  String get loanOwedToMe => 'مستحق لي';

  @override
  String get loanIOwe => 'عليّ دين';

  @override
  String loanUpcomingPayment(String name) {
    return 'قريباً: $name';
  }

  @override
  String get loanDueToday => 'موعد السداد اليوم';

  @override
  String loanDueInDays(int days) {
    return 'خلال $days ي.';
  }

  @override
  String get loanFilterAll => 'الكل';

  @override
  String get loanFilterCredits => 'القروض';

  @override
  String get loanFilterCreditCards => 'البطاقات';

  @override
  String get loanFilterDebts => 'الديون';

  @override
  String get loanFilterClosed => 'المغلقة';

  @override
  String get loanFormNewTitle => 'قرض جديد';

  @override
  String get loanFormEditTitle => 'تعديل القرض';

  @override
  String get loanTypeAnnuity => 'قسط ثابت';

  @override
  String get loanTypeDifferentiated => 'متناقص';

  @override
  String get loanTypeCreditCard => 'بطاقة ائتمان';

  @override
  String get loanTypePersonalDebt => 'دين شخصي';

  @override
  String get loanFieldName => 'العنوان';

  @override
  String get loanFieldLender => 'البنك / المُقرض';

  @override
  String get loanFieldPerson => 'الشخص';

  @override
  String get loanFieldPrincipal => 'مبلغ القرض';

  @override
  String get loanFieldCreditLimit => 'الحد الائتماني';

  @override
  String get loanFieldRemaining => 'الدين المتبقي';

  @override
  String get loanFieldRate => 'الفائدة السنوية';

  @override
  String get loanReviewTerm =>
      'المدة الأصلية غير معروفة. تحقق من المدة مع البنك بعد الحذف.';

  @override
  String get loanFieldTermMonths => 'المدة (أشهر)';

  @override
  String get loanFieldPaymentDay => 'يوم السداد';

  @override
  String get loanFieldGraceEnd => 'نهاية فترة السماح';

  @override
  String get loanFieldGraceDays => 'فترة السماح (أيام)';

  @override
  String get loanFieldNotes => 'ملاحظات';

  @override
  String get loanValidationName => 'أدخل عنواناً';

  @override
  String get loanValidationAmount => 'أدخل مبلغاً صحيحاً';

  @override
  String get loanCreateAction => 'إضافة قرض';

  @override
  String get loanPayAction => 'سداد';

  @override
  String get loanAvailableCredit => 'المتاح';

  @override
  String get loanClosedBadge => 'مغلق';

  @override
  String get loanArchiveAction => 'وضع علامة مغلق';

  @override
  String get loanRestoreAction => 'إعادة فتح';

  @override
  String get loanPaidLabel => 'المدفوع';

  @override
  String get loanOverpaymentRemaining => 'الفوائد المتبقية';

  @override
  String get loanNextPaymentDate => 'الدفعة القادمة';

  @override
  String get loanPaymentRegular => 'عادي';

  @override
  String get loanPaymentEarly => 'مبكر';

  @override
  String get loanPrincipalPart => 'أصل الدين';

  @override
  String get loanInterestPart => 'الفوائد';

  @override
  String get loanStrategyReduceTerm => 'تقليل المدة';

  @override
  String get loanStrategyReducePayment => 'تقليل القسط';

  @override
  String get loanSavedInterest => 'الفوائد الموفرة';

  @override
  String get loanMonthsSaved => 'الأشهر الموفرة';

  @override
  String get loanNewMonthlyPayment => 'القسط الشهري الجديد';

  @override
  String get loanCreateTransaction => 'إنشاء معاملة في المحفظة';

  @override
  String get loanScheduleTab => 'الجدول';

  @override
  String get loanHistoryTab => 'السجل';

  @override
  String get loanNoSchedule => 'لا توجد دفعات مجدولة';

  @override
  String get loanNoPayments => 'لا توجد دفعات مسجلة بعد';

  @override
  String get loanSaveAction => 'حفظ';

  @override
  String get loanEditAction => 'تعديل';

  @override
  String get loanDeleteAction => 'حذف';

  @override
  String loanOverdueDays(int days) {
    return 'متأخر بـ $days ي.';
  }

  @override
  String get loanNotFound => 'القرض غير موجود';

  @override
  String get loanFieldStartDate => 'تاريخ البدء';

  @override
  String get loanValidationRemainingExceedsPrincipal =>
      'المتبقي لا يمكن أن يتجاوز الأصل';

  @override
  String get loanValidationTerm => 'أدخل مدة من 1 إلى 600 شهر';

  @override
  String get loanValidationRate => 'أدخل نسبة من 0 إلى 999٪';

  @override
  String get loanPaymentExceedsBalance => 'مبلغ السداد يتجاوز الدين المتبقي';

  @override
  String get loanAddCard => 'إضافة بطاقة';

  @override
  String get loanAddDebt => 'إضافة دين';

  @override
  String get loanDebtAmount => 'مبلغ الدين';

  @override
  String get loanReceiveAction => 'استلام';

  @override
  String get transferFullBalance => 'كامل الرصيد';

  @override
  String get loanPaymentDate => 'تاريخ الدفع';

  @override
  String loanWalletAmountHint(String amount) {
    return 'المحفظة: $amount';
  }

  @override
  String get loanCategoryCredit => 'قرض';

  @override
  String get loanSchemeAnnuityHint => 'أقساط شهرية متساوية';

  @override
  String get loanSchemeDifferentiatedHint => 'الأقساط تتناقص كل شهر';

  @override
  String get loanSectionMain => 'الأساسيات';

  @override
  String get loanSectionTerms => 'الشروط';

  @override
  String get loanSectionSchedule => 'الجدول والمحفظة';

  @override
  String get loanNotSet => 'غير محدد';

  @override
  String loanPaymentDayValue(int day) {
    return 'اليوم $day';
  }

  @override
  String get loanTotalInterest => 'إجمالي الفوائد';

  @override
  String get shoppingNoWallet => 'بلا محفظة';

  @override
  String get loanFullPrincipal => 'كامل أصل الدين';

  @override
  String get loanBalanceAfterPayment => 'الرصيد بعد الدفع';

  @override
  String get clearAmount => 'مسح المبلغ';

  @override
  String get shopProduce => 'فواكه وخضروات';

  @override
  String get shopDairy => 'ألبان';

  @override
  String get shopMeat => 'لحوم وأسماك';

  @override
  String get shopDrinks => 'مشروبات';

  @override
  String get shopPantry => 'مؤن';

  @override
  String get shopHousehold => 'منزل';

  @override
  String get shopOther => 'أخرى';

  @override
  String get shopAdd => 'إضافة';

  @override
  String get shopMilk => 'حليب';

  @override
  String get shopBread => 'خبز';

  @override
  String get shopEggs => 'بيض';

  @override
  String get shopRice => 'أرز';

  @override
  String get shopPasta => 'معكرونة';

  @override
  String get shopOil => 'زيت';

  @override
  String get shopSoap => 'صابون';

  @override
  String get shopDetergent => 'مسحوق غسيل';

  @override
  String get shopBags => 'أكياس نفايات';

  @override
  String get shopWater => 'ماء';

  @override
  String get shopSnacks => 'وجبات خفيفة';

  @override
  String get shopWipes => 'مناديل مبللة';

  @override
  String get undoDeleted => 'تم الحذف';

  @override
  String get undoArchived => 'تمت الأرشفة';

  @override
  String get undoRestored => 'تمت الاستعادة';

  @override
  String get shopBulk => 'إضافة عدة منتجات';

  @override
  String get shopLiteral => 'الاحتفاظ بالأسماء';

  @override
  String get shopMerge => 'زيادة الكمية';

  @override
  String get shopMissing => 'بلا سعر';

  @override
  String get shopPlan => 'الخطة';

  @override
  String get shopForecast => 'مقارنة بالخطة';

  @override
  String get shopActual => 'سعر الوحدة الفعلي';

  @override
  String get shopMode => 'وضع التسوق';

  @override
  String get shopFinish => 'إنهاء التسوق';

  @override
  String get shopMove => 'نقل الباقي إلى قائمة جديدة';

  @override
  String get shopTemplate => 'قالب';

  @override
  String get shopRefresh => 'تحديث الأسعار';

  @override
  String get shopHistory => 'سجل الأسعار';

  @override
  String get shopPin => 'المفضلة';

  @override
  String get shopClear => 'مسح الاقتراحات والمفضلة';

  @override
  String get shopBarcode => 'الباركود';

  @override
  String get shopReceipt => 'الإيصال';

  @override
  String get shopScanError => 'تعذرت قراءة الصورة';

  @override
  String get shopManual => 'يدوي';

  @override
  String get shopRecent => 'الأخيرة';

  @override
  String get shopFrequent => 'متكرر';

  @override
  String get periodLastYear => 'العام الماضي';

  @override
  String get profileCurrencyAndRates => 'العملة وأسعار الصرف';

  @override
  String get profileSecurity => 'الأمان';

  @override
  String get shopCamera => 'الكاميرا';

  @override
  String get shopGallery => 'ملف';

  @override
  String get planFree => 'المتاح هذا الشهر';

  @override
  String get planDaily => 'يوميًا';

  @override
  String get planGoals => 'أهداف الادخار';

  @override
  String get planTarget => 'المبلغ المستهدف';

  @override
  String get planDeposit => 'ادخار';

  @override
  String get planRelease => 'تحرير';

  @override
  String get planDue => 'التاريخ المستهدف';

  @override
  String get planNote =>
      'تقدير لهذه المحفظة دون الدخل المستقبلي. تحقّق من تكرار المصروفات الدورية والقروض بنفس العملة.';

  @override
  String get planRemove => 'حذف الهدف وتحرير المدخرات؟';

  @override
  String get planPin => 'تثبيت القالب';

  @override
  String get planUnpin => 'إلغاء تثبيت القالب';

  @override
  String get planChange => 'التغير عن الفترة السابقة';

  @override
  String get planLargest => 'أكبر تغير';

  @override
  String get planLeft => 'المتبقي';

  @override
  String get uxMore => 'المزيد';

  @override
  String get uxNav => 'الشريط السفلي';

  @override
  String get uxHow => 'كيف يتم الحساب؟';

  @override
  String get uxShort => 'العجز';

  @override
  String get uxOver => 'تجاوز الميزانية';

  @override
  String get uxCreate => 'إنشاء هدف';

  @override
  String get uxLimit => 'المبلغ المتاح';

  @override
  String get uxExtra => 'يتجاوز الرصيد المتاح. متابعة؟';

  @override
  String get uxAgain => 'حفظ وإضافة أخرى';

  @override
  String get uxDraft => 'استعادة المسودة؟';

  @override
  String get uxOpening => 'الرصيد الأولي';

  @override
  String get uxSkip => 'تخطي';

  @override
  String get uxBackup => 'آخر نسخة احتياطية';

  @override
  String get uxLargest => 'أكبر مصروف';

  @override
  String get uxHint =>
      'اضغط مطولًا على + للاختصارات. اسحب لليسار لتكرار العملية.';

  @override
  String get uxAfter => 'بعد الشراء';

  @override
  String get uxTrack => 'ما الذي تريد تتبعه؟';

  @override
  String get uxFail => 'تعذر الحفظ. حاول مجددًا.';

  @override
  String get uxFinish => 'تحقق الهدف!';

  @override
  String get uxNew => 'جديد في هذه الفترة';

  @override
  String get uxGoalsEmpty => 'أنشئ هدفًا وادخر المال دون تغيير رصيد المحفظة.';

  @override
  String get uxChart => 'تغيير الرسم';

  @override
  String get uxSaved => 'تم حفظ العملية';

  @override
  String get uxRise => 'زادت المصروفات بمقدار';

  @override
  String get uxFall => 'انخفضت المصروفات بمقدار';

  @override
  String get uxNoBackup => 'لا توجد نسخ احتياطية';

  @override
  String get walletCurrencyLocked =>
      'تحتوي المحفظة على بيانات. لاستخدام عملة أخرى، أنشئ محفظة وحوّل الأموال إليها.';

  @override
  String get monthPlanTitle => 'الخطة الشهرية';

  @override
  String get missedTransactions => 'المعاملات الفائتة';

  @override
  String get hideKeypad => 'إخفاء لوحة المفاتيح';
}
