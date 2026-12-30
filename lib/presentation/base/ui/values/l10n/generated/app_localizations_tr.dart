// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get monthJanuary => 'Ocak';

  @override
  String get monthFebruary => 'Şubat';

  @override
  String get monthMarch => 'Mart';

  @override
  String get monthApril => 'Nisan';

  @override
  String get monthMay => 'Mayıs';

  @override
  String get monthJune => 'Haziran';

  @override
  String get monthJuly => 'Temmuz';

  @override
  String get monthAugust => 'Ağustos';

  @override
  String get monthSeptember => 'Eylül';

  @override
  String get monthOctober => 'Ekim';

  @override
  String get monthNovember => 'Kasım';

  @override
  String get monthDecember => 'Aralık';

  @override
  String get weekdayMonday => 'Pazartesi';

  @override
  String get weekdayTuesday => 'Salı';

  @override
  String get weekdayWednesday => 'Çarşamba';

  @override
  String get weekdayThursday => 'Perşembe';

  @override
  String get weekdayFriday => 'Cuma';

  @override
  String get weekdaySaturday => 'Cumartesi';

  @override
  String get weekdaySunday => 'Pazar';

  @override
  String get prayerFajr => 'İmsak';

  @override
  String get prayerSunrise => 'Güneş';

  @override
  String get prayerDhuhr => 'Öğle';

  @override
  String get prayerAsr => 'İkindi';

  @override
  String get prayerMaghrib => 'Akşam';

  @override
  String get prayerIsha => 'Yatsı';

  @override
  String get fajrPrayer => 'Farza Duruş';

  @override
  String get fridayPrayer => 'Cuma';

  @override
  String untilPrayer(String prayer) {
    return '$prayer VAKTİNE';
  }

  @override
  String prayerStarted(String prayer) {
    return '$prayer VAKTİ GİRDİ';
  }

  @override
  String timeToNext(String prayer, int hours, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours sa ',
      zero: '',
    );
    return '$prayer vaktine $_temp0$minutes dk';
  }

  @override
  String get source =>
      'Kaynak: T.C. Diyanet İşleri Başkanlığı  ·  Kur\'an metni: tanzil.net  ·  Konumlar: GeoNames  ·  Gizlilik: prayer-times-tv.vercel.app/privacy';

  @override
  String get syncing => 'Vakitler güncelleniyor…';

  @override
  String get calculatedConnectWifi =>
      'Hesaplanmış vakitler · Diyanet vakitleri için Wi-Fi bağlayın';

  @override
  String dataEndsConnectWifi(int days) {
    return 'Vakit verisi $days gün sonra bitiyor · Wi-Fi bağlayın';
  }

  @override
  String get clockWrong =>
      'Televizyonun saati yanlış görünüyor. Menü → Tarih ve saat ayarları';

  @override
  String get verseOfDay => 'Günün Ayeti';

  @override
  String get hadithOfDay => 'Günün Hadisi';

  @override
  String get prayerOfDay => 'Günün Duası';

  @override
  String get settings => 'Ayarlar';

  @override
  String get noOfficialData =>
      'Diyanet verisi yok, hesaplanan vakitler kullanılıyor.';

  @override
  String officialDataUntil(String date) {
    return 'Diyanet verisi $date tarihine kadar kayıtlı. Sonrası için vakitler hesaplanır.';
  }

  @override
  String get downloading => 'İndiriliyor…';

  @override
  String get downloadingFromDiyanet => 'Diyanet\'ten indiriliyor…';

  @override
  String daysSaved(int days) {
    return '$days günlük vakit kaydedildi.';
  }

  @override
  String get alreadyUpToDate =>
      'Kayıtlı vakitler güncel. Diyanet yeni yılı henüz yayınlamadı.';

  @override
  String get downloadFailed =>
      'İndirilemedi: internet bağlantısını kontrol edin.';

  @override
  String get updateNow => 'Vakitleri şimdi güncelle (internet gerekir)';

  @override
  String screenDesign(String name) {
    return 'Ekran tasarımı: $name';
  }

  @override
  String get designClassic => 'Klasik';

  @override
  String get designBalanced => 'Vakitler ve ayet';

  @override
  String get designVerse => 'Ayet ve hadis';

  @override
  String get designClock => 'Büyük saat';

  @override
  String get designMihrab => 'Mihrap';

  @override
  String get designTimeline => 'Gün çizelgesi';

  @override
  String get designSimple => 'Sade ve dua';

  @override
  String colorTheme(String name) {
    return 'Renk teması: $name';
  }

  @override
  String get colorsNavyGold => 'Lacivert ve altın';

  @override
  String get colorsEmerald => 'Zümrüt';

  @override
  String get colorsIznik => 'İznik turkuazı';

  @override
  String get colorsSilver => 'Gümüş';

  @override
  String get colorsRose => 'Gül kurusu';

  @override
  String get colorsEarth => 'Toprak';

  @override
  String font(String name) {
    return 'Yazı tipi: $name';
  }

  @override
  String get fontStandard => 'Standart';

  @override
  String get fontSerif => 'Serif (klasik)';

  @override
  String get fontRounded => 'Yuvarlak';

  @override
  String screenMargin(String name) {
    return 'Kenar boşluğu: $name';
  }

  @override
  String get marginNone => 'Yok';

  @override
  String get marginSmall => 'Az';

  @override
  String get marginMedium => 'Orta';

  @override
  String get marginLarge => 'Çok';

  @override
  String fajrRule(String rule) {
    return 'Farza duruş: $rule';
  }

  @override
  String fajrRuleAuto(String rule) {
    return 'Otomatik · $rule';
  }

  @override
  String get fajrRuleAfterImsak => 'Kış (imsak + 30 dk)';

  @override
  String get fajrRuleBeforeSunrise => 'Yaz (güneş − 30 dk)';

  @override
  String appVersion(String version) {
    return 'Sürüm $version';
  }

  @override
  String get checkAppUpdate => 'Uygulama güncellemesini denetle';

  @override
  String get checkingAppUpdate => 'Yeni sürüm denetleniyor…';

  @override
  String get appUpToDate => 'Uygulama güncel.';

  @override
  String appUpdateInstalling(String version) {
    return 'Yeni sürüm $version yükleniyor… Ekran birkaç saniye kapanıp açılacak.';
  }

  @override
  String appUpdateNeedsPermission(String version, String why) {
    return 'Yeni sürüm $version var. Önce \"Güncelleme iznini ver\" ile izin verin, sonra \"Uygulama güncellemesini denetle\". İzin açık görünüyorsa TV\'yi kapatıp açın. (kod: $why)';
  }

  @override
  String appUpdateBlocked(String version, String why) {
    return 'Yeni sürüm $version var, ama bu TV uygulamaların kendini güncellemesine izin vermiyor. Yeni sürümü USB ile yükleyin. (kod: $why)';
  }

  @override
  String get appUpdateFailed =>
      'Güncelleme denetlenemedi: internet bağlantısını kontrol edin.';

  @override
  String appUpdateCheckFailed(String reason) {
    return 'Güncelleme denetlenemedi, internet var; sunucu ya da mağaza yanıt vermedi ($reason). Biraz sonra tekrar deneyin.';
  }

  @override
  String get appUpdateNotConfigured =>
      'Uzaktan güncelleme adresi bu sürümde ayarlı değil.';

  @override
  String get grantInstall => 'Güncelleme iznini ver';

  @override
  String get updatePermissionNotice =>
      'Yeni sürüm var · yükleme izni için OK → Menü';

  @override
  String get updateInstallingNotice => 'Yeni sürüm yükleniyor…';

  @override
  String appUpdateInStore(String version, String store) {
    return 'Yeni sürüm $version $store üzerinde hazır. Yüklemek için \"Güncelle\" satırını seçin.';
  }

  @override
  String get storeNotOpened =>
      'Mağaza açılamadı. Uygulamayı mağazanın kendi uygulamasından güncelleyin.';

  @override
  String updateFromStore(String version, String store) {
    return 'Güncelle: sürüm $version ($store)';
  }

  @override
  String updateInStoreNotice(String version) {
    return 'Yeni sürüm $version · Ayarlar → Güncelle';
  }

  @override
  String get storeGooglePlay => 'Google Play';

  @override
  String get storeAppStore => 'App Store';

  @override
  String autoStart(String state) {
    return 'TV açılınca otomatik aç: $state';
  }

  @override
  String get grantAutoStart => 'Otomatik açılma iznini ver';

  @override
  String keepScreenOn(String state) {
    return 'Ekran açık kalsın: $state';
  }

  @override
  String get restScreenOff => 'Dinlenirken ekran kapansın: izin verin';

  @override
  String tvSleepTimer(int minutes) {
    return 'TV kendini $minutes dk sonra kapatıyor · TV ayarlarından kapatın';
  }

  @override
  String get otherApps => 'Diğer uygulamalar (TV ana ekranı)';

  @override
  String get dateSettings => 'Tarih ve saat ayarları';

  @override
  String get tvSettings => 'TV ayarları';

  @override
  String homeMode(String state) {
    return 'Ana ekran modu (yedek yöntem): $state';
  }

  @override
  String get on => 'Açık';

  @override
  String get off => 'Kapalı';

  @override
  String get close => 'Kapat';

  @override
  String fullScreen(String state) {
    return 'Tam ekran: $state';
  }

  @override
  String location(String place) {
    return 'Konum: $place';
  }

  @override
  String get chooseCountry => 'Konum: ülke seçin';

  @override
  String get otherCountriesHint => 'Başka bir ülke: listenin en başında.';

  @override
  String get otherCountries => 'Diğer ülkeler…';

  @override
  String chooseCity(String area) {
    return '$area: şehir seçin';
  }

  @override
  String chooseLetter(String area) {
    return '$area: ilk harfi seçin';
  }

  @override
  String get chooseProvince => 'Konum: il seçin';

  @override
  String chooseDistrict(String province) {
    return '$province: ilçe seçin';
  }

  @override
  String get loadingList => 'Liste yükleniyor…';

  @override
  String get pickerHint =>
      'Yön tuşlarıyla seçin, OK ile onaylayın, Geri ile dönün.';

  @override
  String placeDownloading(String place) {
    return '$place vakitleri Diyanet\'ten indiriliyor…';
  }

  @override
  String placeChanged(String place) {
    return 'Konum değişti: $place';
  }

  @override
  String placeNeedsInternet(String place) {
    return 'Konum değişmedi: $place vakitlerini indirmek için internet gerekli.';
  }

  @override
  String get homeChooser => 'Ana ekran';

  @override
  String get watchChannel => 'Otomatik açılma';

  @override
  String get watchNotice => 'TV açıldığında vakit ekranı açılır';

  @override
  String get screenOffExplain =>
      'Gece dinlenmesinde ekranın kapanmasını sağlar; böylece TV bütün gece açık ve sıcak kalmaz. Ekran sabah namazından önce kendiliğinden açılır, kumandadaki herhangi bir tuş da hemen açar.';

  @override
  String get designQuranSide => 'Kur\'an · vakitler yanda';

  @override
  String get designQuranBand => 'Kur\'an · vakitler altta';

  @override
  String language(String name) {
    return 'Dil: $name';
  }

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String quranMealSize(int percent) {
    return 'Meal yazı boyutu: %$percent';
  }

  @override
  String quranArabicSize(int percent) {
    return 'Arapça yazı boyutu: %$percent';
  }

  @override
  String quranReciter(String name) {
    return 'Kur\'an okuyan: $name';
  }

  @override
  String quranReading(String what) {
    return 'Okunacak: $what';
  }

  @override
  String quranWhole(String surah) {
    return 'Tüm Kur\'an ($surah suresinden)';
  }

  @override
  String get quranChoose => 'Okunacak bölümü seçin';

  @override
  String get quranPassages => 'Seçili bölümler';

  @override
  String quranNoPassages(String reciter) {
    return '$reciter için kayıtlı aşır yok. Tüm Kur\'an\'dan seçin.';
  }

  @override
  String get quranSurahs => 'Tüm Kur\'an · başlanacak sure';

  @override
  String get quranNoAudio =>
      'Bu bölümün sesi yok: Wi-Fi\'ye bağlanın ya da sesi indirin (OK → Sesler)';

  @override
  String get quranCredit =>
      'Meal: Diyanet İşleri · Kur\'an metni ve kelime zamanlaması: quran.com';

  @override
  String get quranStarting => 'Kur\'an açılıyor…';

  @override
  String get quranTapForSound =>
      'Sesi başlatmak için OK tuşuna basın ya da ekrana dokunun';

  @override
  String get quranPause => 'Kur\'an: duraklat (▲)';

  @override
  String get quranResume => 'Kur\'an: devam et (▲)';

  @override
  String get quranRestart => 'Bölümü baştan oku';

  @override
  String get quranPaused => 'Başlatmak için ▲ ya da ▶';

  @override
  String get quranMenuTitle => 'Kur\'an';

  @override
  String get openSettings => 'Ayarlar…';

  @override
  String get barPreviousDesign => 'Önceki ekran tasarımı';

  @override
  String get barNextDesign => 'Sonraki ekran tasarımı';

  @override
  String get barPreviousAyah => 'Önceki ayet';

  @override
  String get barNextAyah => 'Sonraki ayet';

  @override
  String get barVolumeDown => 'Sesi azalt';

  @override
  String get barVolumeUp => 'Sesi artır';

  @override
  String get barShowControls => 'Kontrolleri göster';

  @override
  String get modeToQuran => 'Kur\'an moduna geç';

  @override
  String get modeToTimes => 'Vakitler moduna dön';

  @override
  String get hintToQuran => 'OK → Kur\'an';

  @override
  String get hintToTimes => 'OK → Vakitler';

  @override
  String get barModeQuran => 'Kur\'an';

  @override
  String get barModeTimes => 'Vakitler';

  @override
  String get quranVoices => 'Sesler (indir / sil)';

  @override
  String get quranVoicesTitle => 'Sesler';

  @override
  String voiceInApp(Object name) {
    return '$name · uygulamanın içinde';
  }

  @override
  String voiceChoose(Object name) {
    return '$name · bunu dinle';
  }

  @override
  String voiceDownload(Object name, Object size) {
    return '$name · indir ($size)';
  }

  @override
  String voiceDownloadUnknown(Object name) {
    return '$name · indir';
  }

  @override
  String voiceDownloading(Object name, Object done, Object total) {
    return '$name · indiriliyor $done/$total · durdur';
  }

  @override
  String voiceDownloaded(Object name, Object size) {
    return '$name · indirildi ($size) · sil';
  }

  @override
  String voicePartial(Object name, Object done, Object total) {
    return '$name · $done/$total indirildi · devam et';
  }

  @override
  String voiceConfirmDelete(Object name) {
    return '$name · silinsin mi? Evet için OK';
  }

  @override
  String voiceError(Object name) {
    return '$name · indirilemedi (internet?) · tekrar dene';
  }

  @override
  String voiceNotice(Object name, Object done, Object total) {
    return 'Ses indiriliyor · $name $done/$total';
  }

  @override
  String voicesHint(Object name) {
    return 'Seçili ses: $name. İndirilen sesler internetsiz çalar; silmek yer açar.';
  }

  @override
  String get back => 'Geri';

  @override
  String quranOfferDownload(Object size) {
    return 'Tüm Kur\'an\'ı internetsiz dinlemek için sesi indirin $size · OK → Sesler';
  }

  @override
  String quranChooseAyah(Object surah) {
    return '$surah: hangi ayetten başlasın?';
  }

  @override
  String get quranAyahs => 'Ayetler';

  @override
  String get quranLoading => 'Ses yükleniyor…';

  @override
  String voiceOnline(Object name) {
    return '$name · internetten çalar';
  }

  @override
  String get quranReadersTitle => 'Kur\'an okuyan';

  @override
  String get useMyLocation => 'Konumumu kullan';

  @override
  String get locating => 'Konumunuz bulunuyor…';

  @override
  String locationSame(String place) {
    return 'Konumunuza en yakın ilçe zaten seçili: $place';
  }

  @override
  String get locationDenied =>
      'Konum izni verilmedi. İl ve ilçeyi menüden seçebilirsiniz.';

  @override
  String get locationOff =>
      'Konum kapalı. Telefonun ayarlarından açın ya da ilçeyi menüden seçin.';

  @override
  String get locationFailed =>
      'Konum alınamadı. İl ve ilçeyi menüden seçebilirsiniz.';

  @override
  String get locationOutside =>
      'Konumunuza yakın bir Diyanet yerleşimi yok. Şehri menüden seçin.';

  @override
  String get updatePermissionNoticeTouch =>
      'Yeni sürüm var · yükleme izni için Ayarlar';

  @override
  String get quranNoAudioTouch =>
      'Bu bölümün sesi yok: internete bağlanın ya da sesi indirin (Kur\'an menüsü → Sesler)';

  @override
  String get quranTapForSoundTouch => 'Sesi başlatmak için ekrana dokunun';

  @override
  String get quranPauseTouch => 'Kur\'an: duraklat';

  @override
  String get quranResumeTouch => 'Kur\'an: devam et';

  @override
  String get quranPausedTouch => 'Başlatmak için ▶ düğmesine dokunun';

  @override
  String get modeToQuranTouch => 'Kur\'an moduna geç';

  @override
  String voiceConfirmDeleteTouch(String name) {
    return '$name · silinsin mi? Evet için yeniden dokunun';
  }

  @override
  String quranOfferDownloadTouch(String size) {
    return 'Tüm Kur\'an\'ı internetsiz dinlemek için sesi indirin $size · Kur\'an menüsü → Sesler';
  }

  @override
  String background(String name) {
    return 'Arka plan: $name';
  }

  @override
  String get backgroundSky => 'Gökyüzü (varsayılan)';

  @override
  String get backgroundPhoto => 'Fotoğraf';

  @override
  String get backgroundsTitle => 'Arka plan';

  @override
  String get backgroundDefault => 'Varsayılan';

  @override
  String get backgroundMosques => 'Camiler';

  @override
  String get backgroundInteriors => 'Cami içleri';

  @override
  String get backgroundNature => 'Doğa';

  @override
  String get backgroundHaram => 'Mekke ve Medine';

  @override
  String get backgroundOther => 'Diğer';

  @override
  String get backgroundManage => 'İndirilenler';

  @override
  String get backgroundsClear => 'İndirilen arka planları sil';

  @override
  String get backgroundsLoading =>
      'Fotoğraf listesi alınıyor… (internet gerekir)';

  @override
  String backgroundDownloading(String name) {
    return '$name indiriliyor…';
  }

  @override
  String backgroundFailed(String name) {
    return '$name indirilemedi: internet bağlantısını kontrol edin.';
  }

  @override
  String get backgroundsCleared => 'İndirilen arka planlar silindi.';

  @override
  String get backgroundsUpdate => 'Fotoğrafları güncelle';

  @override
  String backgroundsDownloading(int done, int total) {
    return 'Fotoğraflar indiriliyor: $done / $total';
  }

  @override
  String backgroundsReady(int total) {
    return '$total fotoğrafın hepsi bu cihazda; internetsiz de açılır.';
  }

  @override
  String backgroundsPartly(int done, int total) {
    return '$done / $total fotoğraf bu cihazda. Kalanlar için internete bağlanıp \"Fotoğrafları güncelle\" seçin.';
  }

  @override
  String quranVolume(int percent) {
    return 'Ses düzeyi: %$percent';
  }

  @override
  String get quranStartOnTv => 'Kur\'an\'ı başlat (Kur\'an ekranı)';

  @override
  String get quranStopOnTv => 'Kur\'an\'ı durdur (vakitlere dön)';

  @override
  String quranSpeed(String speed) {
    return 'Okuma hızı: $speed';
  }

  @override
  String get speedHalf => '0,5×';

  @override
  String get speedSlow => '0,75×';

  @override
  String get speedNormal => '1×';

  @override
  String get speedBrisk => '1,25×';

  @override
  String get speedFast => '1,5×';

  @override
  String get speedTwice => '2×';

  @override
  String quranRepeat(String mode) {
    return 'Tekrar: $mode';
  }

  @override
  String get repeatOff => 'Yok, okuma sonunda durur';

  @override
  String get repeatAyah => 'Her ayet, sonra sonraki';

  @override
  String repeatRange(int from, int to) {
    return 'Ayet aralığı ($from–$to. ayetler)';
  }

  @override
  String get repeatAll => 'Tamamı, bitince baştan';

  @override
  String quranRepeatTimes(String times) {
    return 'Kaç kez: $times';
  }

  @override
  String get repeatEndless => 'Sürekli';

  @override
  String repeatTimesValue(int count) {
    return '$count kez';
  }

  @override
  String quranRepeatGap(String gap) {
    return 'Tekrar öncesi sessizlik: $gap';
  }

  @override
  String get repeatGapNone => 'Yok';

  @override
  String repeatGapValue(int seconds) {
    return '$seconds sn';
  }

  @override
  String quranRangeEnd(int ayah) {
    return 'Aralık sonu: $ayah. ayet';
  }

  @override
  String get quranRangeHere => 'Aralığı okunan ayetten başlat';

  @override
  String get designAnnouncement => 'Duyuru';

  @override
  String get announcementMenu => 'Duyuru yaz…';

  @override
  String get announcementHint =>
      'Cemaate göstermek istediğiniz duyuruyu yazın…';

  @override
  String get announcementSave => 'Kaydet ve ekranda göster';

  @override
  String get announcementRemove => 'Duyuruyu kaldır';

  @override
  String get announcementPhoneNote =>
      'Eşleştirdiğiniz telefonlardan da yazılabilir: Menü › Ayarlar › Telefonlar.';

  @override
  String get announcementNone => 'Henüz duyuru yok · Menü › Duyuru';

  @override
  String announcementLimit(int lines, int chars) {
    return 'En çok $lines satır, $chars karakter.';
  }

  @override
  String get phonesMenu => 'Telefonlar…';

  @override
  String get phonesTitle => 'Telefondan yönetim';

  @override
  String get phonesStep1 => '1. Telefona Namaz Vakti uygulamasını kurun.';

  @override
  String get phonesStep2 =>
      '2. Telefondaki uygulamada TV\'yi yönet… › «TV\'nin kodunu okut»u seçin ve kamerayı bu koda tutun.';

  @override
  String get phonesStep3 =>
      '3. Telefondaki kod buradakiyle aynıysa Kabul et\'i seçin; değilse Reddet.';

  @override
  String get phonesSecure =>
      'Bağlantı uçtan uca şifrelidir: ayarları yalnızca kabul ettiğiniz telefonlar değiştirebilir, aradaki sunucu bile okuyamaz.';

  @override
  String phonesExpires(int minutes) {
    return 'Bu kod $minutes dakika geçerli.';
  }

  @override
  String get phonesExpired => 'Kodun süresi doldu.';

  @override
  String get phonesOffline =>
      'Eşleştirmek için TV\'nin internete bağlı olması gerekir.';

  @override
  String get phonesNewCode => 'Yeni kod göster';

  @override
  String get phonesWaiting => 'Kabul bekleyen telefonlar';

  @override
  String get phonesPaired => 'Eşleşmiş telefonlar';

  @override
  String get phonesNone => 'Henüz eşleşmiş telefon yok.';

  @override
  String phoneCode(String code) {
    return 'Telefon · kod $code';
  }

  @override
  String get phoneAccept => 'Kabul et';

  @override
  String get phoneDecline => 'Reddet';

  @override
  String get phoneRemove => 'Kaldır';

  @override
  String get tvsMenu => 'TV\'yi yönet…';

  @override
  String get tvsTitle => 'Yönettiğiniz TV\'ler';

  @override
  String get tvsNone => 'Henüz TV eklenmedi.';

  @override
  String get tvsHowTo =>
      'TV\'de Menü › Ayarlar › Telefonlar\'ı açın, gösterilen kodu aşağıdaki «TV\'nin kodunu okut» düğmesiyle okutun. Yalnızca kendi TV\'nizde gördüğünüz kodu okutun.';

  @override
  String get tvsPaste => 'Ya da TV\'nin kodunu buraya yapıştırın';

  @override
  String get tvsAdd => 'Ekle';

  @override
  String get tvsBadLink => 'Bu bir TV kodu değil.';

  @override
  String get tvsOffline => 'İnternete bağlanılamadı; tekrar deneyin.';

  @override
  String get tvsScan => 'TV\'nin kodunu okut';

  @override
  String get tvsNoCamera =>
      'Kamera açılamadı. Uygulamaya kamera izni verin ya da birkaç saniye bekleyip tekrar deneyin; TV\'nin kodunu yapıştırabilirsiniz de.';

  @override
  String tvsSent(String code) {
    return 'İstek gönderildi. TV\'de kod $code görününce Kabul et\'i seçin.';
  }

  @override
  String tvWaiting(String code) {
    return 'TV\'de kabul bekliyor · kod $code';
  }

  @override
  String get tvLinked => 'Bağlı';

  @override
  String get tvRemoved => 'Bu TV telefonu kaldırdı.';

  @override
  String get tvForget => 'Listeden sil';

  @override
  String get tvRefresh => 'Yenile';

  @override
  String get tvUnnamed => 'TV';

  @override
  String get tvName => 'Ad ver';

  @override
  String get tvNameHint => 'Örn. Cami alt kat';

  @override
  String get tvNameSave => 'Kaydet';

  @override
  String get tvBusy => 'Gönderildi · TV\'nin göstermesi bekleniyor…';

  @override
  String get tvSendFailed =>
      'Gönderilemedi; internet bağlantısını kontrol edin.';

  @override
  String get tvNeverHeard =>
      'TV henüz bilgi göndermedi; biraz sonra Yenile\'yi seçin.';

  @override
  String get tvForgetSure => 'Silmek için tekrar dokunun';

  @override
  String get manageGeneral => 'Genel';

  @override
  String get manageLook => 'Görünüm';

  @override
  String get managePrayer => 'Vakitler ve konum';

  @override
  String get manageQuran => 'Kur\'an ve ses';

  @override
  String get manageDone => 'TV\'de uygulandı.';

  @override
  String quranScreen(String name) {
    return 'Kur\'an ekranı: $name';
  }

  @override
  String get designAyah => 'Günün ayeti';

  @override
  String get designHadith => 'Günün hadisi';

  @override
  String slideshowMenu(String state) {
    return 'Slayt gösterisi: $state';
  }

  @override
  String get slideshowTitle => 'Slayt gösterisi';

  @override
  String get slideshowOffNote =>
      'Kapalıyken TV seçtiğiniz tek ekranı gösterir.';

  @override
  String get slideshowOnNote =>
      'Açıkken TV aşağıdaki ekranları sırayla gösterir.';

  @override
  String get slideshowScreens => 'Eklenecek ekranlar';

  @override
  String get slideshowOrder => 'Sıra';

  @override
  String slideshowRound(String time) {
    return 'Bir tur: $time';
  }

  @override
  String get slideshowEmpty =>
      'Henüz slayt yok. Eklenecek ekranlardan birini seçin.';

  @override
  String slideshowSeconds(int seconds) {
    return '$seconds sn';
  }

  @override
  String get slideshowDuration => 'Süre';

  @override
  String get slideshowUp => 'Yukarı taşı';

  @override
  String get slideshowDown => 'Aşağı taşı';

  @override
  String get slideshowRemove => 'Çıkar';

  @override
  String get slideshowSave => 'Kaydet ve uygula';

  @override
  String slideshowFull(int count) {
    return 'En çok $count slayt eklenebilir.';
  }

  @override
  String get slideshowSelected => 'Seçili slayt';

  @override
  String get slideshowPick => 'Düzenlemek için sıradan bir slayt seçin.';

  @override
  String get slideshowNeedsText => 'Duyuru yazılınca gösterilir.';

  @override
  String slideshowRow(int number, String screen, String time) {
    return '$number. $screen · $time';
  }

  @override
  String slideshowMarked(String label) {
    return '✓ $label';
  }

  @override
  String slideshowMinutes(int minutes, int seconds) {
    return '$minutes dk $seconds sn';
  }

  @override
  String slideshowMinutesOnly(int minutes) {
    return '$minutes dk';
  }

  @override
  String nightRest(String state) {
    return 'Gece dinlenmesi: $state';
  }

  @override
  String nightRestScreen(String time) {
    return 'Dinlenme · ekran $time\'de kendiliğinden açılır.\nŞimdi açmak için kumandada bir tuşa basın.';
  }

  @override
  String get screenNightRest => 'Açık, gece dinlenir';

  @override
  String get screenBothRest => 'Açık, gece ve kuşlukta dinlenir';

  @override
  String get screenMorningRest => 'Açık, kuşlukta dinlenir';

  @override
  String morningRest(String state) {
    return 'Kuşluk dinlenmesi: $state';
  }

  @override
  String get tvHeard => 'TV\'nin son durumu alındı.';

  @override
  String get tvNotHeard =>
      'TV\'ye ulaşılamadı; internet bağlantısını kontrol edin.';

  @override
  String get tvAsking => 'TV\'ye soruluyor…';

  @override
  String get tvOnline => '● Çevrimiçi';

  @override
  String get tvOffline => '○ Çevrimdışı';

  @override
  String tvOfflineSince(String time) {
    return '○ Çevrimdışı · son görülme: $time';
  }

  @override
  String get tvOfflineWhy =>
      'TV kapalı ya da dinleniyor, TV\'de başka bir uygulama açık ya da internet yok. Gönderdikleriniz TV geri gelince uygulanır.';

  @override
  String get tvChecking => 'Çevrimiçi mi diye bakılıyor…';

  @override
  String get tvNotChecked => 'Çevrimiçi olup olmadığına bakılamadı.';

  @override
  String get designWeather => 'Hava durumu';

  @override
  String get slideshowNeedsForecast =>
      'İnternet gerekir; güncel hava tahmini yokken atlanır.';

  @override
  String get weatherNone =>
      'TV internete bağlanınca hava tahmini burada görünür.';

  @override
  String get weatherToday => 'Bugün';

  @override
  String weatherHigh(int degrees) {
    return 'En yüksek $degrees°';
  }

  @override
  String weatherLow(int degrees) {
    return 'En düşük $degrees°';
  }

  @override
  String weatherRain(int percent) {
    return 'Yağış ihtimali %$percent';
  }

  @override
  String weatherRainShort(int percent) {
    return '%$percent';
  }

  @override
  String get weatherSource => 'Hava durumu verileri: Open-Meteo.com';

  @override
  String get skyClear => 'Açık';

  @override
  String get skyPartly => 'Parçalı bulutlu';

  @override
  String get skyCloudy => 'Bulutlu';

  @override
  String get skyFog => 'Sisli';

  @override
  String get skyDrizzle => 'Çisenti';

  @override
  String get skyRain => 'Yağmurlu';

  @override
  String get skySnow => 'Karlı';

  @override
  String get skyStorm => 'Gök gürültülü';
}
