// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get betweenWallets => '계좌 간 이체';

  @override
  String get shoppingAfterAll => '모두 구매한 후';

  @override
  String get loanUsed => '사용액';

  @override
  String get yes => '예';

  @override
  String get no => '아니요';

  @override
  String get bottomSheetClose => '닫기';

  @override
  String get light => '라이트';

  @override
  String get dark => '다크';

  @override
  String get homeButtonIncome => '수입';

  @override
  String get homeButtonExpense => '지출';

  @override
  String get profileTitle => '설정';

  @override
  String get profileTheme => '테마';

  @override
  String get profileMainCurrency => '기본 통화';

  @override
  String get profileSupport => '지원';

  @override
  String get profileEdit => '편집';

  @override
  String get settingWalletTitleAdd => '지갑 만들기';

  @override
  String get settingWalletTitleUpdate => '현재 지갑 설정';

  @override
  String get settingWalletName => '이름*';

  @override
  String get settingWalletDescription => '설명';

  @override
  String get settingWalletCurrency => '통화*';

  @override
  String get settingWalletShowBalance => '홈 화면에 잔액 표시';

  @override
  String get settingWalletIsRoundUp => '금액을 정수로 반올림';

  @override
  String get settingWalletButtonAdd => '지갑 추가';

  @override
  String get settingWalletButtonSave => '저장';

  @override
  String get settingWalletErrorName => '이름을 입력하세요';

  @override
  String get settingWalletErrorCurrency => '통화를 선택하세요';

  @override
  String get walletItemName => '이름';

  @override
  String get walletItemDescription => '설명';

  @override
  String get currentWalletBottomTitle => '내 지갑';

  @override
  String get tranItemToday => '오늘';

  @override
  String get tranItemYesterday => '어제';

  @override
  String get tranItemIncome => '수입:';

  @override
  String get tranItemExpense => '지출:';

  @override
  String get tranItemErrorAmount => '금액을 입력하세요';

  @override
  String get tranItemErrorCategory => '카테고리를 입력하세요';

  @override
  String get dialogDeleteTitle => '확인';

  @override
  String get dialogDeleteContent => '이 항목을 삭제하시겠습니까?';

  @override
  String get dialogDeleteDelete => '삭제';

  @override
  String get dialogDeleteCancel => '취소';

  @override
  String get analyticsTitle => '분석';

  @override
  String get analyticsCategoryItemCount => '건의 거래';

  @override
  String analyticsCategoryPeriod(String period) {
    return '$period';
  }

  @override
  String analyticsCategoryEmpty(String period) {
    return '$period 기간의 분석 데이터가 없습니다';
  }

  @override
  String get analyticsCategoryEmptyDesc =>
      '상세한 분석 차트를 보려면 거래를 추가하거나 다른 기간을 선택하세요.';

  @override
  String get analyticsIncome => '수입';

  @override
  String get analyticsExpenses => '지출';

  @override
  String get analyticsTotal => '합계';

  @override
  String get analyticsTurnover => '총 입출금액';

  @override
  String get analyticsTotalPeriod => '합계';

  @override
  String get walletFieldEmpty => '지갑을 선택하세요';

  @override
  String get transferTitle => '지갑 간 이체';

  @override
  String get transferAmount => '금액';

  @override
  String get transferExchangeRate => '환율';

  @override
  String get transferTotal => '합계';

  @override
  String get transferDone => '완료';

  @override
  String get transferErrorWallet => '서로 다른 지갑을 선택하세요';

  @override
  String transferDescription(String from, String to, String rate) {
    return '$from에서 $to(으)로 이체, 환율 $rate';
  }

  @override
  String get from => '보내는 지갑';

  @override
  String get to => '받는 지갑';

  @override
  String get rfcSalary => '급여';

  @override
  String get rfcBonuses => '보너스';

  @override
  String get rfcGifts => '선물';

  @override
  String get rfcSales => '판매';

  @override
  String get rfcInvestments => '투자';

  @override
  String get rfcRent => '임대';

  @override
  String get rfcFreelance => '프리랜서';

  @override
  String get rfcDividends => '배당금';

  @override
  String get rfcTaxRefunds => '세금 환급';

  @override
  String get rfcCashback => '캐시백';

  @override
  String get rfcOtherIncome => '기타 수입';

  @override
  String get rfcFoodAndDrinks => '식음료';

  @override
  String get rfcGroceries => '식료품';

  @override
  String get rfcRestaurantsAndCafes => '레스토랑 및 카페';

  @override
  String get rfcTransport => '교통';

  @override
  String get rfcPublicTransport => '대중교통';

  @override
  String get rfcPrivateTransport => '개인 교통';

  @override
  String get rfcFuel => '주유';

  @override
  String get rfcParking => '주차';

  @override
  String get rfcHousing => '주거';

  @override
  String get rfcRentExpenses => '월세/임대료';

  @override
  String get rfcMortgage => '주택담보대출';

  @override
  String get rfcUtilities => '공과금';

  @override
  String get rfcRepairsAndMaintenance => '수리 및 유지보수';

  @override
  String get rfcClothingAndFootwear => '의류 및 신발';

  @override
  String get rfcHealth => '건강';

  @override
  String get rfcMedicine => '약품';

  @override
  String get rfcInsurance => '보험';

  @override
  String get rfcDoctorVisits => '병원 진료';

  @override
  String get rfcEntertainment => '여가';

  @override
  String get rfcMoviesAndTheater => '영화 및 공연';

  @override
  String get rfcTravelAndVacations => '여행 및 휴가';

  @override
  String get rfcHobbies => '취미';

  @override
  String get rfcSportsAndFitness => '스포츠 및 피트니스';

  @override
  String get rfcGymMemberships => '헬스장 회원권';

  @override
  String get rfcSportsEvents => '스포츠 경기';

  @override
  String get rfcEducation => '교육';

  @override
  String get rfcCoursesAndTraining => '강의 및 교육';

  @override
  String get rfcLearningMaterials => '학습 자료';

  @override
  String get rfcLoansAndDebts => '대출 및 부채';

  @override
  String get rfcLoanPayments => '대출 상환';

  @override
  String get rfcLoanInterest => '대출 이자';

  @override
  String get rfcPets => '반려동물';

  @override
  String get rfcFoodAndCare => '사료 및 돌봄';

  @override
  String get rfcVeterinary => '동물병원';

  @override
  String get rfcGiftsAndCharity => '선물 및 기부';

  @override
  String get rfcInternetAndCommunication => '인터넷 및 통신';

  @override
  String get rfcPersonalExpenses => '개인 지출';

  @override
  String get rfcInvestmentsExpenses => '투자';

  @override
  String get rfcOtherExpenses => '기타 지출';

  @override
  String get rfcTransfer => '이체';

  @override
  String get rfcAuto => '자동차';

  @override
  String get rfcAutoFuel => '주유';

  @override
  String get rfcAutoMaintenance => '정비';

  @override
  String get rfcAutoInsurance => '자동차 보험';

  @override
  String get rfcAutoRepairs => '수리';

  @override
  String get rfcAutoParking => '주차';

  @override
  String get rfcAutoCarTolls => '통행료';

  @override
  String get rfcAutoCarWash => '세차';

  @override
  String get rfcAutoTires => '타이어';

  @override
  String get rfcAutoRegistration => '등록';

  @override
  String get settingTranTitle => '편집';

  @override
  String get settingTranTitleNew => '새 거래';

  @override
  String get settingTranSave => '저장';

  @override
  String get settingTranIncome => '수입';

  @override
  String get settingTranExpenses => '지출';

  @override
  String get settingTranDescription => '설명';

  @override
  String get totalSum => '현재 잔액';

  @override
  String get incomesSum => '수입';

  @override
  String get expensesSum => '지출';

  @override
  String get backupTitle => '백업 및 복원';

  @override
  String get backupButton => '백업 및 복원';

  @override
  String get backupFilename => '파일 이름';

  @override
  String get backupSize => '크기';

  @override
  String get backupArchiving => '백업 만들기';

  @override
  String get backupRecovery => '백업에서 복원';

  @override
  String get walletsTitle => '내 지갑';

  @override
  String get walletsButton => '내 지갑';

  @override
  String get transactionsTitle => '거래 내역';

  @override
  String get error => '오류';

  @override
  String get success => '성공';

  @override
  String get backupSavedSuccess => '백업이 저장되었습니다';

  @override
  String get backupRestoredSuccess => '데이터가 복원되었습니다';

  @override
  String get backupCancelled => '백업 저장이 취소되었습니다';

  @override
  String get backupErrorMsg => '선택한 파일은 유효한 Pecunia 백업이 아닙니다';

  @override
  String get backupRestoreConfirmTitle => '데이터를 복원하시겠습니까?';

  @override
  String get backupRestoreConfirmContent =>
      '현재 데이터가 선택한 백업 파일로 완전히 대체됩니다. 이 작업은 되돌릴 수 없습니다.';

  @override
  String get appLockTitle => '앱 잠김';

  @override
  String get appLockSubtitle => '재무 정보를 열려면 잠금을 해제하세요';

  @override
  String get appLockPinLabel => 'PIN';

  @override
  String get appLockPinError => '잘못된 PIN';

  @override
  String get appLockUnlock => '잠금 해제';

  @override
  String get appLockUseBiometric => '생체 인증 사용';

  @override
  String get appLockBiometricReason => 'Pecunia 잠금 해제';

  @override
  String get appLockEnable => '앱 잠금';

  @override
  String get appLockSetPinTitle => '앱 잠금 PIN 설정';

  @override
  String get appLockSetPinContent => '4자리 이상의 PIN을 선택하세요';

  @override
  String get appLockSavePin => 'PIN 저장';

  @override
  String get appLockBiometricEnable => '생체 인증으로 잠금 해제';

  @override
  String get appLockChangePin => 'PIN 변경';

  @override
  String get appLockChangePinTitle => '앱 잠금 PIN 변경';

  @override
  String get appLockBiometricError => '생체 인증에 실패했습니다';

  @override
  String get labelSubcategory => '하위 카테고리';

  @override
  String get startupErrorTitle => '앱을 시작하지 못했습니다';

  @override
  String get startupErrorRetry => '다시 시도';

  @override
  String get dataLoadError => '데이터를 불러오지 못했습니다';

  @override
  String get routeErrorTitle => '페이지를 찾을 수 없습니다';

  @override
  String get routeErrorHome => '홈으로 이동';

  @override
  String get walletDeleteLastError => '마지막 지갑은 삭제할 수 없습니다';

  @override
  String get monthlySummary => '월간 요약';

  @override
  String get searchPlaceholder => '설명, 카테고리 또는 금액으로 검색...';

  @override
  String get emptySearchTitle => '검색 결과 없음';

  @override
  String get emptySearchDesc => '검색어를 변경하거나 필터를 초기화해 보세요.';

  @override
  String get emptyTransactionsTitle => '거래 내역 없음';

  @override
  String get emptyTransactionsDesc => '선택한 기간에 이 카테고리의 거래가 없습니다.';

  @override
  String get totalForPeriod => '기간 합계';

  @override
  String get dateToday => '오늘';

  @override
  String get dateTomorrow => '내일';

  @override
  String get timeLabel => '시간';

  @override
  String get dateYesterday => '어제';

  @override
  String get emptyHistoryTitle => '기록이 비어 있습니다';

  @override
  String get emptyHistoryDesc => '이 지갑의 최근 거래가 여기에 표시됩니다.';

  @override
  String get profileDonate => '프로젝트 후원';

  @override
  String get donateTitle => '프로젝트 후원';

  @override
  String get donateThanks => 'Pecunia를 이용해 주셔서 감사합니다!';

  @override
  String get donateDescription =>
      '앱이 마음에 드신다면 후원으로 개발자를 응원하거나 이메일로 의견과 제안을 보내주세요.';

  @override
  String get donateContactAuthor => '개발자에게 문의';

  @override
  String get donateCrypto => '암호화폐 후원';

  @override
  String get donateCopied => '주소가 클립보드에 복사되었습니다';

  @override
  String get categoriesTitle => '카테고리';

  @override
  String get categoriesButton => '카테고리';

  @override
  String get categoriesCustomSection => '사용자 지정 카테고리';

  @override
  String get categoriesBuiltInSection => '기본 카테고리';

  @override
  String get categoriesAdd => '새 카테고리';

  @override
  String get categoriesAddSubcategory => '새 하위 카테고리';

  @override
  String get categoriesEdit => '카테고리 편집';

  @override
  String get categoriesEditSubcategory => '하위 카테고리 편집';

  @override
  String get categoriesNameHint => '카테고리 이름';

  @override
  String get categoriesNameEmptyError => '카테고리 이름을 입력하세요';

  @override
  String get categoriesIconLabel => '아이콘';

  @override
  String get categoriesArchive => '보관';

  @override
  String get categoriesRestore => '복원';

  @override
  String get categoriesArchivedBadge => '보관됨';

  @override
  String get categoriesShowArchived => '보관된 항목 표시';

  @override
  String get categoriesEmptyCustom => '아직 사용자 지정 카테고리가 없습니다';

  @override
  String get homeButtonTransfer => '이체';

  @override
  String get profileLanguage => '언어';

  @override
  String get profileAppearance => '화면';

  @override
  String get profileManagement => '관리';

  @override
  String get profileAbout => '정보';

  @override
  String get themeSystem => '시스템';

  @override
  String get analyticsPeriodYear => '년';

  @override
  String get analyticsPeriodMonth => '월';

  @override
  String get analyticsPeriodDay => '일';

  @override
  String get analyticsPrevPeriod => '이전 기간';

  @override
  String get analyticsNextPeriod => '다음 기간';

  @override
  String transactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count건의 거래',
    );
    return '$_temp0';
  }

  @override
  String get transferNeedTwoWallets => '이체하려면 최소 두 개의 지갑이 필요합니다';

  @override
  String get swapWallets => '지갑 바꾸기';

  @override
  String get transferRateDirection => '환율 방향 반전';

  @override
  String get backupDescription => '데이터베이스 사본을 기기에 저장하거나 .db 파일에서 데이터를 복원하세요.';

  @override
  String get backupRestoreConfirmAction => '복원';

  @override
  String get balanceHidden => '숨김';

  @override
  String get categoryHide => '카테고리 숨기기';

  @override
  String get categoryShow => '카테고리 표시';

  @override
  String get walletEdit => '지갑 편집';

  @override
  String get searchClear => '검색 지우기';

  @override
  String get navHome => '홈';

  @override
  String get periodThisMonth => '이번 달';

  @override
  String get periodLastMonth => '지난달';

  @override
  String get periodCustom => '사용자 지정';

  @override
  String get categoryAddShort => '추가';

  @override
  String get transactionDeleted => '거래가 삭제되었습니다';

  @override
  String get undoAction => '실행 취소';

  @override
  String analyticsVsPrevious(String delta) {
    return '이전 대비 $delta';
  }

  @override
  String get analyticsAllWallets => '모든 지갑';

  @override
  String budgetDialogTitle(String category) {
    return '월간 한도: $category';
  }

  @override
  String get budgetMonthlyLimit => '월간 한도';

  @override
  String get budgetClear => '제거';

  @override
  String get backupWrongPassword => '백업 비밀번호가 올바르지 않습니다';

  @override
  String get backupPasswordCreateTitle => '백업 보호';

  @override
  String get backupPasswordCreateHint =>
      '비밀번호를 입력하세요. 다른 기기나 재설치 후 이 백업을 복원할 때 필요합니다.';

  @override
  String get backupPasswordRestoreTitle => '백업 비밀번호 입력';

  @override
  String get backupPasswordRestoreHint => '이 백업을 만들 때 사용한 비밀번호를 입력하세요.';

  @override
  String get backupPasswordLabel => '비밀번호';

  @override
  String get backupPasswordConfirmLabel => '비밀번호 확인';

  @override
  String get backupPasswordEmptyError => '비밀번호를 입력하세요';

  @override
  String get backupPasswordMismatchError => '비밀번호가 일치하지 않습니다';

  @override
  String get backupPasswordSubmit => '계속';

  @override
  String get tranRepeatLabel => '반복';

  @override
  String get tranRepeatNone => '반복 안 함';

  @override
  String get tranRepeatWeekly => '매주';

  @override
  String get tranRepeatMonthly => '매월';

  @override
  String budgetWarningAlert(String category, int percent) {
    return '$category 예산의 $percent%에 도달했습니다';
  }

  @override
  String budgetExceededAlert(String category, int percent) {
    return '$category 예산을 초과했습니다 ($percent%)';
  }

  @override
  String get backupExportCsv => 'CSV 내보내기';

  @override
  String get recurringTitle => '반복 거래';

  @override
  String get recurringEmptyTitle => '반복 거래가 없습니다';

  @override
  String get recurringEmptySubtitle => '구독, 월세 또는 급여 일정을 추가하세요';

  @override
  String get recurringAdd => '새 반복 규칙';

  @override
  String get recurringEdit => '규칙 편집';

  @override
  String get recurringPause => '일시정지';

  @override
  String get recurringResume => '재개';

  @override
  String get recurringPaused => '일시정지됨';

  @override
  String recurringNextRun(String date) {
    return '다음: $date';
  }

  @override
  String get currencyRatesTitle => '환율';

  @override
  String get currencyRatesSubtitle => '지갑 잔액을 기본 통화로 환산하는 데 사용됩니다';

  @override
  String currencyRatesBaseInfo(String currency) {
    return '기준 통화: $currency';
  }

  @override
  String get currencyRatesActiveSection => '지갑 및 사용자 지정 통화';

  @override
  String get currencyRatesOtherSection => '기타 통화';

  @override
  String get currencyRatesCustomBadge => '사용자 지정';

  @override
  String currencyRatesEditTitle(String from, String to) {
    return '$from → $to 환율';
  }

  @override
  String get currencyRatesUseDefault => '기본값 사용';

  @override
  String get currencyRatesResetAll => '모두 초기화';

  @override
  String get currencyRatesResetConfirm => '모든 사용자 지정 환율을 기본값으로 초기화할까요?';

  @override
  String get currencyRatesAdd => '통화 추가';

  @override
  String get backupImportCsv => 'CSV 가져오기';

  @override
  String get backupImportCsvAction => '가져오기';

  @override
  String get backupCsvEmpty => 'CSV에서 유효한 거래를 찾지 못했습니다';

  @override
  String backupCsvPreviewCount(int count) {
    return '가져올 거래: $count건';
  }

  @override
  String backupCsvPreviewNewWallets(String wallets) {
    return '새로 생성할 지갑: $wallets';
  }

  @override
  String backupCsvPreviewSkipped(int count) {
    return '건너뛴 행: $count건';
  }

  @override
  String backupCsvImported(int count) {
    return '$count건의 거래를 가져왔습니다';
  }

  @override
  String get walletLabel => '지갑';

  @override
  String get currencyRatesSourceSection => '환율 출처';

  @override
  String get currencyRatesSourceFawaz => 'Fawaz Ahmed API';

  @override
  String get currencyRatesSourceFawazDesc => 'jsDelivr CDN · 150개 이상 통화, 매일';

  @override
  String get currencyRatesSourceExchangeRate => 'ExchangeRate-API';

  @override
  String get currencyRatesSourceExchangeRateDesc =>
      'Open Access · 150개 이상 통화, 매일';

  @override
  String get currencyRatesSourceManual => '수동 (오프라인)';

  @override
  String get currencyRatesSourceManualDesc => '네트워크 요청 없음, 기본 및 사용자 지정 환율';

  @override
  String get currencyRatesUpdating => '환율 업데이트 중...';

  @override
  String currencyRatesUpdatedAt(String date) {
    return '업데이트: $date';
  }

  @override
  String get currencyRatesNeverUpdated => '아직 업데이트되지 않음';

  @override
  String get currencyRatesOfflineHint => '자동 업데이트가 꺼져 있습니다';

  @override
  String get currencyRatesUpdateNow => '지금 업데이트';

  @override
  String get currencyRatesRetry => '다시 시도';

  @override
  String get currencyRatesUpdateError => '환율을 업데이트할 수 없습니다. 캐시를 사용합니다.';

  @override
  String currencyRatesFallbackNotice(String source) {
    return '백업 출처로 업데이트됨 ($source)';
  }

  @override
  String get currencyRatesApiBadge => 'API';

  @override
  String get currencyRatesAttribution => '환율 제공: ExchangeRate-API';

  @override
  String currencyRatesMarketHint(String from, String rate, String to) {
    return '시장 환율: 1 $from = $rate $to';
  }

  @override
  String transferDescriptionSameCurrency(String from, String to) {
    return '$from에서 $to(으)로 이체';
  }

  @override
  String get currencyRatesUpdateErrorNoCache =>
      '환율을 업데이트할 수 없습니다. 기본 환율을 사용합니다.';

  @override
  String get currencyRatesInvalidError => '유효한 양수 환율을 입력하세요';

  @override
  String get currencyRatesNoRateBadge => '환율 없음';

  @override
  String currencyRatesDefaultHint(String from, String rate, String to) {
    return '기본 환율: 1 $from = $rate $to';
  }

  @override
  String get resetFilters => '필터 초기화';

  @override
  String get appLockDelay => '자동 잠금 지연';

  @override
  String get appLockDelayImmediate => '즉시';

  @override
  String appLockDelaySeconds(int seconds) {
    return '$seconds초';
  }

  @override
  String appLockDelayMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String get walletEditTooltip => '지갑 편집';

  @override
  String get dateRangeLast7Days => '최근 7일';

  @override
  String get dateRangeLast30Days => '최근 30일';

  @override
  String get dateRangeThisYear => '올해';

  @override
  String get datePickerSelectRange => '기간 선택';

  @override
  String get datePickerSelectDate => '날짜 선택';

  @override
  String get datePickerApply => '적용';

  @override
  String get listsTitle => '목록';

  @override
  String get shoppingListsTitle => '쇼핑 목록';

  @override
  String get listsPlaceholderSubtitle => '쇼핑 목록이 곧 추가될 예정입니다.';

  @override
  String get shoppingListsActiveTab => '진행 중';

  @override
  String get shoppingListsArchiveTab => '보관함';

  @override
  String get shoppingListsEmptyTitle => '쇼핑 목록이 없습니다';

  @override
  String get shoppingListsEmptySubtitle =>
      '목록을 만들어 구매 항목을 체크하고 예산을 관리하며 지출로 전환하세요.';

  @override
  String get shoppingListsArchiveEmptyTitle => '보관함이 비어 있습니다';

  @override
  String get shoppingListsArchiveEmptySubtitle => '보관된 쇼핑 목록이 여기에 표시됩니다.';

  @override
  String get shoppingListCreateTitle => '새 목록';

  @override
  String get shoppingListEditTitle => '목록 수정';

  @override
  String get shoppingListNameLabel => '목록 이름';

  @override
  String get shoppingListNameHint => '예: 장보기';

  @override
  String get shoppingListTitleRequired => '목록 이름을 입력하세요';

  @override
  String get shoppingListLimitLabel => '예산 한도';

  @override
  String get shoppingListLimitHint => '선택 사항';

  @override
  String get shoppingListWalletLabel => '지갑';

  @override
  String shoppingListBoughtProgress(Object checked, Object total) {
    return '$total개 중 $checked개 구매';
  }

  @override
  String get shoppingListEditAction => '수정';

  @override
  String get shoppingListArchiveAction => '보관';

  @override
  String get shoppingListRestoreAction => '복원';

  @override
  String get shoppingListLinkedBadge => '지출 연결됨';

  @override
  String shoppingProjectedOverage(Object amount) {
    return '$amount 초과 예상';
  }

  @override
  String shoppingListLimitExceededShort(Object amount) {
    return '$amount 초과';
  }

  @override
  String shoppingListLimitWarningShort(Object percent) {
    return '한도의 $percent%';
  }

  @override
  String get shoppingListArchivedToast => '목록이 보관되었습니다';

  @override
  String get shoppingListRestoredToast => '목록이 복원되었습니다';

  @override
  String get shoppingListUndoAction => '실행 취소';

  @override
  String get shoppingListNotFound => '쇼핑 목록을 찾을 수 없습니다';

  @override
  String get shoppingListCheckedTotalLabel => '구매함';

  @override
  String get shoppingListPlannedTotalLabel => '합계';

  @override
  String get shoppingListAddLimitButton => '한도 설정';

  @override
  String shoppingListTotalPlannedValue(Object amount) {
    return '목록 합계: $amount';
  }

  @override
  String shoppingListLimitExceededBanner(Object amount) {
    return '한도를 $amount 초과했습니다';
  }

  @override
  String shoppingListLimitWarningBanner(Object percent, Object remaining) {
    return '한도의 $percent% 사용 · $remaining 남음';
  }

  @override
  String shoppingListLimitRemainingText(Object amount) {
    return '남은 한도: $amount';
  }

  @override
  String get shoppingListTransferToExpense => '지출로 이동';

  @override
  String shoppingListTransferWithAmount(Object amount) {
    return '지출로 이동 · $amount';
  }

  @override
  String get shoppingListTransferredPrompt => '지출이 저장되고 연결되었습니다';

  @override
  String get shoppingListLinkedExpenseTitle => '지출에 연결됨';

  @override
  String get shoppingListSyncAmountAction => '지출 금액 업데이트';

  @override
  String get shoppingListLinkedAmountUpdated => '지출 금액이 업데이트되었습니다';

  @override
  String get shoppingListUnlinkAction => '연결 해제';

  @override
  String get shoppingListLinkExistingAction => '기존 지출 연결';

  @override
  String get shoppingListNoExpensesToLink => '이 지갑에 최근 지출이 없습니다';

  @override
  String get shoppingListEmptyItemsTitle => '목록이 비어 있습니다';

  @override
  String get shoppingListEmptyItemsSubtitle => '아래에서 항목을 추가하세요 — 가격은 선택 사항입니다.';

  @override
  String shoppingListCheckedSection(Object count) {
    return '구매 완료 ($count)';
  }

  @override
  String get shoppingItemAddHint => '항목 추가...';

  @override
  String get shoppingItemPriceHint => '가격';

  @override
  String get shoppingItemEditTitle => '항목 수정';

  @override
  String get shoppingItemNameLabel => '항목 이름';

  @override
  String get shoppingItemNameRequired => '항목 이름을 입력하세요';

  @override
  String get shoppingItemPriceLabel => '단가';

  @override
  String get shoppingListDuplicateAction => '복제';

  @override
  String get shoppingListDuplicatedToast => '목록이 복제되었습니다';

  @override
  String get shoppingListUncheckAllAction => '모두 선택 해제';

  @override
  String get shoppingListClearCheckedAction => '구매 항목 삭제';

  @override
  String get shoppingListArchivedBanner => '보관된 목록 — 읽기 전용';

  @override
  String get shoppingItemDeletedToast => '항목이 삭제되었습니다';

  @override
  String get shoppingItemInvalidNumber => '올바른 숫자를 입력하세요';

  @override
  String get shoppingItemQuantityLabel => '수량';

  @override
  String shoppingItemLineTotal(Object amount) {
    return '합계: $amount';
  }

  @override
  String get shoppingListLimitReachedText => '한도 도달';

  @override
  String get searchListsHint => '목록 검색...';

  @override
  String get searchLoansHint => '대출 검색...';

  @override
  String get searchItemsHint => '항목 검색...';

  @override
  String get searchNothingFound => '결과가 없습니다';

  @override
  String shoppingListCopyTitle(String title) {
    return '$title (사본)';
  }

  @override
  String get shoppingListDeletedToast => '목록이 삭제되었습니다';

  @override
  String get shoppingListCheckedClearedToast => '선택한 항목이 삭제되었습니다';

  @override
  String get shoppingUnitPcs => '개';

  @override
  String get shoppingUnitKg => 'kg';

  @override
  String get shoppingUnitG => 'g';

  @override
  String get shoppingUnitL => 'L';

  @override
  String get shoppingUnitMl => 'mL';

  @override
  String get shoppingUnitPack => '팩';

  @override
  String get shoppingItemEditPriceHint => '가격 편집';

  @override
  String get shoppingItemUnitLabel => '단위';

  @override
  String get shoppingListLinkSearchHint => '지출 검색...';

  @override
  String get shoppingItemReorderHint => '항목 순서 변경';

  @override
  String get loansTitle => '대출';

  @override
  String get loansEmptyTitle => '아직 대출이 없습니다';

  @override
  String get loansEmptySubtitle =>
      '주택담보대출, 자동차 대출, 신용카드 및 개인 채무를 상환 일정과 함께 관리하세요.';

  @override
  String get loansEmptyFiltered => '이 카테고리에 항목이 없습니다';

  @override
  String get loansTotalDebt => '총 부채';

  @override
  String loansActiveCount(int count) {
    return '$count건 진행 중';
  }

  @override
  String get loanMonthlyPayment => '월 상환액';

  @override
  String get loanOwedToMe => '받을 돈';

  @override
  String get loanIOwe => '내가 빌림';

  @override
  String loanUpcomingPayment(String name) {
    return '예정: $name';
  }

  @override
  String get loanDueToday => '오늘 상환 예정';

  @override
  String loanDueInDays(int days) {
    return '$days일 후 만기';
  }

  @override
  String get loanFilterAll => '전체';

  @override
  String get loanFilterCredits => '대출';

  @override
  String get loanFilterCreditCards => '카드';

  @override
  String get loanFilterDebts => '채무';

  @override
  String get loanFilterClosed => '완료';

  @override
  String get loanFormNewTitle => '새 대출';

  @override
  String get loanFormEditTitle => '대출 편집';

  @override
  String get loanTypeAnnuity => '원리금균등';

  @override
  String get loanTypeDifferentiated => '원금균등';

  @override
  String get loanTypeCreditCard => '신용카드';

  @override
  String get loanTypePersonalDebt => '개인 채무';

  @override
  String get loanFieldName => '제목';

  @override
  String get loanFieldLender => '은행 / 대출기관';

  @override
  String get loanFieldPerson => '상대방';

  @override
  String get loanFieldPrincipal => '대출 원금';

  @override
  String get loanFieldCreditLimit => '신용 한도';

  @override
  String get loanFieldRemaining => '남은 부채';

  @override
  String get loanFieldRate => '연이율';

  @override
  String get loanReviewTerm => '최초 기간을 알 수 없습니다. 삭제 후 은행에 기간을 확인하세요.';

  @override
  String get loanFieldTermMonths => '기간(개월)';

  @override
  String get loanFieldPaymentDay => '상환일';

  @override
  String get loanFieldGraceEnd => '유예 기간 종료';

  @override
  String get loanFieldGraceDays => '유예 기간(일)';

  @override
  String get loanFieldNotes => '메모';

  @override
  String get loanValidationName => '제목을 입력하세요';

  @override
  String get loanValidationAmount => '유효한 금액을 입력하세요';

  @override
  String get loanCreateAction => '대출 추가';

  @override
  String get loanPayAction => '납부';

  @override
  String get loanAvailableCredit => '사용 가능';

  @override
  String get loanClosedBadge => '완료';

  @override
  String get loanArchiveAction => '완료로 표시';

  @override
  String get loanRestoreAction => '다시 열기';

  @override
  String get loanPaidLabel => '상환됨';

  @override
  String get loanOverpaymentRemaining => '남은 이자';

  @override
  String get loanNextPaymentDate => '다음 상환일';

  @override
  String get loanPaymentRegular => '정기';

  @override
  String get loanPaymentEarly => '조기';

  @override
  String get loanPrincipalPart => '원금';

  @override
  String get loanInterestPart => '이자';

  @override
  String get loanStrategyReduceTerm => '기간 단축하기';

  @override
  String get loanStrategyReducePayment => '상환액 줄이기';

  @override
  String get loanSavedInterest => '절약된 이자';

  @override
  String get loanMonthsSaved => '단축된 개월 수';

  @override
  String get loanNewMonthlyPayment => '새 월 상환액';

  @override
  String get loanCreateTransaction => '지갑 거래 생성';

  @override
  String get loanScheduleTab => '일정';

  @override
  String get loanHistoryTab => '내역';

  @override
  String get loanNoSchedule => '예정된 상환이 없습니다';

  @override
  String get loanNoPayments => '아직 상환 내역이 없습니다';

  @override
  String get loanSaveAction => '저장';

  @override
  String get loanEditAction => '편집';

  @override
  String get loanDeleteAction => '삭제';

  @override
  String loanOverdueDays(int days) {
    return '$days일 연체';
  }

  @override
  String get loanNotFound => '대출을 찾을 수 없습니다';

  @override
  String get loanFieldStartDate => '시작일';

  @override
  String get loanValidationRemainingExceedsPrincipal => '잔액은 원금을 초과할 수 없습니다';

  @override
  String get loanValidationTerm => '1~600개월 사이의 기간을 입력하세요';

  @override
  String get loanValidationRate => '0~999% 사이의 금리를 입력하세요';

  @override
  String get loanPaymentExceedsBalance => '원금 상환액이 남은 채무를 초과합니다';

  @override
  String get loanAddCard => '카드 추가';

  @override
  String get loanAddDebt => '채무 추가';

  @override
  String get loanDebtAmount => '채무 금액';

  @override
  String get loanReceiveAction => '받기';

  @override
  String get transferFullBalance => '잔액 전액';

  @override
  String get loanPaymentDate => '결제일';

  @override
  String loanWalletAmountHint(String amount) {
    return '지갑: $amount';
  }

  @override
  String get loanCategoryCredit => '대출';

  @override
  String get loanSchemeAnnuityHint => '매월 동일한 상환액';

  @override
  String get loanSchemeDifferentiatedHint => '매월 상환액이 감소';

  @override
  String get loanSectionMain => '기본 정보';

  @override
  String get loanSectionTerms => '조건';

  @override
  String get loanSectionSchedule => '일정 및 지갑';

  @override
  String get loanNotSet => '설정 안 됨';

  @override
  String loanPaymentDayValue(int day) {
    return '$day일';
  }

  @override
  String get loanTotalInterest => '총 이자';

  @override
  String get shoppingNoWallet => '지갑 없음';

  @override
  String get loanFullPrincipal => '원금 전액';

  @override
  String get loanBalanceAfterPayment => '결제 후 잔액';

  @override
  String get clearAmount => '금액 지우기';

  @override
  String get shopProduce => '과일과 채소';

  @override
  String get shopDairy => '유제품';

  @override
  String get shopMeat => '고기와 생선';

  @override
  String get shopDrinks => '음료';

  @override
  String get shopPantry => '식료품';

  @override
  String get shopHousehold => '생활용품';

  @override
  String get shopOther => '기타';

  @override
  String get shopAdd => '추가';

  @override
  String get shopMilk => '우유';

  @override
  String get shopBread => '빵';

  @override
  String get shopEggs => '달걀';

  @override
  String get shopRice => '쌀';

  @override
  String get shopPasta => '파스타';

  @override
  String get shopOil => '기름';

  @override
  String get shopSoap => '비누';

  @override
  String get shopDetergent => '세제';

  @override
  String get shopBags => '쓰레기봉투';

  @override
  String get shopWater => '물';

  @override
  String get shopSnacks => '간식';

  @override
  String get shopWipes => '물티슈';

  @override
  String get undoDeleted => '삭제됨';

  @override
  String get undoArchived => '보관됨';

  @override
  String get undoRestored => '복원됨';

  @override
  String get shopBulk => '여러 상품 추가';

  @override
  String get shopLiteral => '입력한 이름 유지';

  @override
  String get shopMerge => '수량 늘리기';

  @override
  String get shopMissing => '가격 없음';

  @override
  String get shopPlan => '계획';

  @override
  String get shopForecast => '계획 대비';

  @override
  String get shopActual => '실제 단가';

  @override
  String get shopMode => '쇼핑 모드';

  @override
  String get shopFinish => '쇼핑 완료';

  @override
  String get shopMove => '남은 상품을 새 목록으로 이동';

  @override
  String get shopTemplate => '템플릿';

  @override
  String get shopRefresh => '가격 업데이트';

  @override
  String get shopHistory => '가격 내역';

  @override
  String get shopPin => '즐겨찾기';

  @override
  String get shopClear => '추천 및 즐겨찾기 지우기';

  @override
  String get shopBarcode => '바코드';

  @override
  String get shopReceipt => '영수증';

  @override
  String get shopScanError => '사진을 읽을 수 없습니다';

  @override
  String get shopManual => '수동';

  @override
  String get shopRecent => '최근';

  @override
  String get shopFrequent => '자주 구매';

  @override
  String get periodLastYear => '작년';

  @override
  String get profileCurrencyAndRates => '통화 및 환율';

  @override
  String get profileSecurity => '보안';

  @override
  String get shopCamera => '카메라';

  @override
  String get shopGallery => '파일';

  @override
  String get planFree => '이번 달 가용 금액';

  @override
  String get planDaily => '하루 기준';

  @override
  String get planGoals => '저축 목표';

  @override
  String get planTarget => '목표 금액';

  @override
  String get planDeposit => '저축하기';

  @override
  String get planRelease => '돌려놓기';

  @override
  String get planDue => '목표일';

  @override
  String get planNote => '향후 수입을 제외한 이 지갑의 추정치입니다. 정기 지출과 동일 통화 대출의 중복을 확인하세요.';

  @override
  String get planRemove => '목표를 삭제하고 저축액을 돌려놓을까요?';

  @override
  String get planPin => '템플릿 고정';

  @override
  String get planUnpin => '고정 해제';

  @override
  String get planChange => '이전 기간 대비 변화';

  @override
  String get planLargest => '가장 큰 변화';

  @override
  String get planLeft => '남은 금액';

  @override
  String get uxMore => '더보기';

  @override
  String get uxNav => '하단 메뉴';

  @override
  String get uxHow => '계산 방법';

  @override
  String get uxShort => '부족액';

  @override
  String get uxOver => '예산 초과';

  @override
  String get uxCreate => '목표 만들기';

  @override
  String get uxLimit => '사용 가능 금액';

  @override
  String get uxExtra => '가용 잔액을 초과합니다. 계속할까요?';

  @override
  String get uxAgain => '저장 후 추가';

  @override
  String get uxDraft => '초안을 복구할까요?';

  @override
  String get uxOpening => '초기 잔액';

  @override
  String get uxSkip => '건너뛰기';

  @override
  String get uxBackup => '최근 백업';

  @override
  String get uxLargest => '가장 큰 지출';

  @override
  String get uxHint => '+를 길게 눌러 바로 가기를 보세요. 오른쪽으로 밀면 반복됩니다.';

  @override
  String get uxAfter => '구매 후';

  @override
  String get uxTrack => '무엇을 관리할까요?';

  @override
  String get uxFail => '저장하지 못했습니다. 다시 시도하세요.';

  @override
  String get uxFinish => '목표 달성!';

  @override
  String get uxNew => '이번 기간 신규';

  @override
  String get uxGoalsEmpty => '목표를 만들고 저축해 보세요. 지갑 잔액은 변하지 않습니다.';

  @override
  String get uxChart => '차트 변경';

  @override
  String get uxSaved => '거래 저장됨';

  @override
  String get uxRise => '지출 증가액';

  @override
  String get uxFall => '지출 감소액';

  @override
  String get uxNoBackup => '백업 없음';

  @override
  String get walletCurrencyLocked =>
      '이 지갑에는 데이터가 있습니다. 다른 통화를 사용하려면 지갑을 새로 만들고 이체하세요.';

  @override
  String get monthPlanTitle => '월간 계획';

  @override
  String get missedTransactions => '누락된 거래';

  @override
  String get hideKeypad => '키보드 숨기기';
}
