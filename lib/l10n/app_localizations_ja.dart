// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get betweenWallets => '口座間振替';

  @override
  String get shoppingAfterAll => '全品購入後';

  @override
  String get loanUsed => '利用額';

  @override
  String get yes => 'はい';

  @override
  String get no => 'いいえ';

  @override
  String get bottomSheetClose => '閉じる';

  @override
  String get light => 'ライト';

  @override
  String get dark => 'ダーク';

  @override
  String get homeButtonIncome => '収入';

  @override
  String get homeButtonExpense => '支出';

  @override
  String get profileTitle => '設定';

  @override
  String get profileTheme => 'テーマ';

  @override
  String get profileMainCurrency => 'メイン通貨';

  @override
  String get profileSupport => 'サポート';

  @override
  String get profileEdit => '編集';

  @override
  String get settingWalletTitleAdd => 'ウォレットを作成';

  @override
  String get settingWalletTitleUpdate => '現在のウォレット設定';

  @override
  String get settingWalletName => '名前*';

  @override
  String get settingWalletDescription => 'メモ';

  @override
  String get settingWalletCurrency => '通貨*';

  @override
  String get settingWalletShowBalance => 'ホーム画面に残高を表示';

  @override
  String get settingWalletIsRoundUp => '金額を整数に丸める';

  @override
  String get settingWalletButtonAdd => 'ウォレットを追加';

  @override
  String get settingWalletButtonSave => '保存';

  @override
  String get settingWalletErrorName => '名前を入力してください';

  @override
  String get settingWalletErrorCurrency => '通貨を選択してください';

  @override
  String get walletItemName => '名前';

  @override
  String get walletItemDescription => 'メモ';

  @override
  String get currentWalletBottomTitle => 'ウォレット一覧';

  @override
  String get tranItemToday => '今日';

  @override
  String get tranItemYesterday => '昨日';

  @override
  String get tranItemIncome => '収入:';

  @override
  String get tranItemExpense => '支出:';

  @override
  String get tranItemErrorAmount => '金額を入力してください';

  @override
  String get tranItemErrorCategory => 'カテゴリーを入力してください';

  @override
  String get dialogDeleteTitle => '確認';

  @override
  String get dialogDeleteContent => 'この項目を削除してもよろしいですか？';

  @override
  String get dialogDeleteDelete => '削除';

  @override
  String get dialogDeleteCancel => 'キャンセル';

  @override
  String get analyticsTitle => '分析';

  @override
  String get analyticsCategoryItemCount => '件の取引';

  @override
  String analyticsCategoryPeriod(String period) {
    return '$period';
  }

  @override
  String analyticsCategoryEmpty(String period) {
    return '$period の分析データはありません';
  }

  @override
  String get analyticsCategoryEmptyDesc =>
      '詳細な分析グラフを表示するには、取引を追加するか別の期間を選択してください。';

  @override
  String get analyticsIncome => '収入';

  @override
  String get analyticsExpenses => '支出';

  @override
  String get analyticsTotal => '合計';

  @override
  String get analyticsTurnover => '入出金合計';

  @override
  String get analyticsTotalPeriod => '合計';

  @override
  String get walletFieldEmpty => 'ウォレットを選択';

  @override
  String get transferTitle => 'ウォレット間の送金';

  @override
  String get transferAmount => '金額';

  @override
  String get transferExchangeRate => '為替レート';

  @override
  String get transferTotal => '合計';

  @override
  String get transferDone => '完了';

  @override
  String get transferErrorWallet => '異なるウォレットを選択してください';

  @override
  String transferDescription(String from, String to, String rate) {
    return '$from から $to への送金、為替レート $rate';
  }

  @override
  String get from => '送金元';

  @override
  String get to => '送金先';

  @override
  String get rfcSalary => '給与';

  @override
  String get rfcBonuses => '賞与';

  @override
  String get rfcGifts => '贈り物';

  @override
  String get rfcSales => '売上';

  @override
  String get rfcInvestments => '投資';

  @override
  String get rfcRent => '家賃収入';

  @override
  String get rfcFreelance => 'フリーランス';

  @override
  String get rfcDividends => '配当';

  @override
  String get rfcTaxRefunds => '税金還付';

  @override
  String get rfcCashback => 'キャッシュバック';

  @override
  String get rfcOtherIncome => 'その他の収入';

  @override
  String get rfcFoodAndDrinks => '食費・飲料';

  @override
  String get rfcGroceries => '食料品';

  @override
  String get rfcRestaurantsAndCafes => '外食・カフェ';

  @override
  String get rfcTransport => '交通';

  @override
  String get rfcPublicTransport => '公共交通機関';

  @override
  String get rfcPrivateTransport => '自家用車・タクシー';

  @override
  String get rfcFuel => '燃料';

  @override
  String get rfcParking => '駐車場';

  @override
  String get rfcHousing => '住居';

  @override
  String get rfcRentExpenses => '家賃';

  @override
  String get rfcMortgage => '住宅ローン';

  @override
  String get rfcUtilities => '光熱費・水道';

  @override
  String get rfcRepairsAndMaintenance => '修理・メンテナンス';

  @override
  String get rfcClothingAndFootwear => '衣服・靴';

  @override
  String get rfcHealth => '健康・医療';

  @override
  String get rfcMedicine => '薬';

  @override
  String get rfcInsurance => '保険';

  @override
  String get rfcDoctorVisits => '通院';

  @override
  String get rfcEntertainment => '娯楽';

  @override
  String get rfcMoviesAndTheater => '映画・演劇';

  @override
  String get rfcTravelAndVacations => '旅行・休暇';

  @override
  String get rfcHobbies => '趣味';

  @override
  String get rfcSportsAndFitness => 'スポーツ・フィットネス';

  @override
  String get rfcGymMemberships => 'ジム会費';

  @override
  String get rfcSportsEvents => 'スポーツ観戦';

  @override
  String get rfcEducation => '教育';

  @override
  String get rfcCoursesAndTraining => '講座・研修';

  @override
  String get rfcLearningMaterials => '教材';

  @override
  String get rfcLoansAndDebts => 'ローン・借入';

  @override
  String get rfcLoanPayments => 'ローン返済';

  @override
  String get rfcLoanInterest => 'ローン利息';

  @override
  String get rfcPets => 'ペット';

  @override
  String get rfcFoodAndCare => 'フード・ケア';

  @override
  String get rfcVeterinary => '動物病院';

  @override
  String get rfcGiftsAndCharity => '贈答・寄付';

  @override
  String get rfcInternetAndCommunication => '通信費';

  @override
  String get rfcPersonalExpenses => '個人的な支出';

  @override
  String get rfcInvestmentsExpenses => '投資';

  @override
  String get rfcOtherExpenses => 'その他の支出';

  @override
  String get rfcTransfer => '振替';

  @override
  String get rfcAuto => '自動車';

  @override
  String get rfcAutoFuel => '燃料';

  @override
  String get rfcAutoMaintenance => 'メンテナンス';

  @override
  String get rfcAutoInsurance => '自動車保険';

  @override
  String get rfcAutoRepairs => '修理';

  @override
  String get rfcAutoParking => '駐車場';

  @override
  String get rfcAutoCarTolls => '通行料';

  @override
  String get rfcAutoCarWash => '洗車';

  @override
  String get rfcAutoTires => 'タイヤ';

  @override
  String get rfcAutoRegistration => '登録';

  @override
  String get settingTranTitle => '編集';

  @override
  String get settingTranTitleNew => '新しい取引';

  @override
  String get settingTranSave => '保存';

  @override
  String get settingTranIncome => '収入';

  @override
  String get settingTranExpenses => '支出';

  @override
  String get settingTranDescription => 'メモ';

  @override
  String get totalSum => '現在の残高';

  @override
  String get incomesSum => '収入';

  @override
  String get expensesSum => '支出';

  @override
  String get backupTitle => 'バックアップと復元';

  @override
  String get backupButton => 'バックアップと復元';

  @override
  String get backupFilename => 'ファイル名';

  @override
  String get backupSize => 'サイズ';

  @override
  String get backupArchiving => 'バックアップを作成';

  @override
  String get backupRecovery => 'バックアップから復元';

  @override
  String get walletsTitle => 'マイウォレット';

  @override
  String get walletsButton => 'マイウォレット';

  @override
  String get transactionsTitle => '取引';

  @override
  String get error => 'エラー';

  @override
  String get success => '成功';

  @override
  String get backupSavedSuccess => 'バックアップを保存しました';

  @override
  String get backupRestoredSuccess => 'データを復元しました';

  @override
  String get backupCancelled => 'バックアップの保存がキャンセルされました';

  @override
  String get backupErrorMsg => '選択されたファイルは有効な Pecunia バックアップではありません';

  @override
  String get backupRestoreConfirmTitle => 'データを復元しますか？';

  @override
  String get backupRestoreConfirmContent =>
      '現在のデータは選択したバックアップファイルで完全に置き換えられます。この操作は元に戻せません。';

  @override
  String get appLockTitle => 'アプリはロックされています';

  @override
  String get appLockSubtitle => 'ロックを解除して家計を開く';

  @override
  String get appLockPinLabel => 'PIN';

  @override
  String get appLockPinError => 'PINが正しくありません';

  @override
  String get appLockUnlock => 'ロック解除';

  @override
  String get appLockUseBiometric => '生体認証を使用';

  @override
  String get appLockBiometricReason => 'Pecunia のロックを解除';

  @override
  String get appLockEnable => 'アプリロック';

  @override
  String get appLockSetPinTitle => 'アプリロック PIN を設定';

  @override
  String get appLockSetPinContent => '4桁以上の PIN を入力してください';

  @override
  String get appLockSavePin => 'PIN を保存';

  @override
  String get appLockBiometricEnable => '生体認証でロック解除';

  @override
  String get appLockChangePin => 'PIN を変更';

  @override
  String get appLockChangePinTitle => 'アプリロック PIN を変更';

  @override
  String get appLockBiometricError => '生体認証に失敗しました';

  @override
  String get labelSubcategory => 'サブカテゴリー';

  @override
  String get startupErrorTitle => 'アプリを起動できませんでした';

  @override
  String get startupErrorRetry => '再試行';

  @override
  String get dataLoadError => 'データを読み込めませんでした';

  @override
  String get routeErrorTitle => 'ページが見つかりません';

  @override
  String get routeErrorHome => 'ホームへ戻る';

  @override
  String get walletDeleteLastError => '最後のウォレットは削除できません';

  @override
  String get monthlySummary => '月次サマリー';

  @override
  String get searchPlaceholder => '説明、カテゴリー、金額で検索...';

  @override
  String get emptySearchTitle => '結果が見つかりません';

  @override
  String get emptySearchDesc => '検索キーワードを変更するか、フィルターをリセットしてください。';

  @override
  String get emptyTransactionsTitle => '取引がありません';

  @override
  String get emptyTransactionsDesc => '選択した期間において、このカテゴリーの取引は見つかりませんでした。';

  @override
  String get totalForPeriod => '期間の合計';

  @override
  String get dateToday => '今日';

  @override
  String get dateTomorrow => '明日';

  @override
  String get timeLabel => '時刻';

  @override
  String get dateYesterday => '昨日';

  @override
  String get emptyHistoryTitle => '履歴は空です';

  @override
  String get emptyHistoryDesc => 'このウォレットの最近の取引がここに表示されます。';

  @override
  String get profileDonate => 'プロジェクトを支援';

  @override
  String get donateTitle => 'プロジェクトを支援';

  @override
  String get donateThanks => 'Pecunia をご利用いただきありがとうございます！';

  @override
  String get donateDescription =>
      'アプリを気に入っていただけましたら、寄付による支援やメールでのご意見・ご要望をお寄せください。';

  @override
  String get donateContactAuthor => '作者に連絡';

  @override
  String get donateCrypto => '暗号資産で寄付';

  @override
  String get donateCopied => 'アドレスをクリップボードにコピーしました';

  @override
  String get categoriesTitle => 'カテゴリー';

  @override
  String get categoriesButton => 'カテゴリー';

  @override
  String get categoriesCustomSection => 'カスタムカテゴリー';

  @override
  String get categoriesBuiltInSection => '標準カテゴリー';

  @override
  String get categoriesAdd => '新しいカテゴリー';

  @override
  String get categoriesAddSubcategory => '新しいサブカテゴリー';

  @override
  String get categoriesEdit => 'カテゴリーを編集';

  @override
  String get categoriesEditSubcategory => 'サブカテゴリーを編集';

  @override
  String get categoriesNameHint => 'カテゴリー名';

  @override
  String get categoriesNameEmptyError => 'カテゴリー名を入力してください';

  @override
  String get categoriesIconLabel => 'アイコン';

  @override
  String get categoriesArchive => 'アーカイブ';

  @override
  String get categoriesRestore => '復元';

  @override
  String get categoriesArchivedBadge => 'アーカイブ済み';

  @override
  String get categoriesShowArchived => 'アーカイブ済みを表示';

  @override
  String get categoriesEmptyCustom => 'カスタムカテゴリーはまだありません';

  @override
  String get homeButtonTransfer => '送金';

  @override
  String get profileLanguage => '言語';

  @override
  String get profileAppearance => '外観';

  @override
  String get profileManagement => '管理';

  @override
  String get profileAbout => 'アプリについて';

  @override
  String get themeSystem => 'システム';

  @override
  String get analyticsPeriodYear => '年';

  @override
  String get analyticsPeriodMonth => '月';

  @override
  String get analyticsPeriodDay => '日';

  @override
  String get analyticsPrevPeriod => '前の期間';

  @override
  String get analyticsNextPeriod => '次の期間';

  @override
  String transactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の取引',
    );
    return '$_temp0';
  }

  @override
  String get transferNeedTwoWallets => '送金するには少なくとも2つのウォレットが必要です';

  @override
  String get swapWallets => 'ウォレットを入れ替え';

  @override
  String get transferRateDirection => '為替レートの向きを反転';

  @override
  String get backupDescription => 'データベースのコピーをデバイスに保存するか、.db ファイルからデータを復元します。';

  @override
  String get backupRestoreConfirmAction => '復元';

  @override
  String get balanceHidden => '非表示';

  @override
  String get categoryHide => 'カテゴリーを非表示';

  @override
  String get categoryShow => 'カテゴリーを表示';

  @override
  String get walletEdit => 'ウォレットを編集';

  @override
  String get searchClear => '検索をクリア';

  @override
  String get navHome => 'ホーム';

  @override
  String get periodThisMonth => '今月';

  @override
  String get periodLastMonth => '先月';

  @override
  String get periodCustom => 'カスタム';

  @override
  String get categoryAddShort => '追加';

  @override
  String get transactionDeleted => '取引を削除しました';

  @override
  String get undoAction => '元に戻す';

  @override
  String analyticsVsPrevious(String delta) {
    return '前期比 $delta';
  }

  @override
  String get analyticsAllWallets => 'すべてのウォレット';

  @override
  String budgetDialogTitle(String category) {
    return '月間上限: $category';
  }

  @override
  String get budgetMonthlyLimit => '月間上限';

  @override
  String get budgetClear => '削除';

  @override
  String get backupWrongPassword => 'バックアップのパスワードが正しくありません';

  @override
  String get backupPasswordCreateTitle => 'バックアップを保護';

  @override
  String get backupPasswordCreateHint =>
      'パスワードを入力してください。別のデバイスや再インストール後にこのバックアップを復元する際に必要になります。';

  @override
  String get backupPasswordRestoreTitle => 'バックアップのパスワードを入力';

  @override
  String get backupPasswordRestoreHint => 'このバックアップを作成したときに使用したパスワードを入力してください。';

  @override
  String get backupPasswordLabel => 'パスワード';

  @override
  String get backupPasswordConfirmLabel => 'パスワードを確認';

  @override
  String get backupPasswordEmptyError => 'パスワードを入力してください';

  @override
  String get backupPasswordMismatchError => 'パスワードが一致しません';

  @override
  String get backupPasswordSubmit => '続行';

  @override
  String get tranRepeatLabel => '繰り返し';

  @override
  String get tranRepeatNone => '繰り返さない';

  @override
  String get tranRepeatWeekly => '毎週';

  @override
  String get tranRepeatMonthly => '毎月';

  @override
  String budgetWarningAlert(String category, int percent) {
    return '$categoryの予算が$percent%に達しました';
  }

  @override
  String budgetExceededAlert(String category, int percent) {
    return '$categoryの予算を超過しました（$percent%）';
  }

  @override
  String get backupExportCsv => 'CSVエクスポート';

  @override
  String get recurringTitle => '定期取引';

  @override
  String get recurringEmptyTitle => '定期取引はありません';

  @override
  String get recurringEmptySubtitle => 'サブスクや家賃、給与のスケジュールを追加できます';

  @override
  String get recurringAdd => '新しい定期ルール';

  @override
  String get recurringEdit => 'ルールを編集';

  @override
  String get recurringPause => '一時停止';

  @override
  String get recurringResume => '再開';

  @override
  String get recurringPaused => '停止中';

  @override
  String recurringNextRun(String date) {
    return '次回: $date';
  }

  @override
  String get currencyRatesTitle => '為替レート';

  @override
  String get currencyRatesSubtitle => 'ウォレット残高をメイン通貨に換算するために使用します';

  @override
  String currencyRatesBaseInfo(String currency) {
    return '基準通貨: $currency';
  }

  @override
  String get currencyRatesActiveSection => '使用中・カスタム通貨';

  @override
  String get currencyRatesOtherSection => 'その他の通貨';

  @override
  String get currencyRatesCustomBadge => 'カスタム';

  @override
  String currencyRatesEditTitle(String from, String to) {
    return '$from → $to のレート';
  }

  @override
  String get currencyRatesUseDefault => 'デフォルトに戻す';

  @override
  String get currencyRatesResetAll => 'すべてリセット';

  @override
  String get currencyRatesResetConfirm => 'すべてのカスタム為替レートを初期値に戻しますか？';

  @override
  String get currencyRatesAdd => '通貨を追加';

  @override
  String get backupImportCsv => 'CSVインポート';

  @override
  String get backupImportCsvAction => 'インポート';

  @override
  String get backupCsvEmpty => 'CSVに有効な取引が見つかりませんでした';

  @override
  String backupCsvPreviewCount(int count) {
    return 'インポートする取引: $count件';
  }

  @override
  String backupCsvPreviewNewWallets(String wallets) {
    return '作成されるウォレット: $wallets';
  }

  @override
  String backupCsvPreviewSkipped(int count) {
    return 'スキップされた行: $count件';
  }

  @override
  String backupCsvImported(int count) {
    return '$count件の取引をインポートしました';
  }

  @override
  String get walletLabel => 'ウォレット';

  @override
  String get currencyRatesSourceSection => 'レート取得元';

  @override
  String get currencyRatesSourceFawaz => 'Fawaz Ahmed API';

  @override
  String get currencyRatesSourceFawazDesc => 'jsDelivr CDN · 150以上の通貨、毎日更新';

  @override
  String get currencyRatesSourceExchangeRate => 'ExchangeRate-API';

  @override
  String get currencyRatesSourceExchangeRateDesc =>
      'Open Access · 150以上の通貨、毎日更新';

  @override
  String get currencyRatesSourceManual => '手動（オフライン）';

  @override
  String get currencyRatesSourceManualDesc => '通信なし、内蔵・カスタムレートを使用';

  @override
  String get currencyRatesUpdating => 'レートを更新中...';

  @override
  String currencyRatesUpdatedAt(String date) {
    return '更新日時: $date';
  }

  @override
  String get currencyRatesNeverUpdated => '未更新';

  @override
  String get currencyRatesOfflineHint => '自動更新は無効です';

  @override
  String get currencyRatesUpdateNow => '今すぐ更新';

  @override
  String get currencyRatesRetry => '再試行';

  @override
  String get currencyRatesUpdateError => '更新できませんでした。キャッシュを使用します。';

  @override
  String currencyRatesFallbackNotice(String source) {
    return '予備ソースで更新されました ($source)';
  }

  @override
  String get currencyRatesApiBadge => 'API';

  @override
  String get currencyRatesAttribution => '提供: ExchangeRate-API';

  @override
  String currencyRatesMarketHint(String from, String rate, String to) {
    return '市場レート: 1 $from = $rate $to';
  }

  @override
  String transferDescriptionSameCurrency(String from, String to) {
    return '$from から $to への送金';
  }

  @override
  String get currencyRatesUpdateErrorNoCache => '更新できませんでした。内蔵レートを使用します。';

  @override
  String get currencyRatesInvalidError => '有効な正のレートを入力してください';

  @override
  String get currencyRatesNoRateBadge => 'レートなし';

  @override
  String currencyRatesDefaultHint(String from, String rate, String to) {
    return '内蔵レート: 1 $from = $rate $to';
  }

  @override
  String get resetFilters => 'フィルターをリセット';

  @override
  String get appLockDelay => '自動ロック遅延';

  @override
  String get appLockDelayImmediate => '即時';

  @override
  String appLockDelaySeconds(int seconds) {
    return '$seconds秒';
  }

  @override
  String appLockDelayMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String get walletEditTooltip => 'ウォレットを編集';

  @override
  String get dateRangeLast7Days => '過去7日間';

  @override
  String get dateRangeLast30Days => '過去30日間';

  @override
  String get dateRangeThisYear => '今年';

  @override
  String get datePickerSelectRange => '期間を選択';

  @override
  String get datePickerSelectDate => '日付を選択';

  @override
  String get datePickerApply => '適用';

  @override
  String get listsTitle => 'リスト';

  @override
  String get shoppingListsTitle => '買い物リスト';

  @override
  String get listsPlaceholderSubtitle => '買い物リストはまもなく利用可能になります。';

  @override
  String get shoppingListsActiveTab => '進行中';

  @override
  String get shoppingListsArchiveTab => 'アーカイブ';

  @override
  String get shoppingListsEmptyTitle => '買い物リストがありません';

  @override
  String get shoppingListsEmptySubtitle =>
      'リストを作成して購入品をチェックし、予算管理や支出への変換ができます。';

  @override
  String get shoppingListsArchiveEmptyTitle => 'アーカイブは空です';

  @override
  String get shoppingListsArchiveEmptySubtitle => 'アーカイブされたリストがここに表示されます。';

  @override
  String get shoppingListCreateTitle => '新しいリスト';

  @override
  String get shoppingListEditTitle => 'リストを編集';

  @override
  String get shoppingListNameLabel => 'リスト名';

  @override
  String get shoppingListNameHint => '例：食料品';

  @override
  String get shoppingListTitleRequired => 'リスト名を入力してください';

  @override
  String get shoppingListLimitLabel => '予算上限';

  @override
  String get shoppingListLimitHint => '任意';

  @override
  String get shoppingListWalletLabel => 'ウォレット';

  @override
  String shoppingListBoughtProgress(Object checked, Object total) {
    return '$total件中 $checked件購入';
  }

  @override
  String get shoppingListEditAction => '編集';

  @override
  String get shoppingListArchiveAction => 'アーカイブ';

  @override
  String get shoppingListRestoreAction => '復元';

  @override
  String get shoppingListLinkedBadge => '支出に記録済み';

  @override
  String shoppingProjectedOverage(Object amount) {
    return '予算を$amount超える見込み';
  }

  @override
  String shoppingListLimitExceededShort(Object amount) {
    return '$amount 超過';
  }

  @override
  String shoppingListLimitWarningShort(Object percent) {
    return '上限の $percent%';
  }

  @override
  String get shoppingListArchivedToast => 'リストをアーカイブしました';

  @override
  String get shoppingListRestoredToast => 'リストを復元しました';

  @override
  String get shoppingListUndoAction => '元に戻す';

  @override
  String get shoppingListNotFound => '買い物リストが見つかりません';

  @override
  String get shoppingListCheckedTotalLabel => '購入済み';

  @override
  String get shoppingListPlannedTotalLabel => '合計';

  @override
  String get shoppingListAddLimitButton => '上限を設定';

  @override
  String shoppingListTotalPlannedValue(Object amount) {
    return 'リスト合計: $amount';
  }

  @override
  String shoppingListLimitExceededBanner(Object amount) {
    return '上限を $amount 超過しています';
  }

  @override
  String shoppingListLimitWarningBanner(Object percent, Object remaining) {
    return '上限の $percent% 使用 · 残り $remaining';
  }

  @override
  String shoppingListLimitRemainingText(Object amount) {
    return '残り: $amount';
  }

  @override
  String get shoppingListTransferToExpense => '支出に記録';

  @override
  String shoppingListTransferWithAmount(Object amount) {
    return '支出に記録 · $amount';
  }

  @override
  String get shoppingListTransferredPrompt => '支出を保存してリンクしました';

  @override
  String get shoppingListLinkedExpenseTitle => '支出にリンク済み';

  @override
  String get shoppingListSyncAmountAction => '支出金額を更新';

  @override
  String get shoppingListLinkedAmountUpdated => '支出金額を更新しました';

  @override
  String get shoppingListUnlinkAction => 'リンク解除';

  @override
  String get shoppingListLinkExistingAction => '既存の支出にリンク';

  @override
  String get shoppingListNoExpensesToLink => 'このウォレットに最近の支出がありません';

  @override
  String get shoppingListEmptyItemsTitle => 'リストは空です';

  @override
  String get shoppingListEmptyItemsSubtitle => '下からアイテムを追加してください（価格は任意）。';

  @override
  String shoppingListCheckedSection(Object count) {
    return '購入済み ($count)';
  }

  @override
  String get shoppingItemAddHint => 'アイテムを追加...';

  @override
  String get shoppingItemPriceHint => '価格';

  @override
  String get shoppingItemEditTitle => 'アイテムを編集';

  @override
  String get shoppingItemNameLabel => 'アイテム名';

  @override
  String get shoppingItemNameRequired => 'アイテム名を入力してください';

  @override
  String get shoppingItemPriceLabel => '単価';

  @override
  String get shoppingListDuplicateAction => '複製';

  @override
  String get shoppingListDuplicatedToast => 'リストを複製しました';

  @override
  String get shoppingListUncheckAllAction => 'すべて解除';

  @override
  String get shoppingListClearCheckedAction => '購入済みを削除';

  @override
  String get shoppingListArchivedBanner => 'アーカイブ済みリスト（閲覧のみ）';

  @override
  String get shoppingItemDeletedToast => 'アイテムを削除しました';

  @override
  String get shoppingItemInvalidNumber => '有効な数値を入力してください';

  @override
  String get shoppingItemQuantityLabel => '数量';

  @override
  String shoppingItemLineTotal(Object amount) {
    return '合計: $amount';
  }

  @override
  String get shoppingListLimitReachedText => '上限に達しました';

  @override
  String get searchListsHint => 'リストを検索...';

  @override
  String get searchLoansHint => 'ローンを検索...';

  @override
  String get searchItemsHint => '商品を検索...';

  @override
  String get searchNothingFound => '見つかりませんでした';

  @override
  String shoppingListCopyTitle(String title) {
    return '$title (コピー)';
  }

  @override
  String get shoppingListDeletedToast => 'リストを削除しました';

  @override
  String get shoppingListCheckedClearedToast => 'チェック済みを削除しました';

  @override
  String get shoppingUnitPcs => '個';

  @override
  String get shoppingUnitKg => 'kg';

  @override
  String get shoppingUnitG => 'g';

  @override
  String get shoppingUnitL => 'L';

  @override
  String get shoppingUnitMl => 'mL';

  @override
  String get shoppingUnitPack => 'パック';

  @override
  String get shoppingItemEditPriceHint => '価格を編集';

  @override
  String get shoppingItemUnitLabel => '単位';

  @override
  String get shoppingListLinkSearchHint => '支出を検索...';

  @override
  String get shoppingItemReorderHint => '並べ替え';

  @override
  String get loansTitle => 'ローン';

  @override
  String get loansEmptyTitle => 'ローンはまだありません';

  @override
  String get loansEmptySubtitle =>
      '住宅ローン、自動車ローン、クレジットカード、個人間の貸借を返済スケジュールとともに管理します。';

  @override
  String get loansEmptyFiltered => 'このカテゴリには何もありません';

  @override
  String get loansTotalDebt => '総債務';

  @override
  String loansActiveCount(int count) {
    return '$count件有効';
  }

  @override
  String get loanMonthlyPayment => '月々の返済額';

  @override
  String get loanOwedToMe => '貸している';

  @override
  String get loanIOwe => '借りている';

  @override
  String loanUpcomingPayment(String name) {
    return 'まもなく: $name';
  }

  @override
  String get loanDueToday => '本日支払日';

  @override
  String loanDueInDays(int days) {
    return 'あと$days日';
  }

  @override
  String get loanFilterAll => 'すべて';

  @override
  String get loanFilterCredits => 'ローン';

  @override
  String get loanFilterCreditCards => 'カード';

  @override
  String get loanFilterDebts => '借入';

  @override
  String get loanFilterClosed => '完済';

  @override
  String get loanFormNewTitle => '新しいローン';

  @override
  String get loanFormEditTitle => 'ローンを編集';

  @override
  String get loanTypeAnnuity => '元利均等';

  @override
  String get loanTypeDifferentiated => '元金均等';

  @override
  String get loanTypeCreditCard => 'クレジットカード';

  @override
  String get loanTypePersonalDebt => '個人間の貸借';

  @override
  String get loanFieldName => 'タイトル';

  @override
  String get loanFieldLender => '銀行 / 貸主';

  @override
  String get loanFieldPerson => '相手';

  @override
  String get loanFieldPrincipal => '借入額';

  @override
  String get loanFieldCreditLimit => '利用限度額';

  @override
  String get loanFieldRemaining => '残高';

  @override
  String get loanFieldRate => '年利';

  @override
  String get loanReviewTerm => '当初の期間は不明です。削除後に銀行に期間をご確認ください。';

  @override
  String get loanFieldTermMonths => '期間（ヶ月）';

  @override
  String get loanFieldPaymentDay => '支払日';

  @override
  String get loanFieldGraceEnd => '猶予期間終了日';

  @override
  String get loanFieldGraceDays => '猶予期間（日）';

  @override
  String get loanFieldNotes => 'メモ';

  @override
  String get loanValidationName => 'タイトルを入力してください';

  @override
  String get loanValidationAmount => '有効な金額を入力してください';

  @override
  String get loanCreateAction => 'ローンを追加';

  @override
  String get loanPayAction => '支払う';

  @override
  String get loanAvailableCredit => '利用可能';

  @override
  String get loanClosedBadge => '完済';

  @override
  String get loanArchiveAction => '完済としてマーク';

  @override
  String get loanRestoreAction => '再開';

  @override
  String get loanPaidLabel => '支払済';

  @override
  String get loanOverpaymentRemaining => '残りの利息';

  @override
  String get loanNextPaymentDate => '次回支払日';

  @override
  String get loanPaymentRegular => '通常';

  @override
  String get loanPaymentEarly => '繰上';

  @override
  String get loanPrincipalPart => '元本';

  @override
  String get loanInterestPart => '利息';

  @override
  String get loanStrategyReduceTerm => '期間を短縮する';

  @override
  String get loanStrategyReducePayment => '返済額を減らす';

  @override
  String get loanSavedInterest => '節約された利息';

  @override
  String get loanMonthsSaved => '短縮された月数';

  @override
  String get loanNewMonthlyPayment => '新しい月々の返済額';

  @override
  String get loanCreateTransaction => 'ウォレット取引を作成';

  @override
  String get loanScheduleTab => 'スケジュール';

  @override
  String get loanHistoryTab => '履歴';

  @override
  String get loanNoSchedule => '予定された返済はありません';

  @override
  String get loanNoPayments => '返済記録はまだありません';

  @override
  String get loanSaveAction => '保存';

  @override
  String get loanEditAction => '編集';

  @override
  String get loanDeleteAction => '削除';

  @override
  String loanOverdueDays(int days) {
    return '$days日延滞';
  }

  @override
  String get loanNotFound => 'ローンが見つかりません';

  @override
  String get loanFieldStartDate => '開始日';

  @override
  String get loanValidationRemainingExceedsPrincipal => '残高は元本を超えることはできません';

  @override
  String get loanValidationTerm => '期間は1～600か月で入力してください';

  @override
  String get loanValidationRate => '金利は0～999%で入力してください';

  @override
  String get loanPaymentExceedsBalance => '元金の返済額が残高を超えています';

  @override
  String get loanAddCard => 'カードを追加';

  @override
  String get loanAddDebt => '借入・貸付を追加';

  @override
  String get loanDebtAmount => '金額';

  @override
  String get loanReceiveAction => '受け取る';

  @override
  String get transferFullBalance => '全額';

  @override
  String get loanPaymentDate => '支払日';

  @override
  String loanWalletAmountHint(String amount) {
    return 'ウォレット: $amount';
  }

  @override
  String get loanCategoryCredit => 'ローン';

  @override
  String get loanSchemeAnnuityHint => '毎月均等払い';

  @override
  String get loanSchemeDifferentiatedHint => '毎月支払額が減少';

  @override
  String get loanSectionMain => '基本情報';

  @override
  String get loanSectionTerms => '条件';

  @override
  String get loanSectionSchedule => 'スケジュールとウォレット';

  @override
  String get loanNotSet => '未設定';

  @override
  String loanPaymentDayValue(int day) {
    return '$day日';
  }

  @override
  String get loanTotalInterest => '総利息';

  @override
  String get shoppingNoWallet => 'ウォレットなし';

  @override
  String get loanFullPrincipal => '元金全額';

  @override
  String get loanBalanceAfterPayment => '支払い後の残高';

  @override
  String get clearAmount => '金額をクリア';

  @override
  String get shopProduce => '青果';

  @override
  String get shopDairy => '乳製品';

  @override
  String get shopMeat => '肉・魚';

  @override
  String get shopDrinks => '飲料';

  @override
  String get shopPantry => '食料品';

  @override
  String get shopHousehold => '日用品';

  @override
  String get shopOther => 'その他';

  @override
  String get shopAdd => '追加';

  @override
  String get shopMilk => '牛乳';

  @override
  String get shopBread => 'パン';

  @override
  String get shopEggs => '卵';

  @override
  String get shopRice => '米';

  @override
  String get shopPasta => 'パスタ';

  @override
  String get shopOil => '油';

  @override
  String get shopSoap => '石けん';

  @override
  String get shopDetergent => '洗剤';

  @override
  String get shopBags => 'ゴミ袋';

  @override
  String get shopWater => '水';

  @override
  String get shopSnacks => 'おやつ';

  @override
  String get shopWipes => 'ウェットティッシュ';

  @override
  String get undoDeleted => '削除しました';

  @override
  String get undoArchived => 'アーカイブしました';

  @override
  String get undoRestored => '復元しました';

  @override
  String get shopBulk => '複数の商品を追加';

  @override
  String get shopLiteral => '入力した名前を保持';

  @override
  String get shopMerge => '数量を増やす';

  @override
  String get shopMissing => '価格なし';

  @override
  String get shopPlan => '計画';

  @override
  String get shopForecast => '計画との差';

  @override
  String get shopActual => '実際の単価';

  @override
  String get shopMode => '買い物モード';

  @override
  String get shopFinish => '買い物を完了';

  @override
  String get shopMove => '残りを新しいリストに移動';

  @override
  String get shopTemplate => 'テンプレート';

  @override
  String get shopRefresh => '価格を更新';

  @override
  String get shopHistory => '価格履歴';

  @override
  String get shopPin => 'お気に入り';

  @override
  String get shopClear => '候補とお気に入りを消去';

  @override
  String get shopBarcode => 'バーコード';

  @override
  String get shopReceipt => 'レシート';

  @override
  String get shopScanError => '写真を読み取れません';

  @override
  String get shopManual => '手動';

  @override
  String get shopRecent => '最近';

  @override
  String get shopFrequent => 'よく買う';

  @override
  String get periodLastYear => '昨年';

  @override
  String get profileCurrencyAndRates => '通貨とレート';

  @override
  String get profileSecurity => 'セキュリティ';

  @override
  String get shopCamera => 'カメラ';

  @override
  String get shopGallery => 'ファイル';

  @override
  String get planFree => '今月の利用可能額';

  @override
  String get planDaily => '1日あたり';

  @override
  String get planGoals => '貯蓄目標';

  @override
  String get planTarget => '目標額';

  @override
  String get planDeposit => '積み立てる';

  @override
  String get planRelease => '戻す';

  @override
  String get planDue => '目標日';

  @override
  String get planNote => 'この口座の見込み額です。将来の収入は含みません。定期支出と同じ通貨のローンの重複をご確認ください。';

  @override
  String get planRemove => '目標を削除して積立額を戻しますか？';

  @override
  String get planPin => 'テンプレートを固定';

  @override
  String get planUnpin => '固定を解除';

  @override
  String get planChange => '前期比';

  @override
  String get planLargest => '最大の変化';

  @override
  String get planLeft => '残り';

  @override
  String get uxMore => 'その他';

  @override
  String get uxNav => '下部ナビゲーション';

  @override
  String get uxHow => '計算方法';

  @override
  String get uxShort => '不足額';

  @override
  String get uxOver => '予算超過';

  @override
  String get uxCreate => '目標を作成';

  @override
  String get uxLimit => '利用可能額';

  @override
  String get uxExtra => '利用可能額を超えます。続けますか？';

  @override
  String get uxAgain => '保存して次を追加';

  @override
  String get uxDraft => '下書きを復元しますか？';

  @override
  String get uxOpening => '開始残高';

  @override
  String get uxSkip => 'スキップ';

  @override
  String get uxBackup => '前回のバックアップ';

  @override
  String get uxLargest => '最大の支出';

  @override
  String get uxHint => '＋を長押しでショートカット。右スワイプで取引を繰り返します。';

  @override
  String get uxAfter => '購入後';

  @override
  String get uxTrack => '何を管理しますか？';

  @override
  String get uxFail => '保存できませんでした。再試行してください。';

  @override
  String get uxFinish => '目標達成！';

  @override
  String get uxNew => '今期の新規項目';

  @override
  String get uxGoalsEmpty => '目標を作成して積み立てましょう。口座残高は変わりません。';

  @override
  String get uxChart => 'グラフを切り替える';

  @override
  String get uxSaved => '取引を保存しました';

  @override
  String get uxRise => '支出の増加額';

  @override
  String get uxFall => '支出の減少額';

  @override
  String get uxNoBackup => 'バックアップなし';

  @override
  String get walletCurrencyLocked =>
      'このウォレットにはデータがあります。別の通貨を使うには、新しいウォレットを作成して送金してください。';

  @override
  String get monthPlanTitle => '月間プラン';

  @override
  String get missedTransactions => '未処理の取引';

  @override
  String get hideKeypad => 'キーボードを閉じる';
}
