// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get betweenWallets => '账户间转账';

  @override
  String get shoppingAfterAll => '全部购买后';

  @override
  String get loanUsed => '已用额度';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get bottomSheetClose => '关闭';

  @override
  String get light => '浅色';

  @override
  String get dark => '深色';

  @override
  String get homeButtonIncome => '收入';

  @override
  String get homeButtonExpense => '支出';

  @override
  String get profileTitle => '设置';

  @override
  String get profileTheme => '主题';

  @override
  String get profileMainCurrency => '主货币';

  @override
  String get profileSupport => '支持';

  @override
  String get profileEdit => '编辑';

  @override
  String get settingWalletTitleAdd => '创建钱包';

  @override
  String get settingWalletTitleUpdate => '当前钱包设置';

  @override
  String get settingWalletName => '名称*';

  @override
  String get settingWalletDescription => '备注';

  @override
  String get settingWalletCurrency => '货币*';

  @override
  String get settingWalletShowBalance => '在首页显示余额';

  @override
  String get settingWalletIsRoundUp => '金额四舍五入取整';

  @override
  String get settingWalletButtonAdd => '添加钱包';

  @override
  String get settingWalletButtonSave => '保存';

  @override
  String get settingWalletErrorName => '请输入名称';

  @override
  String get settingWalletErrorCurrency => '请选择货币';

  @override
  String get walletItemName => '名称';

  @override
  String get walletItemDescription => '备注';

  @override
  String get currentWalletBottomTitle => '您的钱包';

  @override
  String get tranItemToday => '今天';

  @override
  String get tranItemYesterday => '昨天';

  @override
  String get tranItemIncome => '收入来源:';

  @override
  String get tranItemExpense => '支出项目:';

  @override
  String get tranItemErrorAmount => '请输入金额';

  @override
  String get tranItemErrorCategory => '请输入分类';

  @override
  String get dialogDeleteTitle => '确认';

  @override
  String get dialogDeleteContent => '确定要删除此项吗？';

  @override
  String get dialogDeleteDelete => '删除';

  @override
  String get dialogDeleteCancel => '取消';

  @override
  String get analyticsTitle => '统计分析';

  @override
  String get analyticsCategoryItemCount => '笔交易';

  @override
  String analyticsCategoryPeriod(String period) {
    return '$period';
  }

  @override
  String analyticsCategoryEmpty(String period) {
    return '$period 暂无分析数据';
  }

  @override
  String get analyticsCategoryEmptyDesc => '添加交易记录或选择其他时间段以查看详细分析图表。';

  @override
  String get analyticsIncome => '收入';

  @override
  String get analyticsExpenses => '支出';

  @override
  String get analyticsTotal => '总计';

  @override
  String get analyticsTurnover => '收支总额';

  @override
  String get analyticsTotalPeriod => '总计';

  @override
  String get walletFieldEmpty => '选择钱包';

  @override
  String get transferTitle => '钱包间转账';

  @override
  String get transferAmount => '金额';

  @override
  String get transferExchangeRate => '汇率';

  @override
  String get transferTotal => '总计';

  @override
  String get transferDone => '完成';

  @override
  String get transferErrorWallet => '请选择不同的钱包';

  @override
  String transferDescription(String from, String to, String rate) {
    return '从 $from 转账至 $to，汇率 $rate';
  }

  @override
  String get from => '从';

  @override
  String get to => '至';

  @override
  String get rfcSalary => '工资';

  @override
  String get rfcBonuses => '奖金';

  @override
  String get rfcGifts => '礼金';

  @override
  String get rfcSales => '销售';

  @override
  String get rfcInvestments => '投资收益';

  @override
  String get rfcRent => '租金收入';

  @override
  String get rfcFreelance => '自由职业';

  @override
  String get rfcDividends => '股息';

  @override
  String get rfcTaxRefunds => '退税';

  @override
  String get rfcCashback => '返现';

  @override
  String get rfcOtherIncome => '其他收入';

  @override
  String get rfcFoodAndDrinks => '餐饮';

  @override
  String get rfcGroceries => '生鲜百货';

  @override
  String get rfcRestaurantsAndCafes => '餐厅咖啡';

  @override
  String get rfcTransport => '交通';

  @override
  String get rfcPublicTransport => '公共交通';

  @override
  String get rfcPrivateTransport => '私人交通';

  @override
  String get rfcFuel => '燃油';

  @override
  String get rfcParking => '停车';

  @override
  String get rfcHousing => '住房';

  @override
  String get rfcRentExpenses => '房租';

  @override
  String get rfcMortgage => '房贷';

  @override
  String get rfcUtilities => '水电煤';

  @override
  String get rfcRepairsAndMaintenance => '维修保养';

  @override
  String get rfcClothingAndFootwear => '服饰鞋包';

  @override
  String get rfcHealth => '健康医疗';

  @override
  String get rfcMedicine => '药品';

  @override
  String get rfcInsurance => '保险';

  @override
  String get rfcDoctorVisits => '就医';

  @override
  String get rfcEntertainment => '娱乐';

  @override
  String get rfcMoviesAndTheater => '电影演出';

  @override
  String get rfcTravelAndVacations => '旅游度假';

  @override
  String get rfcHobbies => '兴趣爱好';

  @override
  String get rfcSportsAndFitness => '运动健身';

  @override
  String get rfcGymMemberships => '健身房会员';

  @override
  String get rfcSportsEvents => '体育赛事';

  @override
  String get rfcEducation => '教育';

  @override
  String get rfcCoursesAndTraining => '课程培训';

  @override
  String get rfcLearningMaterials => '学习资料';

  @override
  String get rfcLoansAndDebts => '借贷与债务';

  @override
  String get rfcLoanPayments => '还款';

  @override
  String get rfcLoanInterest => '贷款利息';

  @override
  String get rfcPets => '宠物';

  @override
  String get rfcFoodAndCare => '食品与护理';

  @override
  String get rfcVeterinary => '宠物医院';

  @override
  String get rfcGiftsAndCharity => '礼物与慈善';

  @override
  String get rfcInternetAndCommunication => '网络通讯';

  @override
  String get rfcPersonalExpenses => '个人消费';

  @override
  String get rfcInvestmentsExpenses => '投资';

  @override
  String get rfcOtherExpenses => '其他支出';

  @override
  String get rfcTransfer => '转账';

  @override
  String get rfcAuto => '汽车';

  @override
  String get rfcAutoFuel => '加油';

  @override
  String get rfcAutoMaintenance => '保养';

  @override
  String get rfcAutoInsurance => '车险';

  @override
  String get rfcAutoRepairs => '维修';

  @override
  String get rfcAutoParking => '停车';

  @override
  String get rfcAutoCarTolls => '过路费';

  @override
  String get rfcAutoCarWash => '洗车';

  @override
  String get rfcAutoTires => '轮胎';

  @override
  String get rfcAutoRegistration => '登记';

  @override
  String get settingTranTitle => '编辑';

  @override
  String get settingTranTitleNew => '新交易';

  @override
  String get settingTranSave => '保存';

  @override
  String get settingTranIncome => '收入';

  @override
  String get settingTranExpenses => '支出';

  @override
  String get settingTranDescription => '备注';

  @override
  String get totalSum => '当前余额';

  @override
  String get incomesSum => '收入';

  @override
  String get expensesSum => '支出';

  @override
  String get backupTitle => '备份与恢复';

  @override
  String get backupButton => '备份与恢复';

  @override
  String get backupFilename => '文件名';

  @override
  String get backupSize => '大小';

  @override
  String get backupArchiving => '创建备份';

  @override
  String get backupRecovery => '从备份恢复';

  @override
  String get walletsTitle => '我的钱包';

  @override
  String get walletsButton => '我的钱包';

  @override
  String get transactionsTitle => '交易记录';

  @override
  String get error => '错误';

  @override
  String get success => '成功';

  @override
  String get backupSavedSuccess => '备份保存成功';

  @override
  String get backupRestoredSuccess => '数据恢复成功';

  @override
  String get backupCancelled => '已取消保存备份';

  @override
  String get backupErrorMsg => '所选文件不是有效的 Pecunia 备份';

  @override
  String get backupRestoreConfirmTitle => '恢复数据？';

  @override
  String get backupRestoreConfirmContent => '当前数据将被所选备份文件完全覆盖，此操作无法撤销。';

  @override
  String get appLockTitle => '应用已锁定';

  @override
  String get appLockSubtitle => '解锁以查看您的财务数据';

  @override
  String get appLockPinLabel => 'PIN 码';

  @override
  String get appLockPinError => 'PIN 码错误';

  @override
  String get appLockUnlock => '解锁';

  @override
  String get appLockUseBiometric => '使用生物识别';

  @override
  String get appLockBiometricReason => '解锁 Pecunia';

  @override
  String get appLockEnable => '应用锁';

  @override
  String get appLockSetPinTitle => '设置应用锁 PIN 码';

  @override
  String get appLockSetPinContent => '请设置至少 4 位数字的 PIN 码';

  @override
  String get appLockSavePin => '保存 PIN 码';

  @override
  String get appLockBiometricEnable => '使用生物识别解锁';

  @override
  String get appLockChangePin => '更改 PIN 码';

  @override
  String get appLockChangePinTitle => '更改应用锁 PIN 码';

  @override
  String get appLockBiometricError => '生物识别验证失败';

  @override
  String get labelSubcategory => '子分类';

  @override
  String get startupErrorTitle => '应用启动失败';

  @override
  String get startupErrorRetry => '重试';

  @override
  String get dataLoadError => '数据加载失败';

  @override
  String get routeErrorTitle => '页面未找到';

  @override
  String get routeErrorHome => '返回首页';

  @override
  String get walletDeleteLastError => '无法删除最后一个钱包';

  @override
  String get monthlySummary => '月度汇总';

  @override
  String get searchPlaceholder => '按备注、分类或金额搜索...';

  @override
  String get emptySearchTitle => '未找到结果';

  @override
  String get emptySearchDesc => '请尝试更改搜索条件或清除筛选。';

  @override
  String get emptyTransactionsTitle => '暂无交易';

  @override
  String get emptyTransactionsDesc => '所选时间段内该分类下没有交易记录。';

  @override
  String get totalForPeriod => '本周期总计';

  @override
  String get dateToday => '今天';

  @override
  String get dateTomorrow => '明天';

  @override
  String get timeLabel => '时间';

  @override
  String get dateYesterday => '昨天';

  @override
  String get emptyHistoryTitle => '历史记录为空';

  @override
  String get emptyHistoryDesc => '此钱包的近期交易将显示在这里。';

  @override
  String get profileDonate => '支持项目';

  @override
  String get donateTitle => '支持项目';

  @override
  String get donateThanks => '感谢使用 Pecunia！';

  @override
  String get donateDescription => '如果您喜欢这款应用，可以通过捐赠支持作者，或发送邮件提出您的意见和建议。';

  @override
  String get donateContactAuthor => '联系作者';

  @override
  String get donateCrypto => '加密货币捐赠';

  @override
  String get donateCopied => '地址已复制到剪贴板';

  @override
  String get categoriesTitle => '分类';

  @override
  String get categoriesButton => '分类';

  @override
  String get categoriesCustomSection => '自定义分类';

  @override
  String get categoriesBuiltInSection => '内置分类';

  @override
  String get categoriesAdd => '新建分类';

  @override
  String get categoriesAddSubcategory => '新建子分类';

  @override
  String get categoriesEdit => '编辑分类';

  @override
  String get categoriesEditSubcategory => '编辑子分类';

  @override
  String get categoriesNameHint => '分类名称';

  @override
  String get categoriesNameEmptyError => '请输入分类名称';

  @override
  String get categoriesIconLabel => '图标';

  @override
  String get categoriesArchive => '归档';

  @override
  String get categoriesRestore => '恢复';

  @override
  String get categoriesArchivedBadge => '已归档';

  @override
  String get categoriesShowArchived => '显示已归档';

  @override
  String get categoriesEmptyCustom => '暂无自定义分类';

  @override
  String get homeButtonTransfer => '转账';

  @override
  String get profileLanguage => '语言';

  @override
  String get profileAppearance => '外观';

  @override
  String get profileManagement => '管理';

  @override
  String get profileAbout => '关于';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get analyticsPeriodYear => '年';

  @override
  String get analyticsPeriodMonth => '月';

  @override
  String get analyticsPeriodDay => '日';

  @override
  String get analyticsPrevPeriod => '上一周期';

  @override
  String get analyticsNextPeriod => '下一周期';

  @override
  String transactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔交易',
    );
    return '$_temp0';
  }

  @override
  String get transferNeedTwoWallets => '转账至少需要两个钱包';

  @override
  String get swapWallets => '互换钱包';

  @override
  String get transferRateDirection => '反转汇率方向';

  @override
  String get backupDescription => '将数据库副本保存到设备，或从 .db 文件恢复数据。';

  @override
  String get backupRestoreConfirmAction => '恢复';

  @override
  String get balanceHidden => '已隐藏';

  @override
  String get categoryHide => '隐藏分类';

  @override
  String get categoryShow => '显示分类';

  @override
  String get walletEdit => '编辑钱包';

  @override
  String get searchClear => '清除搜索';

  @override
  String get navHome => '首页';

  @override
  String get periodThisMonth => '本月';

  @override
  String get periodLastMonth => '上月';

  @override
  String get periodCustom => '自定义';

  @override
  String get categoryAddShort => '添加';

  @override
  String get transactionDeleted => '交易已删除';

  @override
  String get undoAction => '撤销';

  @override
  String analyticsVsPrevious(String delta) {
    return '较上期 $delta';
  }

  @override
  String get analyticsAllWallets => '所有钱包';

  @override
  String budgetDialogTitle(String category) {
    return '月度限额：$category';
  }

  @override
  String get budgetMonthlyLimit => '月度限额';

  @override
  String get budgetClear => '移除';

  @override
  String get backupWrongPassword => '备份密码错误';

  @override
  String get backupPasswordCreateTitle => '保护备份';

  @override
  String get backupPasswordCreateHint => '请输入密码。在其他设备上或重新安装后恢复此备份时需要使用该密码。';

  @override
  String get backupPasswordRestoreTitle => '输入备份密码';

  @override
  String get backupPasswordRestoreHint => '请输入创建此备份时设置的密码。';

  @override
  String get backupPasswordLabel => '密码';

  @override
  String get backupPasswordConfirmLabel => '确认密码';

  @override
  String get backupPasswordEmptyError => '请输入密码';

  @override
  String get backupPasswordMismatchError => '两次输入的密码不一致';

  @override
  String get backupPasswordSubmit => '继续';

  @override
  String get tranRepeatLabel => '重复';

  @override
  String get tranRepeatNone => '不重复';

  @override
  String get tranRepeatWeekly => '每周';

  @override
  String get tranRepeatMonthly => '每月';

  @override
  String budgetWarningAlert(String category, int percent) {
    return '$category 预算已达 $percent%';
  }

  @override
  String budgetExceededAlert(String category, int percent) {
    return '$category 预算已超出 ($percent%)';
  }

  @override
  String get backupExportCsv => '导出 CSV';

  @override
  String get recurringTitle => '定期交易';

  @override
  String get recurringEmptyTitle => '暂无定期交易';

  @override
  String get recurringEmptySubtitle => '为订阅、房租或工资添加计划';

  @override
  String get recurringAdd => '新建定期规则';

  @override
  String get recurringEdit => '编辑规则';

  @override
  String get recurringPause => '暂停';

  @override
  String get recurringResume => '恢复';

  @override
  String get recurringPaused => '已暂停';

  @override
  String recurringNextRun(String date) {
    return '下次: $date';
  }

  @override
  String get currencyRatesTitle => '汇率设置';

  @override
  String get currencyRatesSubtitle => '用于将各钱包余额换算为主货币';

  @override
  String currencyRatesBaseInfo(String currency) {
    return '基准货币: $currency';
  }

  @override
  String get currencyRatesActiveSection => '钱包及自定义货币';

  @override
  String get currencyRatesOtherSection => '其他货币';

  @override
  String get currencyRatesCustomBadge => '自定义';

  @override
  String currencyRatesEditTitle(String from, String to) {
    return '$from 兑 $to 汇率';
  }

  @override
  String get currencyRatesUseDefault => '使用默认';

  @override
  String get currencyRatesResetAll => '全部重置';

  @override
  String get currencyRatesResetConfirm => '确定将所有自定义汇率重置为默认值吗？';

  @override
  String get currencyRatesAdd => '添加货币';

  @override
  String get backupImportCsv => '导入 CSV';

  @override
  String get backupImportCsvAction => '导入';

  @override
  String get backupCsvEmpty => 'CSV 中未找到有效交易';

  @override
  String backupCsvPreviewCount(int count) {
    return '待导入交易: $count 笔';
  }

  @override
  String backupCsvPreviewNewWallets(String wallets) {
    return '将新建钱包: $wallets';
  }

  @override
  String backupCsvPreviewSkipped(int count) {
    return '已跳过无效行: $count 行';
  }

  @override
  String backupCsvImported(int count) {
    return '已导入 $count 笔交易';
  }

  @override
  String get walletLabel => '钱包';

  @override
  String get currencyRatesSourceSection => '汇率来源';

  @override
  String get currencyRatesSourceFawaz => 'Fawaz Ahmed API';

  @override
  String get currencyRatesSourceFawazDesc => 'jsDelivr CDN · 150+ 种货币，每日更新';

  @override
  String get currencyRatesSourceExchangeRate => 'ExchangeRate-API';

  @override
  String get currencyRatesSourceExchangeRateDesc =>
      'Open Access · 150+ 种货币，每日更新';

  @override
  String get currencyRatesSourceManual => '手动（离线）';

  @override
  String get currencyRatesSourceManualDesc => '无网络请求，使用内置和自定义汇率';

  @override
  String get currencyRatesUpdating => '正在更新汇率...';

  @override
  String currencyRatesUpdatedAt(String date) {
    return '更新时间: $date';
  }

  @override
  String get currencyRatesNeverUpdated => '尚未更新';

  @override
  String get currencyRatesOfflineHint => '自动更新已禁用';

  @override
  String get currencyRatesUpdateNow => '立即更新';

  @override
  String get currencyRatesRetry => '重试';

  @override
  String get currencyRatesUpdateError => '无法更新汇率，正在使用缓存。';

  @override
  String currencyRatesFallbackNotice(String source) {
    return '已通过备用来源更新 ($source)';
  }

  @override
  String get currencyRatesApiBadge => 'API';

  @override
  String get currencyRatesAttribution => '汇率由 ExchangeRate-API 提供';

  @override
  String currencyRatesMarketHint(String from, String rate, String to) {
    return '市场汇率: 1 $from = $rate $to';
  }

  @override
  String transferDescriptionSameCurrency(String from, String to) {
    return '从 $from 转账至 $to';
  }

  @override
  String get currencyRatesUpdateErrorNoCache => '无法更新汇率，正在使用内置汇率。';

  @override
  String get currencyRatesInvalidError => '请输入有效的正数汇率';

  @override
  String get currencyRatesNoRateBadge => '无汇率';

  @override
  String currencyRatesDefaultHint(String from, String rate, String to) {
    return '内置汇率: 1 $from = $rate $to';
  }

  @override
  String get resetFilters => '重置筛选';

  @override
  String get appLockDelay => '自动锁定延迟';

  @override
  String get appLockDelayImmediate => '立即';

  @override
  String appLockDelaySeconds(int seconds) {
    return '$seconds秒';
  }

  @override
  String appLockDelayMinutes(int minutes) {
    return '$minutes分钟';
  }

  @override
  String get walletEditTooltip => '编辑钱包';

  @override
  String get dateRangeLast7Days => '最近7天';

  @override
  String get dateRangeLast30Days => '最近30天';

  @override
  String get dateRangeThisYear => '今年';

  @override
  String get datePickerSelectRange => '选择时间段';

  @override
  String get datePickerSelectDate => '选择日期';

  @override
  String get datePickerApply => '应用';

  @override
  String get listsTitle => '清单';

  @override
  String get shoppingListsTitle => '购物清单';

  @override
  String get listsPlaceholderSubtitle => '购物清单功能即将推出。';

  @override
  String get shoppingListsActiveTab => '进行中';

  @override
  String get shoppingListsArchiveTab => '已归档';

  @override
  String get shoppingListsEmptyTitle => '暂无购物清单';

  @override
  String get shoppingListsEmptySubtitle => '创建清单以勾选商品、跟踪预算上限并一键转为支出。';

  @override
  String get shoppingListsArchiveEmptyTitle => '归档为空';

  @override
  String get shoppingListsArchiveEmptySubtitle => '已归档的购物清单将显示在这里。';

  @override
  String get shoppingListCreateTitle => '新建清单';

  @override
  String get shoppingListEditTitle => '编辑清单';

  @override
  String get shoppingListNameLabel => '清单名称';

  @override
  String get shoppingListNameHint => '例如：日用品';

  @override
  String get shoppingListTitleRequired => '请输入清单名称';

  @override
  String get shoppingListLimitLabel => '预算上限';

  @override
  String get shoppingListLimitHint => '可选';

  @override
  String get shoppingListWalletLabel => '钱包';

  @override
  String shoppingListBoughtProgress(Object checked, Object total) {
    return '已购 $checked / $total';
  }

  @override
  String get shoppingListEditAction => '编辑';

  @override
  String get shoppingListArchiveAction => '归档';

  @override
  String get shoppingListRestoreAction => '恢复';

  @override
  String get shoppingListLinkedBadge => '已计入支出';

  @override
  String shoppingProjectedOverage(Object amount) {
    return '预计超出预算 $amount';
  }

  @override
  String shoppingListLimitExceededShort(Object amount) {
    return '超出 $amount';
  }

  @override
  String shoppingListLimitWarningShort(Object percent) {
    return '已用 $percent%';
  }

  @override
  String get shoppingListArchivedToast => '清单已归档';

  @override
  String get shoppingListRestoredToast => '清单已恢复';

  @override
  String get shoppingListUndoAction => '撤销';

  @override
  String get shoppingListNotFound => '未找到购物清单';

  @override
  String get shoppingListCheckedTotalLabel => '已购';

  @override
  String get shoppingListPlannedTotalLabel => '总计';

  @override
  String get shoppingListAddLimitButton => '设置上限';

  @override
  String shoppingListTotalPlannedValue(Object amount) {
    return '清单总计：$amount';
  }

  @override
  String shoppingListLimitExceededBanner(Object amount) {
    return '已超出预算 $amount';
  }

  @override
  String shoppingListLimitWarningBanner(Object percent, Object remaining) {
    return '已使用 $percent% · 剩余 $remaining';
  }

  @override
  String shoppingListLimitRemainingText(Object amount) {
    return '剩余预算：$amount';
  }

  @override
  String get shoppingListTransferToExpense => '转为支出';

  @override
  String shoppingListTransferWithAmount(Object amount) {
    return '转为支出 · $amount';
  }

  @override
  String get shoppingListTransferredPrompt => '支出已保存并关联';

  @override
  String get shoppingListLinkedExpenseTitle => '已关联支出';

  @override
  String get shoppingListSyncAmountAction => '更新支出金额';

  @override
  String get shoppingListLinkedAmountUpdated => '支出金额已更新';

  @override
  String get shoppingListUnlinkAction => '取消关联';

  @override
  String get shoppingListLinkExistingAction => '关联已有支出';

  @override
  String get shoppingListNoExpensesToLink => '此钱包暂无最近支出';

  @override
  String get shoppingListEmptyItemsTitle => '清单为空';

  @override
  String get shoppingListEmptyItemsSubtitle => '在下方添加商品，价格可稍后填写。';

  @override
  String shoppingListCheckedSection(Object count) {
    return '已购 ($count)';
  }

  @override
  String get shoppingItemAddHint => '添加商品...';

  @override
  String get shoppingItemPriceHint => '价格';

  @override
  String get shoppingItemEditTitle => '编辑商品';

  @override
  String get shoppingItemNameLabel => '商品名称';

  @override
  String get shoppingItemNameRequired => '请输入商品名称';

  @override
  String get shoppingItemPriceLabel => '单价';

  @override
  String get shoppingListDuplicateAction => '复制清单';

  @override
  String get shoppingListDuplicatedToast => '清单已复制';

  @override
  String get shoppingListUncheckAllAction => '取消全选';

  @override
  String get shoppingListClearCheckedAction => '清除已购';

  @override
  String get shoppingListArchivedBanner => '已归档清单 — 仅查看';

  @override
  String get shoppingItemDeletedToast => '商品已删除';

  @override
  String get shoppingItemInvalidNumber => '请输入有效数字';

  @override
  String get shoppingItemQuantityLabel => '数量';

  @override
  String shoppingItemLineTotal(Object amount) {
    return '小计：$amount';
  }

  @override
  String get shoppingListLimitReachedText => '已达上限';

  @override
  String get searchListsHint => '搜索清单...';

  @override
  String get searchLoansHint => '搜索贷款...';

  @override
  String get searchItemsHint => '搜索商品...';

  @override
  String get searchNothingFound => '未找到结果';

  @override
  String shoppingListCopyTitle(String title) {
    return '$title（副本）';
  }

  @override
  String get shoppingListDeletedToast => '清单已删除';

  @override
  String get shoppingListCheckedClearedToast => '已删除勾选商品';

  @override
  String get shoppingUnitPcs => '件';

  @override
  String get shoppingUnitKg => '公斤';

  @override
  String get shoppingUnitG => '克';

  @override
  String get shoppingUnitL => '升';

  @override
  String get shoppingUnitMl => '毫升';

  @override
  String get shoppingUnitPack => '包';

  @override
  String get shoppingItemEditPriceHint => '编辑价格';

  @override
  String get shoppingItemUnitLabel => '单位';

  @override
  String get shoppingListLinkSearchHint => '搜索支出...';

  @override
  String get shoppingItemReorderHint => '重新排序';

  @override
  String get loansTitle => '贷款';

  @override
  String get loansEmptyTitle => '暂无贷款';

  @override
  String get loansEmptySubtitle => '跟踪房贷、车贷、信用卡和个人借贷及还款计划。';

  @override
  String get loansEmptyFiltered => '该分类下暂无内容';

  @override
  String get loansTotalDebt => '总负债';

  @override
  String loansActiveCount(int count) {
    return '$count 笔进行中';
  }

  @override
  String get loanMonthlyPayment => '月供';

  @override
  String get loanOwedToMe => '别人欠我';

  @override
  String get loanIOwe => '我欠别人';

  @override
  String loanUpcomingPayment(String name) {
    return '即将到期: $name';
  }

  @override
  String get loanDueToday => '今日应还';

  @override
  String loanDueInDays(int days) {
    return '$days 天后到期';
  }

  @override
  String get loanFilterAll => '全部';

  @override
  String get loanFilterCredits => '贷款';

  @override
  String get loanFilterCreditCards => '信用卡';

  @override
  String get loanFilterDebts => '债务';

  @override
  String get loanFilterClosed => '已结清';

  @override
  String get loanFormNewTitle => '新建贷款';

  @override
  String get loanFormEditTitle => '编辑贷款';

  @override
  String get loanTypeAnnuity => '等额本息';

  @override
  String get loanTypeDifferentiated => '等额本金';

  @override
  String get loanTypeCreditCard => '信用卡';

  @override
  String get loanTypePersonalDebt => '个人借贷';

  @override
  String get loanFieldName => '标题';

  @override
  String get loanFieldLender => '银行 / 放款方';

  @override
  String get loanFieldPerson => '对方';

  @override
  String get loanFieldPrincipal => '贷款金额';

  @override
  String get loanFieldCreditLimit => '信用额度';

  @override
  String get loanFieldRemaining => '剩余欠款';

  @override
  String get loanFieldRate => '年利率';

  @override
  String get loanReviewTerm => '原始期限未知。删除后请向银行核实期限。';

  @override
  String get loanFieldTermMonths => '期限（月）';

  @override
  String get loanFieldPaymentDay => '还款日';

  @override
  String get loanFieldGraceEnd => '免息期结束';

  @override
  String get loanFieldGraceDays => '免息期（天）';

  @override
  String get loanFieldNotes => '备注';

  @override
  String get loanValidationName => '请输入标题';

  @override
  String get loanValidationAmount => '请输入有效金额';

  @override
  String get loanCreateAction => '添加贷款';

  @override
  String get loanPayAction => '还款';

  @override
  String get loanAvailableCredit => '可用额度';

  @override
  String get loanClosedBadge => '已结清';

  @override
  String get loanArchiveAction => '标记为已结清';

  @override
  String get loanRestoreAction => '重新开启';

  @override
  String get loanPaidLabel => '已还';

  @override
  String get loanOverpaymentRemaining => '剩余利息';

  @override
  String get loanNextPaymentDate => '下次还款';

  @override
  String get loanPaymentRegular => '正常';

  @override
  String get loanPaymentEarly => '提前';

  @override
  String get loanPrincipalPart => '本金';

  @override
  String get loanInterestPart => '利息';

  @override
  String get loanStrategyReduceTerm => '缩短期限';

  @override
  String get loanStrategyReducePayment => '减少月供';

  @override
  String get loanSavedInterest => '节省利息';

  @override
  String get loanMonthsSaved => '节省月数';

  @override
  String get loanNewMonthlyPayment => '新月供';

  @override
  String get loanCreateTransaction => '创建钱包交易';

  @override
  String get loanScheduleTab => '计划';

  @override
  String get loanHistoryTab => '记录';

  @override
  String get loanNoSchedule => '暂无还款计划';

  @override
  String get loanNoPayments => '暂无还款记录';

  @override
  String get loanSaveAction => '保存';

  @override
  String get loanEditAction => '编辑';

  @override
  String get loanDeleteAction => '删除';

  @override
  String loanOverdueDays(int days) {
    return '已逾期 $days 天';
  }

  @override
  String get loanNotFound => '未找到贷款';

  @override
  String get loanFieldStartDate => '开始日期';

  @override
  String get loanValidationRemainingExceedsPrincipal => '剩余金额不能超过本金';

  @override
  String get loanValidationTerm => '请输入 1 到 600 个月的期限';

  @override
  String get loanValidationRate => '请输入 0 到 999% 之间的利率';

  @override
  String get loanPaymentExceedsBalance => '偿还本金不能超过剩余债务';

  @override
  String get loanAddCard => '添加卡片';

  @override
  String get loanAddDebt => '添加债务';

  @override
  String get loanDebtAmount => '债务金额';

  @override
  String get loanReceiveAction => '收款';

  @override
  String get transferFullBalance => '全部余额';

  @override
  String get loanPaymentDate => '付款日期';

  @override
  String loanWalletAmountHint(String amount) {
    return '钱包: $amount';
  }

  @override
  String get loanCategoryCredit => '贷款';

  @override
  String get loanSchemeAnnuityHint => '每月等额还款';

  @override
  String get loanSchemeDifferentiatedHint => '每月还款递减';

  @override
  String get loanSectionMain => '基本信息';

  @override
  String get loanSectionTerms => '条款';

  @override
  String get loanSectionSchedule => '计划与钱包';

  @override
  String get loanNotSet => '未设置';

  @override
  String loanPaymentDayValue(int day) {
    return '每月 $day 日';
  }

  @override
  String get loanTotalInterest => '总利息';

  @override
  String get shoppingNoWallet => '无钱包';

  @override
  String get loanFullPrincipal => '全部本金';

  @override
  String get loanBalanceAfterPayment => '还款后余额';

  @override
  String get clearAmount => '清空金额';

  @override
  String get shopProduce => '水果蔬菜';

  @override
  String get shopDairy => '乳制品';

  @override
  String get shopMeat => '肉类和鱼类';

  @override
  String get shopDrinks => '饮料';

  @override
  String get shopPantry => '食品';

  @override
  String get shopHousehold => '家居';

  @override
  String get shopOther => '其他';

  @override
  String get shopAdd => '添加';

  @override
  String get shopMilk => '牛奶';

  @override
  String get shopBread => '面包';

  @override
  String get shopEggs => '鸡蛋';

  @override
  String get shopRice => '大米';

  @override
  String get shopPasta => '意面';

  @override
  String get shopOil => '食用油';

  @override
  String get shopSoap => '肥皂';

  @override
  String get shopDetergent => '洗衣液';

  @override
  String get shopBags => '垃圾袋';

  @override
  String get shopWater => '水';

  @override
  String get shopSnacks => '零食';

  @override
  String get shopWipes => '湿巾';

  @override
  String get undoDeleted => '已删除';

  @override
  String get undoArchived => '已归档';

  @override
  String get undoRestored => '已恢复';

  @override
  String get shopBulk => '批量添加商品';

  @override
  String get shopLiteral => '保留输入的名称';

  @override
  String get shopMerge => '增加数量';

  @override
  String get shopMissing => '无价格';

  @override
  String get shopPlan => '计划';

  @override
  String get shopForecast => '与计划相比';

  @override
  String get shopActual => '实际单价';

  @override
  String get shopMode => '购物模式';

  @override
  String get shopFinish => '完成购物';

  @override
  String get shopMove => '将剩余商品移至新清单';

  @override
  String get shopTemplate => '模板';

  @override
  String get shopRefresh => '更新价格';

  @override
  String get shopHistory => '价格历史';

  @override
  String get shopPin => '收藏';

  @override
  String get shopClear => '清除建议和收藏';

  @override
  String get shopBarcode => '条形码';

  @override
  String get shopReceipt => '收据';

  @override
  String get shopScanError => '无法识别照片';

  @override
  String get shopManual => '手动排序';

  @override
  String get shopRecent => '最近';

  @override
  String get shopFrequent => '常买';

  @override
  String get periodLastYear => '去年';

  @override
  String get profileCurrencyAndRates => '货币与汇率';

  @override
  String get profileSecurity => '安全';

  @override
  String get shopCamera => '相机';

  @override
  String get shopGallery => '文件';

  @override
  String get planFree => '本月可用';

  @override
  String get planDaily => '每天';

  @override
  String get planGoals => '储蓄目标';

  @override
  String get planTarget => '目标金额';

  @override
  String get planDeposit => '存入';

  @override
  String get planRelease => '取回';

  @override
  String get planDue => '目标日期';

  @override
  String get planNote => '仅估算此钱包，不含未来收入。请检查定期支出与同币种贷款是否重复。';

  @override
  String get planRemove => '删除目标并释放储蓄金额？';

  @override
  String get planPin => '置顶模板';

  @override
  String get planUnpin => '取消置顶';

  @override
  String get planChange => '与上期相比';

  @override
  String get planLargest => '最大变化';

  @override
  String get planLeft => '剩余';

  @override
  String get uxMore => '更多';

  @override
  String get uxNav => '底部导航';

  @override
  String get uxHow => '如何计算？';

  @override
  String get uxShort => '不足';

  @override
  String get uxOver => '超出预算';

  @override
  String get uxCreate => '创建目标';

  @override
  String get uxLimit => '可用金额';

  @override
  String get uxExtra => '超出可用余额。继续吗？';

  @override
  String get uxAgain => '保存并继续添加';

  @override
  String get uxDraft => '恢复草稿？';

  @override
  String get uxOpening => '初始余额';

  @override
  String get uxSkip => '跳过';

  @override
  String get uxBackup => '上次备份';

  @override
  String get uxLargest => '最大支出';

  @override
  String get uxHint => '长按 + 打开快捷操作。向右滑动以重复交易。';

  @override
  String get uxAfter => '购买后';

  @override
  String get uxTrack => '想跟踪哪些内容？';

  @override
  String get uxFail => '保存失败，请重试。';

  @override
  String get uxFinish => '目标达成！';

  @override
  String get uxNew => '本期新增';

  @override
  String get uxGoalsEmpty => '设定目标并存钱。钱包余额不变。';

  @override
  String get uxChart => '切换图表';

  @override
  String get uxSaved => '交易已保存';

  @override
  String get uxRise => '支出增加';

  @override
  String get uxFall => '支出减少';

  @override
  String get uxNoBackup => '暂无备份';

  @override
  String get walletCurrencyLocked => '此钱包已有数据。如需使用其他货币，请新建钱包并转入资金。';

  @override
  String get monthPlanTitle => '月度计划';

  @override
  String get missedTransactions => '错过的交易';

  @override
  String get hideKeypad => '收起键盘';
}
