// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get betweenWallets => 'Hesaplar arası';

  @override
  String get shoppingAfterAll => 'Alışveriş sonrası';

  @override
  String get loanUsed => 'Kullanılan';

  @override
  String get yes => 'Evet';

  @override
  String get no => 'Hayır';

  @override
  String get bottomSheetClose => 'Kapat';

  @override
  String get light => 'Açık';

  @override
  String get dark => 'Koyu';

  @override
  String get homeButtonIncome => 'Gelir';

  @override
  String get homeButtonExpense => 'Gider';

  @override
  String get profileTitle => 'Ayarlar';

  @override
  String get profileTheme => 'Tema';

  @override
  String get profileMainCurrency => 'Ana para birimi';

  @override
  String get profileSupport => 'Destek';

  @override
  String get profileEdit => 'Düzenle';

  @override
  String get settingWalletTitleAdd => 'Cüzdan oluştur';

  @override
  String get settingWalletTitleUpdate => 'Mevcut cüzdan ayarları';

  @override
  String get settingWalletName => 'Ad*';

  @override
  String get settingWalletDescription => 'Açıklama';

  @override
  String get settingWalletCurrency => 'Para birimi*';

  @override
  String get settingWalletShowBalance => 'Bakiyeyi ana ekranda göster';

  @override
  String get settingWalletIsRoundUp => 'Tutarları tam sayıya yuvarla';

  @override
  String get settingWalletButtonAdd => 'Cüzdan ekle';

  @override
  String get settingWalletButtonSave => 'Kaydet';

  @override
  String get settingWalletErrorName => 'Adı girin';

  @override
  String get settingWalletErrorCurrency => 'Bir para birimi seçin';

  @override
  String get walletItemName => 'ad';

  @override
  String get walletItemDescription => 'açıklama';

  @override
  String get currentWalletBottomTitle => 'Cüzdanlarınız';

  @override
  String get tranItemToday => 'bugün';

  @override
  String get tranItemYesterday => 'dün';

  @override
  String get tranItemIncome => 'gelir kaynağı:';

  @override
  String get tranItemExpense => 'harcama:';

  @override
  String get tranItemErrorAmount => 'Tutarı girin';

  @override
  String get tranItemErrorCategory => 'Kategoriyi girin';

  @override
  String get dialogDeleteTitle => 'Onayla';

  @override
  String get dialogDeleteContent =>
      'Bu öğeyi silmek istediğinizden emin misiniz?';

  @override
  String get dialogDeleteDelete => 'Sil';

  @override
  String get dialogDeleteCancel => 'İptal';

  @override
  String get analyticsTitle => 'Analiz';

  @override
  String get analyticsCategoryItemCount => 'işlem';

  @override
  String analyticsCategoryPeriod(String period) {
    return '$period';
  }

  @override
  String analyticsCategoryEmpty(String period) {
    return '$period dönemi için analiz yok';
  }

  @override
  String get analyticsCategoryEmptyDesc =>
      'Detaylı analiz grafiklerini görmek için işlem ekleyin veya başka bir dönem seçin.';

  @override
  String get analyticsIncome => 'Gelirler';

  @override
  String get analyticsExpenses => 'Giderler';

  @override
  String get analyticsTotal => 'Toplam';

  @override
  String get analyticsTurnover => 'Toplam para hareketi';

  @override
  String get analyticsTotalPeriod => 'Toplam';

  @override
  String get walletFieldEmpty => 'Bir cüzdan seçin';

  @override
  String get transferTitle => 'Cüzdanlar arası transfer';

  @override
  String get transferAmount => 'Tutar';

  @override
  String get transferExchangeRate => 'Döviz kuru';

  @override
  String get transferTotal => 'Toplam';

  @override
  String get transferDone => 'Bitti';

  @override
  String get transferErrorWallet => 'Farklı cüzdanlar seçin';

  @override
  String transferDescription(String from, String to, String rate) {
    return '$from cüzdanından $to cüzdanına transfer, döviz kuru $rate';
  }

  @override
  String get from => 'Nereden';

  @override
  String get to => 'Nereye';

  @override
  String get rfcSalary => 'Maaş';

  @override
  String get rfcBonuses => 'Primler';

  @override
  String get rfcGifts => 'Hediyeler';

  @override
  String get rfcSales => 'Satışlar';

  @override
  String get rfcInvestments => 'Yatırımlar';

  @override
  String get rfcRent => 'Kira';

  @override
  String get rfcFreelance => 'Serbest çalışma';

  @override
  String get rfcDividends => 'Temettüler';

  @override
  String get rfcTaxRefunds => 'Vergi iadeleri';

  @override
  String get rfcCashback => 'Nakit iade';

  @override
  String get rfcOtherIncome => 'Diğer gelirler';

  @override
  String get rfcFoodAndDrinks => 'Yiyecek ve içecek';

  @override
  String get rfcGroceries => 'Market';

  @override
  String get rfcRestaurantsAndCafes => 'Restoran ve kafeler';

  @override
  String get rfcTransport => 'Ulaşım';

  @override
  String get rfcPublicTransport => 'Toplu taşıma';

  @override
  String get rfcPrivateTransport => 'Özel ulaşım';

  @override
  String get rfcFuel => 'Yakıt';

  @override
  String get rfcParking => 'Otopark';

  @override
  String get rfcHousing => 'Konut';

  @override
  String get rfcRentExpenses => 'Kira';

  @override
  String get rfcMortgage => 'Konut kredisi';

  @override
  String get rfcUtilities => 'Faturalar';

  @override
  String get rfcRepairsAndMaintenance => 'Onarım ve bakım';

  @override
  String get rfcClothingAndFootwear => 'Giyim ve ayakkabı';

  @override
  String get rfcHealth => 'Sağlık';

  @override
  String get rfcMedicine => 'İlaç';

  @override
  String get rfcInsurance => 'Sigorta';

  @override
  String get rfcDoctorVisits => 'Doktor ziyaretleri';

  @override
  String get rfcEntertainment => 'Eğlence';

  @override
  String get rfcMoviesAndTheater => 'Sinema ve tiyatro';

  @override
  String get rfcTravelAndVacations => 'Seyahat ve tatil';

  @override
  String get rfcHobbies => 'Hobiler';

  @override
  String get rfcSportsAndFitness => 'Spor ve fitness';

  @override
  String get rfcGymMemberships => 'Spor salonu üyelikleri';

  @override
  String get rfcSportsEvents => 'Spor etkinlikleri';

  @override
  String get rfcEducation => 'Eğitim';

  @override
  String get rfcCoursesAndTraining => 'Kurslar ve eğitimler';

  @override
  String get rfcLearningMaterials => 'Eğitim materyalleri';

  @override
  String get rfcLoansAndDebts => 'Krediler ve borçlar';

  @override
  String get rfcLoanPayments => 'Kredi ödemeleri';

  @override
  String get rfcLoanInterest => 'Kredi faizi';

  @override
  String get rfcPets => 'Evcil hayvanlar';

  @override
  String get rfcFoodAndCare => 'Mama ve bakım';

  @override
  String get rfcVeterinary => 'Veteriner';

  @override
  String get rfcGiftsAndCharity => 'Hediyeler ve bağış';

  @override
  String get rfcInternetAndCommunication => 'İnternet ve iletişim';

  @override
  String get rfcPersonalExpenses => 'Kişisel harcamalar';

  @override
  String get rfcInvestmentsExpenses => 'Yatırımlar';

  @override
  String get rfcOtherExpenses => 'Diğer giderler';

  @override
  String get rfcTransfer => 'Transfer';

  @override
  String get rfcAuto => 'Otomobil';

  @override
  String get rfcAutoFuel => 'Yakıt';

  @override
  String get rfcAutoMaintenance => 'Bakım';

  @override
  String get rfcAutoInsurance => 'Sigorta';

  @override
  String get rfcAutoRepairs => 'Onarım';

  @override
  String get rfcAutoParking => 'Otopark';

  @override
  String get rfcAutoCarTolls => 'Geçiş ücretleri';

  @override
  String get rfcAutoCarWash => 'Oto yıkama';

  @override
  String get rfcAutoTires => 'Lastikler';

  @override
  String get rfcAutoRegistration => 'Tescil';

  @override
  String get settingTranTitle => 'Düzenle';

  @override
  String get settingTranTitleNew => 'Yeni işlem';

  @override
  String get settingTranSave => 'Kaydet';

  @override
  String get settingTranIncome => 'Gelir';

  @override
  String get settingTranExpenses => 'Gider';

  @override
  String get settingTranDescription => 'Açıklama';

  @override
  String get totalSum => 'Güncel bakiye';

  @override
  String get incomesSum => 'Gelirler';

  @override
  String get expensesSum => 'Giderler';

  @override
  String get backupTitle => 'Yedekleme ve geri yükleme';

  @override
  String get backupButton => 'Yedekleme ve geri yükleme';

  @override
  String get backupFilename => 'Dosya adı';

  @override
  String get backupSize => 'Boyut';

  @override
  String get backupArchiving => 'Yedek oluştur';

  @override
  String get backupRecovery => 'Yedekten geri yükle';

  @override
  String get walletsTitle => 'Cüzdanlarım';

  @override
  String get walletsButton => 'Cüzdanlarım';

  @override
  String get transactionsTitle => 'İşlemler';

  @override
  String get error => 'Hata';

  @override
  String get success => 'Başarılı';

  @override
  String get backupSavedSuccess => 'Yedek başarıyla kaydedildi';

  @override
  String get backupRestoredSuccess => 'Veriler başarıyla geri yüklendi';

  @override
  String get backupCancelled => 'Yedek kaydetme iptal edildi';

  @override
  String get backupErrorMsg => 'Seçilen dosya geçerli bir Pecunia yedeği değil';

  @override
  String get backupRestoreConfirmTitle => 'Veriler geri yüklensin mi?';

  @override
  String get backupRestoreConfirmContent =>
      'Mevcut veriler seçilen yedek dosyasıyla tamamen değiştirilecektir. Bu işlem geri alınamaz.';

  @override
  String get appLockTitle => 'Uygulama kilitli';

  @override
  String get appLockSubtitle => 'Finansınızı açmak için kilidi açın';

  @override
  String get appLockPinLabel => 'PIN';

  @override
  String get appLockPinError => 'Hatalı PIN';

  @override
  String get appLockUnlock => 'Kilidi aç';

  @override
  String get appLockUseBiometric => 'Biyometri kullan';

  @override
  String get appLockBiometricReason => 'Pecunia kilidini aç';

  @override
  String get appLockEnable => 'Uygulama kilidi';

  @override
  String get appLockSetPinTitle => 'Uygulama PIN\'i belirle';

  @override
  String get appLockSetPinContent => 'En az 4 haneli bir PIN seçin';

  @override
  String get appLockSavePin => 'PIN\'i kaydet';

  @override
  String get appLockBiometricEnable => 'Biyometri ile aç';

  @override
  String get appLockChangePin => 'PIN\'i değiştir';

  @override
  String get appLockChangePinTitle => 'Uygulama PIN\'ini değiştir';

  @override
  String get appLockBiometricError => 'Biyometrik doğrulama başarısız oldu';

  @override
  String get labelSubcategory => 'Alt kategori';

  @override
  String get startupErrorTitle => 'Uygulama başlatılamadı';

  @override
  String get startupErrorRetry => 'Tekrar dene';

  @override
  String get dataLoadError => 'Veriler yüklenemedi';

  @override
  String get routeErrorTitle => 'Sayfa bulunamadı';

  @override
  String get routeErrorHome => 'Ana sayfaya git';

  @override
  String get walletDeleteLastError => 'Son cüzdan silinemez';

  @override
  String get monthlySummary => 'Aylık özet';

  @override
  String get searchPlaceholder => 'Açıklama, kategori veya tutara göre ara...';

  @override
  String get emptySearchTitle => 'Sonuç bulunamadı';

  @override
  String get emptySearchDesc =>
      'Arama terimini değiştirmeyi veya filtreyi temizlemeyi deneyin.';

  @override
  String get emptyTransactionsTitle => 'İşlem yok';

  @override
  String get emptyTransactionsDesc =>
      'Seçilen dönem için bu kategoride işlem bulunamadı.';

  @override
  String get totalForPeriod => 'Dönem toplamı';

  @override
  String get dateToday => 'Bugün';

  @override
  String get dateTomorrow => 'Yarın';

  @override
  String get timeLabel => 'Saat';

  @override
  String get dateYesterday => 'Dün';

  @override
  String get emptyHistoryTitle => 'Geçmiş boş';

  @override
  String get emptyHistoryDesc =>
      'Bu cüzdan için son işlemleriniz burada görünecektir.';

  @override
  String get profileDonate => 'Projeyi destekle';

  @override
  String get donateTitle => 'Projeyi destekle';

  @override
  String get donateThanks => 'Pecunia\'yı kullandığınız için teşekkürler!';

  @override
  String get donateDescription =>
      'Uygulamayı beğendiyseniz, yazara bağışta bulunabilir veya görüş ve önerilerinizi e-posta ile gönderebilirsiniz.';

  @override
  String get donateContactAuthor => 'Yazarla iletişime geç';

  @override
  String get donateCrypto => 'Kripto bağışla';

  @override
  String get donateCopied => 'Adres panoya kopyalandı';

  @override
  String get categoriesTitle => 'Kategoriler';

  @override
  String get categoriesButton => 'Kategoriler';

  @override
  String get categoriesCustomSection => 'Özel kategoriler';

  @override
  String get categoriesBuiltInSection => 'Yerleşik kategoriler';

  @override
  String get categoriesAdd => 'Yeni kategori';

  @override
  String get categoriesAddSubcategory => 'Yeni alt kategori';

  @override
  String get categoriesEdit => 'Kategoriyi düzenle';

  @override
  String get categoriesEditSubcategory => 'Alt kategoriyi düzenle';

  @override
  String get categoriesNameHint => 'Kategori adı';

  @override
  String get categoriesNameEmptyError => 'Kategori adını girin';

  @override
  String get categoriesIconLabel => 'Simge';

  @override
  String get categoriesArchive => 'Arşivle';

  @override
  String get categoriesRestore => 'Geri yükle';

  @override
  String get categoriesArchivedBadge => 'Arşivlendi';

  @override
  String get categoriesShowArchived => 'Arşivlenenleri göster';

  @override
  String get categoriesEmptyCustom => 'Henüz özel kategori yok';

  @override
  String get homeButtonTransfer => 'Transfer';

  @override
  String get profileLanguage => 'Dil';

  @override
  String get profileAppearance => 'Görünüm';

  @override
  String get profileManagement => 'Yönetim';

  @override
  String get profileAbout => 'Hakkında';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get analyticsPeriodYear => 'Yıl';

  @override
  String get analyticsPeriodMonth => 'Ay';

  @override
  String get analyticsPeriodDay => 'Gün';

  @override
  String get analyticsPrevPeriod => 'Önceki dönem';

  @override
  String get analyticsNextPeriod => 'Sonraki dönem';

  @override
  String transactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count işlem',
      one: '$count işlem',
    );
    return '$_temp0';
  }

  @override
  String get transferNeedTwoWallets =>
      'Transfer için en az iki cüzdan gereklidir';

  @override
  String get swapWallets => 'Cüzdanları değiştir';

  @override
  String get transferRateDirection => 'Döviz kuru yönünü tersine çevir';

  @override
  String get backupDescription =>
      'Veritabanının bir kopyasını cihazınıza kaydedin veya bir .db dosyasından verileri geri yükleyin.';

  @override
  String get backupRestoreConfirmAction => 'Geri yükle';

  @override
  String get balanceHidden => 'Gizli';

  @override
  String get categoryHide => 'Kategoriyi gizle';

  @override
  String get categoryShow => 'Kategoriyi göster';

  @override
  String get walletEdit => 'Cüzdanı düzenle';

  @override
  String get searchClear => 'Aramayı temizle';

  @override
  String get navHome => 'Ana Sayfa';

  @override
  String get periodThisMonth => 'Bu ay';

  @override
  String get periodLastMonth => 'Geçen ay';

  @override
  String get periodCustom => 'Özel';

  @override
  String get categoryAddShort => 'Ekle';

  @override
  String get transactionDeleted => 'İşlem silindi';

  @override
  String get undoAction => 'Geri al';

  @override
  String analyticsVsPrevious(String delta) {
    return 'öncekine göre $delta';
  }

  @override
  String get analyticsAllWallets => 'Tüm cüzdanlar';

  @override
  String budgetDialogTitle(String category) {
    return 'Aylık limit: $category';
  }

  @override
  String get budgetMonthlyLimit => 'Aylık limit';

  @override
  String get budgetClear => 'Kaldır';

  @override
  String get backupWrongPassword => 'Hatalı yedekleme şifresi';

  @override
  String get backupPasswordCreateTitle => 'Yedeği koru';

  @override
  String get backupPasswordCreateHint =>
      'Bir şifre girin. Bu yedeği başka bir cihazda veya yeniden yüklemeden sonra geri yüklemek için buna ihtiyacınız olacak.';

  @override
  String get backupPasswordRestoreTitle => 'Yedekleme şifresini girin';

  @override
  String get backupPasswordRestoreHint =>
      'Bu yedeği oluştururken kullandığınız şifreyi girin.';

  @override
  String get backupPasswordLabel => 'Şifre';

  @override
  String get backupPasswordConfirmLabel => 'Şifreyi onayla';

  @override
  String get backupPasswordEmptyError => 'Bir şifre girin';

  @override
  String get backupPasswordMismatchError => 'Şifreler eşleşmiyor';

  @override
  String get backupPasswordSubmit => 'Devam et';

  @override
  String get tranRepeatLabel => 'Yinele';

  @override
  String get tranRepeatNone => 'Yineleme';

  @override
  String get tranRepeatWeekly => 'Haftalık';

  @override
  String get tranRepeatMonthly => 'Aylık';

  @override
  String budgetWarningAlert(String category, int percent) {
    return '$category bütçesi %$percent düzeyine ulaştı';
  }

  @override
  String budgetExceededAlert(String category, int percent) {
    return '$category bütçesi aşıldı (%$percent)';
  }

  @override
  String get backupExportCsv => 'CSV Dışa Aktar';

  @override
  String get recurringTitle => 'Yinelenen işlemler';

  @override
  String get recurringEmptyTitle => 'Yinelenen işlem yok';

  @override
  String get recurringEmptySubtitle =>
      'Abonelikler, kira veya maaş için plan ekleyin';

  @override
  String get recurringAdd => 'Yeni kural';

  @override
  String get recurringEdit => 'Kuralı düzenle';

  @override
  String get recurringPause => 'Duraklat';

  @override
  String get recurringResume => 'Devam et';

  @override
  String get recurringPaused => 'Duraklatıldı';

  @override
  String recurringNextRun(String date) {
    return 'Sonraki: $date';
  }

  @override
  String get currencyRatesTitle => 'Döviz kurları';

  @override
  String get currencyRatesSubtitle =>
      'Cüzdan bakiyelerini ana para biriminize çevirmek için kullanılır';

  @override
  String currencyRatesBaseInfo(String currency) {
    return 'Temel para birimi: $currency';
  }

  @override
  String get currencyRatesActiveSection => 'Cüzdan ve özel kurlar';

  @override
  String get currencyRatesOtherSection => 'Diğer para birimleri';

  @override
  String get currencyRatesCustomBadge => 'Özel';

  @override
  String currencyRatesEditTitle(String from, String to) {
    return '$from / $to kuru';
  }

  @override
  String get currencyRatesUseDefault => 'Varsayılan';

  @override
  String get currencyRatesResetAll => 'Tümünü sıfırla';

  @override
  String get currencyRatesResetConfirm =>
      'Tüm özel döviz kurları varsayılana sıfırlansın mı?';

  @override
  String get currencyRatesAdd => 'Para birimi ekle';

  @override
  String get backupImportCsv => 'CSV İçe Aktar';

  @override
  String get backupImportCsvAction => 'İçe Aktar';

  @override
  String get backupCsvEmpty => 'CSV içinde geçerli işlem bulunamadı';

  @override
  String backupCsvPreviewCount(int count) {
    return 'İçe aktarılacak işlem: $count';
  }

  @override
  String backupCsvPreviewNewWallets(String wallets) {
    return 'Oluşturulacak cüzdanlar: $wallets';
  }

  @override
  String backupCsvPreviewSkipped(int count) {
    return 'Atlanan satırlar: $count';
  }

  @override
  String backupCsvImported(int count) {
    return '$count işlem içe aktarıldı';
  }

  @override
  String get walletLabel => 'Cüzdan';

  @override
  String get currencyRatesSourceSection => 'Kur kaynağı';

  @override
  String get currencyRatesSourceFawaz => 'Fawaz Ahmed API';

  @override
  String get currencyRatesSourceFawazDesc =>
      'jsDelivr CDN · 150+ para birimi, günlük';

  @override
  String get currencyRatesSourceExchangeRate => 'ExchangeRate-API';

  @override
  String get currencyRatesSourceExchangeRateDesc =>
      'Open Access · 150+ para birimi, günlük';

  @override
  String get currencyRatesSourceManual => 'Manuel (çevrimdışı)';

  @override
  String get currencyRatesSourceManualDesc =>
      'Ağ isteği yok, yerleşik ve özel kurlar';

  @override
  String get currencyRatesUpdating => 'Kurlar güncelleniyor...';

  @override
  String currencyRatesUpdatedAt(String date) {
    return 'Güncellendi: $date';
  }

  @override
  String get currencyRatesNeverUpdated => 'Henüz güncellenmedi';

  @override
  String get currencyRatesOfflineHint => 'Otomatik güncelleme kapalı';

  @override
  String get currencyRatesUpdateNow => 'Şimdi güncelle';

  @override
  String get currencyRatesRetry => 'Tekrar dene';

  @override
  String get currencyRatesUpdateError =>
      'Kurlar güncellenemedi. Önbellek kullanılıyor.';

  @override
  String currencyRatesFallbackNotice(String source) {
    return 'Yedek kaynak ile güncellendi ($source)';
  }

  @override
  String get currencyRatesApiBadge => 'API';

  @override
  String get currencyRatesAttribution => 'Kurlar: ExchangeRate-API';

  @override
  String currencyRatesMarketHint(String from, String rate, String to) {
    return 'Piyasa kuru: 1 $from = $rate $to';
  }

  @override
  String transferDescriptionSameCurrency(String from, String to) {
    return '$from cüzdanından $to cüzdanına transfer';
  }

  @override
  String get currencyRatesUpdateErrorNoCache =>
      'Kurlar güncellenemedi. Yerleşik kurlar kullanılıyor.';

  @override
  String get currencyRatesInvalidError => 'Geçerli bir pozitif kur girin';

  @override
  String get currencyRatesNoRateBadge => 'Kur yok';

  @override
  String currencyRatesDefaultHint(String from, String rate, String to) {
    return 'Yerleşik kur: 1 $from = $rate $to';
  }

  @override
  String get resetFilters => 'Filtreleri sıfırla';

  @override
  String get appLockDelay => 'Otomatik kilitleme';

  @override
  String get appLockDelayImmediate => 'Hemen';

  @override
  String appLockDelaySeconds(int seconds) {
    return '$seconds sn';
  }

  @override
  String appLockDelayMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String get walletEditTooltip => 'Cüzdanı düzenle';

  @override
  String get dateRangeLast7Days => 'Son 7 gün';

  @override
  String get dateRangeLast30Days => 'Son 30 gün';

  @override
  String get dateRangeThisYear => 'Bu yıl';

  @override
  String get datePickerSelectRange => 'Dönem seçin';

  @override
  String get datePickerSelectDate => 'Tarih seçin';

  @override
  String get datePickerApply => 'Uygula';

  @override
  String get listsTitle => 'Listeler';

  @override
  String get shoppingListsTitle => 'Alışveriş listeleri';

  @override
  String get listsPlaceholderSubtitle =>
      'Alışveriş listeleri yakında burada görünecek.';

  @override
  String get shoppingListsActiveTab => 'Aktif';

  @override
  String get shoppingListsArchiveTab => 'Arşiv';

  @override
  String get shoppingListsEmptyTitle => 'Henüz liste yok';

  @override
  String get shoppingListsEmptySubtitle =>
      'Alışverişleri işaretlemek, bütçe sınırını izlemek ve harcamaya dönüştürmek için liste oluşturun.';

  @override
  String get shoppingListsArchiveEmptyTitle => 'Arşiv boş';

  @override
  String get shoppingListsArchiveEmptySubtitle =>
      'Arşivlenen listeler burada görünür.';

  @override
  String get shoppingListCreateTitle => 'Yeni liste';

  @override
  String get shoppingListEditTitle => 'Listeyi düzenle';

  @override
  String get shoppingListNameLabel => 'Liste adı';

  @override
  String get shoppingListNameHint => 'örn. Market';

  @override
  String get shoppingListTitleRequired => 'Liste adı girin';

  @override
  String get shoppingListLimitLabel => 'Bütçe limiti';

  @override
  String get shoppingListLimitHint => 'İsteğe bağlı';

  @override
  String get shoppingListWalletLabel => 'Cüzdan';

  @override
  String shoppingListBoughtProgress(Object checked, Object total) {
    return '$total üründen $checked alındı';
  }

  @override
  String get shoppingListEditAction => 'Düzenle';

  @override
  String get shoppingListArchiveAction => 'Arşivle';

  @override
  String get shoppingListRestoreAction => 'Geri yükle';

  @override
  String get shoppingListLinkedBadge => 'Harcamalarda';

  @override
  String shoppingProjectedOverage(Object amount) {
    return 'Tahmini aşım $amount';
  }

  @override
  String shoppingListLimitExceededShort(Object amount) {
    return '$amount aşıldı';
  }

  @override
  String shoppingListLimitWarningShort(Object percent) {
    return 'Limitin %$percent';
  }

  @override
  String get shoppingListArchivedToast => 'Liste arşivlendi';

  @override
  String get shoppingListRestoredToast => 'Liste geri yüklendi';

  @override
  String get shoppingListUndoAction => 'Geri al';

  @override
  String get shoppingListNotFound => 'Alışveriş listesi bulunamadı';

  @override
  String get shoppingListCheckedTotalLabel => 'Alınan';

  @override
  String get shoppingListPlannedTotalLabel => 'Toplam';

  @override
  String get shoppingListAddLimitButton => 'Limit belirle';

  @override
  String shoppingListTotalPlannedValue(Object amount) {
    return 'Liste toplamı: $amount';
  }

  @override
  String shoppingListLimitExceededBanner(Object amount) {
    return 'Limit $amount aşıldı';
  }

  @override
  String shoppingListLimitWarningBanner(Object percent, Object remaining) {
    return 'Limitin %$percent kullanıldı · $remaining kaldı';
  }

  @override
  String shoppingListLimitRemainingText(Object amount) {
    return 'Kalan: $amount';
  }

  @override
  String get shoppingListTransferToExpense => 'Harcamaya aktar';

  @override
  String shoppingListTransferWithAmount(Object amount) {
    return 'Harcamaya aktar · $amount';
  }

  @override
  String get shoppingListTransferredPrompt => 'Harcama kaydedildi ve bağlandı';

  @override
  String get shoppingListLinkedExpenseTitle => 'Harcamaya bağlı';

  @override
  String get shoppingListSyncAmountAction => 'Harcama tutarını güncelle';

  @override
  String get shoppingListLinkedAmountUpdated => 'Harcama tutarı güncellendi';

  @override
  String get shoppingListUnlinkAction => 'Bağlantıyı kaldır';

  @override
  String get shoppingListLinkExistingAction => 'Mevcut harcamayı bağla';

  @override
  String get shoppingListNoExpensesToLink => 'Bu cüzdanda son harcama yok';

  @override
  String get shoppingListEmptyItemsTitle => 'Liste boş';

  @override
  String get shoppingListEmptyItemsSubtitle =>
      'Aşağıdan ürün ekleyin — fiyat isteğe bağlıdır.';

  @override
  String shoppingListCheckedSection(Object count) {
    return 'Alınanlar ($count)';
  }

  @override
  String get shoppingItemAddHint => 'Ürün ekle...';

  @override
  String get shoppingItemPriceHint => 'Fiyat';

  @override
  String get shoppingItemEditTitle => 'Ürünü düzenle';

  @override
  String get shoppingItemNameLabel => 'Ürün adı';

  @override
  String get shoppingItemNameRequired => 'Ürün adı girin';

  @override
  String get shoppingItemPriceLabel => 'Birim fiyat';

  @override
  String get shoppingListDuplicateAction => 'Çoğalt';

  @override
  String get shoppingListDuplicatedToast => 'Liste çoğaltıldı';

  @override
  String get shoppingListUncheckAllAction => 'Tüm işaretleri kaldır';

  @override
  String get shoppingListClearCheckedAction => 'Alınanları sil';

  @override
  String get shoppingListArchivedBanner => 'Arşivlenmiş liste — salt okunur';

  @override
  String get shoppingItemDeletedToast => 'Ürün silindi';

  @override
  String get shoppingItemInvalidNumber => 'Geçerli bir sayı girin';

  @override
  String get shoppingItemQuantityLabel => 'Adet';

  @override
  String shoppingItemLineTotal(Object amount) {
    return 'Toplam: $amount';
  }

  @override
  String get shoppingListLimitReachedText => 'Limite ulaşıldı';

  @override
  String get searchListsHint => 'Listelerde ara...';

  @override
  String get searchLoansHint => 'Kredilerde ara...';

  @override
  String get searchItemsHint => 'Ürünlerde ara...';

  @override
  String get searchNothingFound => 'Sonuç bulunamadı';

  @override
  String shoppingListCopyTitle(String title) {
    return '$title (kopya)';
  }

  @override
  String get shoppingListDeletedToast => 'Liste silindi';

  @override
  String get shoppingListCheckedClearedToast => 'İşaretli ürünler silindi';

  @override
  String get shoppingUnitPcs => 'ad';

  @override
  String get shoppingUnitKg => 'kg';

  @override
  String get shoppingUnitG => 'g';

  @override
  String get shoppingUnitL => 'L';

  @override
  String get shoppingUnitMl => 'ml';

  @override
  String get shoppingUnitPack => 'paket';

  @override
  String get shoppingItemEditPriceHint => 'Fiyatı düzenle';

  @override
  String get shoppingItemUnitLabel => 'Birim';

  @override
  String get shoppingListLinkSearchHint => 'Giderlerde ara...';

  @override
  String get shoppingItemReorderHint => 'Ürünü taşı';

  @override
  String get loansTitle => 'Krediler';

  @override
  String get loansEmptyTitle => 'Henüz kredi yok';

  @override
  String get loansEmptySubtitle =>
      'Konut kredisi, taşıt kredisi, kredi kartı ve kişisel borçları ödeme planlarıyla takip edin.';

  @override
  String get loansEmptyFiltered => 'Bu kategoride öğe yok';

  @override
  String get loansTotalDebt => 'Toplam borç';

  @override
  String loansActiveCount(int count) {
    return '$count aktif';
  }

  @override
  String get loanMonthlyPayment => 'Aylık taksit';

  @override
  String get loanOwedToMe => 'Alacağım';

  @override
  String get loanIOwe => 'Borcum';

  @override
  String loanUpcomingPayment(String name) {
    return 'Yaklaşan: $name';
  }

  @override
  String get loanDueToday => 'Ödeme bugün';

  @override
  String loanDueInDays(int days) {
    return '$days gün kaldı';
  }

  @override
  String get loanFilterAll => 'Tümü';

  @override
  String get loanFilterCredits => 'Krediler';

  @override
  String get loanFilterCreditCards => 'Kartlar';

  @override
  String get loanFilterDebts => 'Borçlar';

  @override
  String get loanFilterClosed => 'Kapalı';

  @override
  String get loanFormNewTitle => 'Yeni kredi';

  @override
  String get loanFormEditTitle => 'Krediyi düzenle';

  @override
  String get loanTypeAnnuity => 'Eşit taksitli';

  @override
  String get loanTypeDifferentiated => 'Azalan taksitli';

  @override
  String get loanTypeCreditCard => 'Kredi kartı';

  @override
  String get loanTypePersonalDebt => 'Kişisel borç';

  @override
  String get loanFieldName => 'Başlık';

  @override
  String get loanFieldLender => 'Banka / Alacaklı';

  @override
  String get loanFieldPerson => 'Kişi';

  @override
  String get loanFieldPrincipal => 'Kredi tutarı';

  @override
  String get loanFieldCreditLimit => 'Kredi limiti';

  @override
  String get loanFieldRemaining => 'Kalan borç';

  @override
  String get loanFieldRate => 'Yıllık faiz oranı';

  @override
  String get loanReviewTerm =>
      'İlk vade bilinmiyor. Sildikten sonra vadeyi bankanızdan doğrulayın.';

  @override
  String get loanFieldTermMonths => 'Vade (ay)';

  @override
  String get loanFieldPaymentDay => 'Ödeme günü';

  @override
  String get loanFieldGraceEnd => 'Ek süre bitişi';

  @override
  String get loanFieldGraceDays => 'Ek süre (gün)';

  @override
  String get loanFieldNotes => 'Notlar';

  @override
  String get loanValidationName => 'Bir başlık girin';

  @override
  String get loanValidationAmount => 'Geçerli bir tutar girin';

  @override
  String get loanCreateAction => 'Kredi ekle';

  @override
  String get loanPayAction => 'Öde';

  @override
  String get loanAvailableCredit => 'Kullanılabilir';

  @override
  String get loanClosedBadge => 'Kapalı';

  @override
  String get loanArchiveAction => 'Kapatıldı olarak işaretle';

  @override
  String get loanRestoreAction => 'Yeniden aç';

  @override
  String get loanPaidLabel => 'Ödenen';

  @override
  String get loanOverpaymentRemaining => 'Kalan faiz';

  @override
  String get loanNextPaymentDate => 'Sonraki ödeme';

  @override
  String get loanPaymentRegular => 'Düzenli';

  @override
  String get loanPaymentEarly => 'Erken';

  @override
  String get loanPrincipalPart => 'Anapara';

  @override
  String get loanInterestPart => 'Faiz';

  @override
  String get loanStrategyReduceTerm => 'Vadeyi kısalt';

  @override
  String get loanStrategyReducePayment => 'Taksiti düşür';

  @override
  String get loanSavedInterest => 'Tasarruf edilen faiz';

  @override
  String get loanMonthsSaved => 'Kazanılan ay';

  @override
  String get loanNewMonthlyPayment => 'Yeni aylık taksit';

  @override
  String get loanCreateTransaction => 'Cüzdan işlemi oluştur';

  @override
  String get loanScheduleTab => 'Plan';

  @override
  String get loanHistoryTab => 'Geçmiş';

  @override
  String get loanNoSchedule => 'Planlanmış ödeme yok';

  @override
  String get loanNoPayments => 'Henüz ödeme kaydedilmedi';

  @override
  String get loanSaveAction => 'Kaydet';

  @override
  String get loanEditAction => 'Düzenle';

  @override
  String get loanDeleteAction => 'Sil';

  @override
  String loanOverdueDays(int days) {
    return '$days gün gecikti';
  }

  @override
  String get loanNotFound => 'Kredi bulunamadı';

  @override
  String get loanFieldStartDate => 'Başlangıç tarihi';

  @override
  String get loanValidationRemainingExceedsPrincipal =>
      'Kalan tutar anaparayı aşamaz';

  @override
  String get loanValidationTerm => '1 ile 600 ay arasında bir süre girin';

  @override
  String get loanValidationRate => '%0 ile %999 arasında bir oran girin';

  @override
  String get loanPaymentExceedsBalance => 'Anapara ödemesi kalan borcu aşamaz';

  @override
  String get loanAddCard => 'Kart ekle';

  @override
  String get loanAddDebt => 'Borç ekle';

  @override
  String get loanDebtAmount => 'Borç tutarı';

  @override
  String get loanReceiveAction => 'Tahsil et';

  @override
  String get transferFullBalance => 'Tüm bakiye';

  @override
  String get loanPaymentDate => 'Ödeme tarihi';

  @override
  String loanWalletAmountHint(String amount) {
    return 'Cüzdan: $amount';
  }

  @override
  String get loanCategoryCredit => 'Kredi';

  @override
  String get loanSchemeAnnuityHint => 'Eşit aylık taksitler';

  @override
  String get loanSchemeDifferentiatedHint => 'Taksitler her ay azalır';

  @override
  String get loanSectionMain => 'Temel bilgiler';

  @override
  String get loanSectionTerms => 'Koşullar';

  @override
  String get loanSectionSchedule => 'Plan ve cüzdan';

  @override
  String get loanNotSet => 'Belirtilmedi';

  @override
  String loanPaymentDayValue(int day) {
    return '$day. gün';
  }

  @override
  String get loanTotalInterest => 'Toplam faiz';

  @override
  String get shoppingNoWallet => 'Cüzdan yok';

  @override
  String get loanFullPrincipal => 'Tüm anapara';

  @override
  String get loanBalanceAfterPayment => 'Ödeme sonrası bakiye';

  @override
  String get clearAmount => 'Tutarı temizle';

  @override
  String get shopProduce => 'Meyve ve sebze';

  @override
  String get shopDairy => 'Süt ürünleri';

  @override
  String get shopMeat => 'Et ve balık';

  @override
  String get shopDrinks => 'İçecekler';

  @override
  String get shopPantry => 'Kiler';

  @override
  String get shopHousehold => 'Ev';

  @override
  String get shopOther => 'Diğer';

  @override
  String get shopAdd => 'Ekle';

  @override
  String get shopMilk => 'Süt';

  @override
  String get shopBread => 'Ekmek';

  @override
  String get shopEggs => 'Yumurta';

  @override
  String get shopRice => 'Pirinç';

  @override
  String get shopPasta => 'Makarna';

  @override
  String get shopOil => 'Yağ';

  @override
  String get shopSoap => 'Sabun';

  @override
  String get shopDetergent => 'Deterjan';

  @override
  String get shopBags => 'Çöp torbası';

  @override
  String get shopWater => 'Su';

  @override
  String get shopSnacks => 'Atıştırmalık';

  @override
  String get shopWipes => 'Islak mendil';

  @override
  String get undoDeleted => 'Silindi';

  @override
  String get undoArchived => 'Arşivlendi';

  @override
  String get undoRestored => 'Geri yüklendi';

  @override
  String get shopBulk => 'Birden çok ürün ekle';

  @override
  String get shopLiteral => 'Adları koru';

  @override
  String get shopMerge => 'Miktarı artır';

  @override
  String get shopMissing => 'Fiyatsız';

  @override
  String get shopPlan => 'Plan';

  @override
  String get shopForecast => 'Plandan fark';

  @override
  String get shopActual => 'Gerçek birim fiyat';

  @override
  String get shopMode => 'Alışveriş modu';

  @override
  String get shopFinish => 'Alışverişi bitir';

  @override
  String get shopMove => 'Kalanları yeni listeye taşı';

  @override
  String get shopTemplate => 'Şablon';

  @override
  String get shopRefresh => 'Fiyatları güncelle';

  @override
  String get shopHistory => 'Fiyat geçmişi';

  @override
  String get shopPin => 'Favori';

  @override
  String get shopClear => 'Önerileri ve favorileri temizle';

  @override
  String get shopBarcode => 'Barkod';

  @override
  String get shopReceipt => 'Fiş';

  @override
  String get shopScanError => 'Fotoğraf okunamadı';

  @override
  String get shopManual => 'Elle';

  @override
  String get shopRecent => 'Son';

  @override
  String get shopFrequent => 'Sık';

  @override
  String get periodLastYear => 'Geçen yıl';

  @override
  String get profileCurrencyAndRates => 'Para birimi ve kurlar';

  @override
  String get profileSecurity => 'Güvenlik';

  @override
  String get shopCamera => 'Kamera';

  @override
  String get shopGallery => 'Dosya';

  @override
  String get planFree => 'Bu ay kullanılabilir';

  @override
  String get planDaily => 'Günlük';

  @override
  String get planGoals => 'Birikim hedefleri';

  @override
  String get planTarget => 'Hedef tutar';

  @override
  String get planDeposit => 'Ayır';

  @override
  String get planRelease => 'Serbest bırak';

  @override
  String get planDue => 'Hedef tarih';

  @override
  String get planNote =>
      'Gelecek gelirler hariç bu cüzdan için tahmin. Düzenli giderleri ve aynı para birimindeki kredileri tekrarlar için kontrol edin.';

  @override
  String get planRemove => 'Hedef silinsin ve birikim serbest bırakılsın mı?';

  @override
  String get planPin => 'Şablonu sabitle';

  @override
  String get planUnpin => 'Sabitlemeyi kaldır';

  @override
  String get planChange => 'Önceki döneme göre değişim';

  @override
  String get planLargest => 'En büyük değişim';

  @override
  String get planLeft => 'Kalan';

  @override
  String get uxMore => 'Diğer';

  @override
  String get uxNav => 'Alt çubuk';

  @override
  String get uxHow => 'Nasıl hesaplanır?';

  @override
  String get uxShort => 'Eksik';

  @override
  String get uxOver => 'Limit aşımı';

  @override
  String get uxCreate => 'Hedef oluştur';

  @override
  String get uxLimit => 'Kullanılabilir tutar';

  @override
  String get uxExtra => 'Mevcut tutarı aşıyor. Devam edilsin mi?';

  @override
  String get uxAgain => 'Kaydet ve ekle';

  @override
  String get uxDraft => 'Taslak geri yüklensin mi?';

  @override
  String get uxOpening => 'Başlangıç bakiyesi';

  @override
  String get uxSkip => 'Atla';

  @override
  String get uxBackup => 'Son yedek';

  @override
  String get uxLargest => 'En büyük gider';

  @override
  String get uxHint =>
      'Kısayollar için + simgesine basılı tutun. Tekrarlamak için sağa kaydırın.';

  @override
  String get uxAfter => 'Alışveriş sonrası';

  @override
  String get uxTrack => 'Neyi izlemek istiyorsunuz?';

  @override
  String get uxFail => 'Kaydedilemedi. Tekrar deneyin.';

  @override
  String get uxFinish => 'Hedefe ulaşıldı!';

  @override
  String get uxNew => 'Bu dönemde yeni';

  @override
  String get uxGoalsEmpty =>
      'Bir hedef oluşturup para ayırın. Cüzdan bakiyesi değişmez.';

  @override
  String get uxChart => 'Grafiği değiştir';

  @override
  String get uxSaved => 'İşlem kaydedildi';

  @override
  String get uxRise => 'Harcama artışı';

  @override
  String get uxFall => 'Harcama düşüşü';

  @override
  String get uxNoBackup => 'Henüz yedek yok';

  @override
  String get walletCurrencyLocked =>
      'Bu cüzdanda veriler var. Farklı para birimi için yeni cüzdan oluşturup para aktarın.';

  @override
  String get monthPlanTitle => 'Aylık plan';

  @override
  String get missedTransactions => 'Atlanan işlemler';

  @override
  String get hideKeypad => 'Klavyeyi gizle';
}
