import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @monthJanuary.
  ///
  /// In tr, this message translates to:
  /// **'Ocak'**
  String get monthJanuary;

  /// No description provided for @monthFebruary.
  ///
  /// In tr, this message translates to:
  /// **'Şubat'**
  String get monthFebruary;

  /// No description provided for @monthMarch.
  ///
  /// In tr, this message translates to:
  /// **'Mart'**
  String get monthMarch;

  /// No description provided for @monthApril.
  ///
  /// In tr, this message translates to:
  /// **'Nisan'**
  String get monthApril;

  /// No description provided for @monthMay.
  ///
  /// In tr, this message translates to:
  /// **'Mayıs'**
  String get monthMay;

  /// No description provided for @monthJune.
  ///
  /// In tr, this message translates to:
  /// **'Haziran'**
  String get monthJune;

  /// No description provided for @monthJuly.
  ///
  /// In tr, this message translates to:
  /// **'Temmuz'**
  String get monthJuly;

  /// No description provided for @monthAugust.
  ///
  /// In tr, this message translates to:
  /// **'Ağustos'**
  String get monthAugust;

  /// No description provided for @monthSeptember.
  ///
  /// In tr, this message translates to:
  /// **'Eylül'**
  String get monthSeptember;

  /// No description provided for @monthOctober.
  ///
  /// In tr, this message translates to:
  /// **'Ekim'**
  String get monthOctober;

  /// No description provided for @monthNovember.
  ///
  /// In tr, this message translates to:
  /// **'Kasım'**
  String get monthNovember;

  /// No description provided for @monthDecember.
  ///
  /// In tr, this message translates to:
  /// **'Aralık'**
  String get monthDecember;

  /// No description provided for @weekdayMonday.
  ///
  /// In tr, this message translates to:
  /// **'Pazartesi'**
  String get weekdayMonday;

  /// No description provided for @weekdayTuesday.
  ///
  /// In tr, this message translates to:
  /// **'Salı'**
  String get weekdayTuesday;

  /// No description provided for @weekdayWednesday.
  ///
  /// In tr, this message translates to:
  /// **'Çarşamba'**
  String get weekdayWednesday;

  /// No description provided for @weekdayThursday.
  ///
  /// In tr, this message translates to:
  /// **'Perşembe'**
  String get weekdayThursday;

  /// No description provided for @weekdayFriday.
  ///
  /// In tr, this message translates to:
  /// **'Cuma'**
  String get weekdayFriday;

  /// No description provided for @weekdaySaturday.
  ///
  /// In tr, this message translates to:
  /// **'Cumartesi'**
  String get weekdaySaturday;

  /// No description provided for @weekdaySunday.
  ///
  /// In tr, this message translates to:
  /// **'Pazar'**
  String get weekdaySunday;

  /// No description provided for @prayerFajr.
  ///
  /// In tr, this message translates to:
  /// **'İmsak'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In tr, this message translates to:
  /// **'Güneş'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In tr, this message translates to:
  /// **'Öğle'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In tr, this message translates to:
  /// **'İkindi'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In tr, this message translates to:
  /// **'Akşam'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In tr, this message translates to:
  /// **'Yatsı'**
  String get prayerIsha;

  /// When the congregation stands for the farz of the morning prayer; badge between imsak and sunrise.
  ///
  /// In tr, this message translates to:
  /// **'Farza Duruş'**
  String get fajrPrayer;

  /// Name of the dhuhr prayer on Fridays.
  ///
  /// In tr, this message translates to:
  /// **'Cuma'**
  String get fridayPrayer;

  /// Above the countdown. The prayer name is passed already upper-cased.
  ///
  /// In tr, this message translates to:
  /// **'{prayer} VAKTİNE'**
  String untilPrayer(String prayer);

  /// Shown for 2 minutes after a prayer time. Prayer name is upper-cased.
  ///
  /// In tr, this message translates to:
  /// **'{prayer} VAKTİ GİRDİ'**
  String prayerStarted(String prayer);

  /// No description provided for @timeToNext.
  ///
  /// In tr, this message translates to:
  /// **'{prayer} vaktine {hours, plural, =0{} other{{hours} sa }}{minutes} dk'**
  String timeToNext(String prayer, int hours, int minutes);

  /// Credit in the settings menu: times, verse meanings, hadiths and prayers are from Diyanet; Arabic verse text from Tanzil (CC BY 3.0 requires this credit).
  ///
  /// In tr, this message translates to:
  /// **'Kaynak: T.C. Diyanet İşleri Başkanlığı  ·  Kur\'an metni: tanzil.net  ·  Konumlar: GeoNames  ·  Gizlilik: prayer-times-tv.vercel.app/privacy'**
  String get source;

  /// No description provided for @syncing.
  ///
  /// In tr, this message translates to:
  /// **'Vakitler güncelleniyor…'**
  String get syncing;

  /// No description provided for @calculatedConnectWifi.
  ///
  /// In tr, this message translates to:
  /// **'Hesaplanmış vakitler · Diyanet vakitleri için Wi-Fi bağlayın'**
  String get calculatedConnectWifi;

  /// No description provided for @dataEndsConnectWifi.
  ///
  /// In tr, this message translates to:
  /// **'Vakit verisi {days} gün sonra bitiyor · Wi-Fi bağlayın'**
  String dataEndsConnectWifi(int days);

  /// No description provided for @clockWrong.
  ///
  /// In tr, this message translates to:
  /// **'Televizyonun saati yanlış görünüyor. Menü → Tarih ve saat ayarları'**
  String get clockWrong;

  /// No description provided for @verseOfDay.
  ///
  /// In tr, this message translates to:
  /// **'Günün Ayeti'**
  String get verseOfDay;

  /// No description provided for @hadithOfDay.
  ///
  /// In tr, this message translates to:
  /// **'Günün Hadisi'**
  String get hadithOfDay;

  /// No description provided for @prayerOfDay.
  ///
  /// In tr, this message translates to:
  /// **'Günün Duası'**
  String get prayerOfDay;

  /// No description provided for @settings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settings;

  /// No description provided for @noOfficialData.
  ///
  /// In tr, this message translates to:
  /// **'Diyanet verisi yok, hesaplanan vakitler kullanılıyor.'**
  String get noOfficialData;

  /// No description provided for @officialDataUntil.
  ///
  /// In tr, this message translates to:
  /// **'Diyanet verisi {date} tarihine kadar kayıtlı. Sonrası için vakitler hesaplanır.'**
  String officialDataUntil(String date);

  /// No description provided for @downloading.
  ///
  /// In tr, this message translates to:
  /// **'İndiriliyor…'**
  String get downloading;

  /// No description provided for @downloadingFromDiyanet.
  ///
  /// In tr, this message translates to:
  /// **'Diyanet\'ten indiriliyor…'**
  String get downloadingFromDiyanet;

  /// No description provided for @daysSaved.
  ///
  /// In tr, this message translates to:
  /// **'{days} günlük vakit kaydedildi.'**
  String daysSaved(int days);

  /// No description provided for @alreadyUpToDate.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı vakitler güncel. Diyanet yeni yılı henüz yayınlamadı.'**
  String get alreadyUpToDate;

  /// No description provided for @downloadFailed.
  ///
  /// In tr, this message translates to:
  /// **'İndirilemedi: internet bağlantısını kontrol edin.'**
  String get downloadFailed;

  /// No description provided for @updateNow.
  ///
  /// In tr, this message translates to:
  /// **'Vakitleri şimdi güncelle (internet gerekir)'**
  String get updateNow;

  /// Menu button and the label shown after switching designs.
  ///
  /// In tr, this message translates to:
  /// **'Ekran tasarımı: {name}'**
  String screenDesign(String name);

  /// No description provided for @designClassic.
  ///
  /// In tr, this message translates to:
  /// **'Klasik'**
  String get designClassic;

  /// No description provided for @designBalanced.
  ///
  /// In tr, this message translates to:
  /// **'Vakitler ve ayet'**
  String get designBalanced;

  /// No description provided for @designVerse.
  ///
  /// In tr, this message translates to:
  /// **'Ayet ve hadis'**
  String get designVerse;

  /// No description provided for @designClock.
  ///
  /// In tr, this message translates to:
  /// **'Büyük saat'**
  String get designClock;

  /// No description provided for @designMihrab.
  ///
  /// In tr, this message translates to:
  /// **'Mihrap'**
  String get designMihrab;

  /// No description provided for @designTimeline.
  ///
  /// In tr, this message translates to:
  /// **'Gün çizelgesi'**
  String get designTimeline;

  /// No description provided for @designSimple.
  ///
  /// In tr, this message translates to:
  /// **'Sade ve dua'**
  String get designSimple;

  /// No description provided for @colorTheme.
  ///
  /// In tr, this message translates to:
  /// **'Renk teması: {name}'**
  String colorTheme(String name);

  /// No description provided for @colorsNavyGold.
  ///
  /// In tr, this message translates to:
  /// **'Lacivert ve altın'**
  String get colorsNavyGold;

  /// No description provided for @colorsEmerald.
  ///
  /// In tr, this message translates to:
  /// **'Zümrüt'**
  String get colorsEmerald;

  /// No description provided for @colorsIznik.
  ///
  /// In tr, this message translates to:
  /// **'İznik turkuazı'**
  String get colorsIznik;

  /// No description provided for @colorsSilver.
  ///
  /// In tr, this message translates to:
  /// **'Gümüş'**
  String get colorsSilver;

  /// No description provided for @colorsRose.
  ///
  /// In tr, this message translates to:
  /// **'Gül kurusu'**
  String get colorsRose;

  /// No description provided for @colorsEarth.
  ///
  /// In tr, this message translates to:
  /// **'Toprak'**
  String get colorsEarth;

  /// Menu button: the board's typeface.
  ///
  /// In tr, this message translates to:
  /// **'Yazı tipi: {name}'**
  String font(String name);

  /// No description provided for @fontStandard.
  ///
  /// In tr, this message translates to:
  /// **'Standart'**
  String get fontStandard;

  /// No description provided for @fontSerif.
  ///
  /// In tr, this message translates to:
  /// **'Serif (klasik)'**
  String get fontSerif;

  /// No description provided for @fontRounded.
  ///
  /// In tr, this message translates to:
  /// **'Yuvarlak'**
  String get fontRounded;

  /// Menu button: blank margin kept around the board for TVs that crop the edges (overscan).
  ///
  /// In tr, this message translates to:
  /// **'Kenar boşluğu: {name}'**
  String screenMargin(String name);

  /// No description provided for @marginNone.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get marginNone;

  /// No description provided for @marginSmall.
  ///
  /// In tr, this message translates to:
  /// **'Az'**
  String get marginSmall;

  /// No description provided for @marginMedium.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get marginMedium;

  /// No description provided for @marginLarge.
  ///
  /// In tr, this message translates to:
  /// **'Çok'**
  String get marginLarge;

  /// No description provided for @fajrRule.
  ///
  /// In tr, this message translates to:
  /// **'Farza duruş: {rule}'**
  String fajrRule(String rule);

  /// Follows the rule published remotely; rule is the one in effect.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik · {rule}'**
  String fajrRuleAuto(String rule);

  /// No description provided for @fajrRuleAfterImsak.
  ///
  /// In tr, this message translates to:
  /// **'Kış (imsak + 30 dk)'**
  String get fajrRuleAfterImsak;

  /// No description provided for @fajrRuleBeforeSunrise.
  ///
  /// In tr, this message translates to:
  /// **'Yaz (güneş − 30 dk)'**
  String get fajrRuleBeforeSunrise;

  /// Installed app version, shown in the settings menu.
  ///
  /// In tr, this message translates to:
  /// **'Sürüm {version}'**
  String appVersion(String version);

  /// No description provided for @checkAppUpdate.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama güncellemesini denetle'**
  String get checkAppUpdate;

  /// No description provided for @checkingAppUpdate.
  ///
  /// In tr, this message translates to:
  /// **'Yeni sürüm denetleniyor…'**
  String get checkingAppUpdate;

  /// No description provided for @appUpToDate.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama güncel.'**
  String get appUpToDate;

  /// No description provided for @appUpdateInstalling.
  ///
  /// In tr, this message translates to:
  /// **'Yeni sürüm {version} yükleniyor… Ekran birkaç saniye kapanıp açılacak.'**
  String appUpdateInstalling(String version);

  /// No description provided for @appUpdateNeedsPermission.
  ///
  /// In tr, this message translates to:
  /// **'Yeni sürüm {version} var. Önce \"Güncelleme iznini ver\" ile izin verin, sonra \"Uygulama güncellemesini denetle\". İzin açık görünüyorsa TV\'yi kapatıp açın. (kod: {why})'**
  String appUpdateNeedsPermission(String version, String why);

  /// No description provided for @appUpdateBlocked.
  ///
  /// In tr, this message translates to:
  /// **'Yeni sürüm {version} var, ama bu TV uygulamaların kendini güncellemesine izin vermiyor. Yeni sürümü USB ile yükleyin. (kod: {why})'**
  String appUpdateBlocked(String version, String why);

  /// No description provided for @appUpdateFailed.
  ///
  /// In tr, this message translates to:
  /// **'Güncelleme denetlenemedi: internet bağlantısını kontrol edin.'**
  String get appUpdateFailed;

  /// No description provided for @appUpdateCheckFailed.
  ///
  /// In tr, this message translates to:
  /// **'Güncelleme denetlenemedi, internet var; sunucu ya da mağaza yanıt vermedi ({reason}). Biraz sonra tekrar deneyin.'**
  String appUpdateCheckFailed(String reason);

  /// No description provided for @appUpdateNotConfigured.
  ///
  /// In tr, this message translates to:
  /// **'Uzaktan güncelleme adresi bu sürümde ayarlı değil.'**
  String get appUpdateNotConfigured;

  /// No description provided for @grantInstall.
  ///
  /// In tr, this message translates to:
  /// **'Güncelleme iznini ver'**
  String get grantInstall;

  /// No description provided for @updatePermissionNotice.
  ///
  /// In tr, this message translates to:
  /// **'Yeni sürüm var · yükleme izni için OK → Menü'**
  String get updatePermissionNotice;

  /// No description provided for @updateInstallingNotice.
  ///
  /// In tr, this message translates to:
  /// **'Yeni sürüm yükleniyor…'**
  String get updateInstallingNotice;

  /// No description provided for @appUpdateInStore.
  ///
  /// In tr, this message translates to:
  /// **'Yeni sürüm {version} {store} üzerinde hazır. Yüklemek için \"Güncelle\" satırını seçin.'**
  String appUpdateInStore(String version, String store);

  /// No description provided for @storeNotOpened.
  ///
  /// In tr, this message translates to:
  /// **'Mağaza açılamadı. Uygulamayı mağazanın kendi uygulamasından güncelleyin.'**
  String get storeNotOpened;

  /// No description provided for @updateFromStore.
  ///
  /// In tr, this message translates to:
  /// **'Güncelle: sürüm {version} ({store})'**
  String updateFromStore(String version, String store);

  /// No description provided for @updateInStoreNotice.
  ///
  /// In tr, this message translates to:
  /// **'Yeni sürüm {version} · Ayarlar → Güncelle'**
  String updateInStoreNotice(String version);

  /// No description provided for @storeGooglePlay.
  ///
  /// In tr, this message translates to:
  /// **'Google Play'**
  String get storeGooglePlay;

  /// No description provided for @storeAppStore.
  ///
  /// In tr, this message translates to:
  /// **'App Store'**
  String get storeAppStore;

  /// No description provided for @autoStart.
  ///
  /// In tr, this message translates to:
  /// **'TV açılınca otomatik aç: {state}'**
  String autoStart(String state);

  /// No description provided for @grantAutoStart.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik açılma iznini ver'**
  String get grantAutoStart;

  /// No description provided for @keepScreenOn.
  ///
  /// In tr, this message translates to:
  /// **'Ekran açık kalsın: {state}'**
  String keepScreenOn(String state);

  /// TV settings row, only while a rest is on and Android has not yet allowed the app to switch the screen off; OK opens Android's own permission screen.
  ///
  /// In tr, this message translates to:
  /// **'Dinlenirken ekran kapansın: izin verin'**
  String get restScreenOff;

  /// The TV's own power timer overrides the app; OK opens the TV settings.
  ///
  /// In tr, this message translates to:
  /// **'TV kendini {minutes} dk sonra kapatıyor · TV ayarlarından kapatın'**
  String tvSleepTimer(int minutes);

  /// No description provided for @otherApps.
  ///
  /// In tr, this message translates to:
  /// **'Diğer uygulamalar (TV ana ekranı)'**
  String get otherApps;

  /// No description provided for @dateSettings.
  ///
  /// In tr, this message translates to:
  /// **'Tarih ve saat ayarları'**
  String get dateSettings;

  /// No description provided for @tvSettings.
  ///
  /// In tr, this message translates to:
  /// **'TV ayarları'**
  String get tvSettings;

  /// No description provided for @homeMode.
  ///
  /// In tr, this message translates to:
  /// **'Ana ekran modu (yedek yöntem): {state}'**
  String homeMode(String state);

  /// No description provided for @on.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get on;

  /// No description provided for @off.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı'**
  String get off;

  /// No description provided for @close.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// Web version menu: browser full screen on/off.
  ///
  /// In tr, this message translates to:
  /// **'Tam ekran: {state}'**
  String fullScreen(String state);

  /// Menu button; place is e.g. 'Pendik / İstanbul'.
  ///
  /// In tr, this message translates to:
  /// **'Konum: {place}'**
  String location(String place);

  /// No description provided for @chooseCountry.
  ///
  /// In tr, this message translates to:
  /// **'Konum: ülke seçin'**
  String get chooseCountry;

  /// No description provided for @otherCountriesHint.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir ülke: listenin en başında.'**
  String get otherCountriesHint;

  /// No description provided for @otherCountries.
  ///
  /// In tr, this message translates to:
  /// **'Diğer ülkeler…'**
  String get otherCountries;

  /// No description provided for @chooseCity.
  ///
  /// In tr, this message translates to:
  /// **'{area}: şehir seçin'**
  String chooseCity(String area);

  /// No description provided for @chooseLetter.
  ///
  /// In tr, this message translates to:
  /// **'{area}: ilk harfi seçin'**
  String chooseLetter(String area);

  /// No description provided for @chooseProvince.
  ///
  /// In tr, this message translates to:
  /// **'Konum: il seçin'**
  String get chooseProvince;

  /// No description provided for @chooseDistrict.
  ///
  /// In tr, this message translates to:
  /// **'{province}: ilçe seçin'**
  String chooseDistrict(String province);

  /// No description provided for @loadingList.
  ///
  /// In tr, this message translates to:
  /// **'Liste yükleniyor…'**
  String get loadingList;

  /// No description provided for @pickerHint.
  ///
  /// In tr, this message translates to:
  /// **'Yön tuşlarıyla seçin, OK ile onaylayın, Geri ile dönün.'**
  String get pickerHint;

  /// No description provided for @placeDownloading.
  ///
  /// In tr, this message translates to:
  /// **'{place} vakitleri Diyanet\'ten indiriliyor…'**
  String placeDownloading(String place);

  /// No description provided for @placeChanged.
  ///
  /// In tr, this message translates to:
  /// **'Konum değişti: {place}'**
  String placeChanged(String place);

  /// No description provided for @placeNeedsInternet.
  ///
  /// In tr, this message translates to:
  /// **'Konum değişmedi: {place} vakitlerini indirmek için internet gerekli.'**
  String placeNeedsInternet(String place);

  /// Android: title of the home-app chooser.
  ///
  /// In tr, this message translates to:
  /// **'Ana ekran'**
  String get homeChooser;

  /// Android: notification channel name of the watcher service.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik açılma'**
  String get watchChannel;

  /// Android: text of the watcher service's notification.
  ///
  /// In tr, this message translates to:
  /// **'TV açıldığında vakit ekranı açılır'**
  String get watchNotice;

  /// Android: explanation on the system screen that lets the night rest switch the screen off (device administrator, lock-screen power only).
  ///
  /// In tr, this message translates to:
  /// **'Gece dinlenmesinde ekranın kapanmasını sağlar; böylece TV bütün gece açık ve sıcak kalmaz. Ekran sabah namazından önce kendiliğinden açılır, kumandadaki herhangi bir tuş da hemen açar.'**
  String get screenOffExplain;

  /// No description provided for @designQuranSide.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an · vakitler yanda'**
  String get designQuranSide;

  /// No description provided for @designQuranBand.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an · vakitler altta'**
  String get designQuranBand;

  /// Menu button: language of the board and of the Quran meal. Arabic is always shown.
  ///
  /// In tr, this message translates to:
  /// **'Dil: {name}'**
  String language(String name);

  /// No description provided for @languageTurkish.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe'**
  String get languageTurkish;

  /// No description provided for @languageEnglish.
  ///
  /// In tr, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @quranMealSize.
  ///
  /// In tr, this message translates to:
  /// **'Meal yazı boyutu: %{percent}'**
  String quranMealSize(int percent);

  /// No description provided for @quranArabicSize.
  ///
  /// In tr, this message translates to:
  /// **'Arapça yazı boyutu: %{percent}'**
  String quranArabicSize(int percent);

  /// No description provided for @quranReciter.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an okuyan: {name}'**
  String quranReciter(String name);

  /// Menu button: what the Quran screen reads (a passage or the whole Quran).
  ///
  /// In tr, this message translates to:
  /// **'Okunacak: {what}'**
  String quranReading(String what);

  /// No description provided for @quranWhole.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Kur\'an ({surah} suresinden)'**
  String quranWhole(String surah);

  /// No description provided for @quranChoose.
  ///
  /// In tr, this message translates to:
  /// **'Okunacak bölümü seçin'**
  String get quranChoose;

  /// No description provided for @quranPassages.
  ///
  /// In tr, this message translates to:
  /// **'Seçili bölümler'**
  String get quranPassages;

  /// Reading picker, under the passages heading, when the chosen reciter has no aşr recordings
  ///
  /// In tr, this message translates to:
  /// **'{reciter} için kayıtlı aşır yok. Tüm Kur\'an\'dan seçin.'**
  String quranNoPassages(String reciter);

  /// No description provided for @quranSurahs.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Kur\'an · başlanacak sure'**
  String get quranSurahs;

  /// No description provided for @quranNoAudio.
  ///
  /// In tr, this message translates to:
  /// **'Bu bölümün sesi yok: Wi-Fi\'ye bağlanın ya da sesi indirin (OK → Sesler)'**
  String get quranNoAudio;

  /// No description provided for @quranCredit.
  ///
  /// In tr, this message translates to:
  /// **'Meal: Diyanet İşleri · Kur\'an metni ve kelime zamanlaması: quran.com'**
  String get quranCredit;

  /// No description provided for @quranStarting.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an açılıyor…'**
  String get quranStarting;

  /// No description provided for @quranTapForSound.
  ///
  /// In tr, this message translates to:
  /// **'Sesi başlatmak için OK tuşuna basın ya da ekrana dokunun'**
  String get quranTapForSound;

  /// No description provided for @quranPause.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an: duraklat (▲)'**
  String get quranPause;

  /// No description provided for @quranResume.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an: devam et (▲)'**
  String get quranResume;

  /// No description provided for @quranRestart.
  ///
  /// In tr, this message translates to:
  /// **'Bölümü baştan oku'**
  String get quranRestart;

  /// No description provided for @quranPaused.
  ///
  /// In tr, this message translates to:
  /// **'Başlatmak için ▲ ya da ▶'**
  String get quranPaused;

  /// No description provided for @quranMenuTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an'**
  String get quranMenuTitle;

  /// No description provided for @openSettings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar…'**
  String get openSettings;

  /// No description provided for @barPreviousDesign.
  ///
  /// In tr, this message translates to:
  /// **'Önceki ekran tasarımı'**
  String get barPreviousDesign;

  /// No description provided for @barNextDesign.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki ekran tasarımı'**
  String get barNextDesign;

  /// No description provided for @barPreviousAyah.
  ///
  /// In tr, this message translates to:
  /// **'Önceki ayet'**
  String get barPreviousAyah;

  /// No description provided for @barNextAyah.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki ayet'**
  String get barNextAyah;

  /// No description provided for @barVolumeDown.
  ///
  /// In tr, this message translates to:
  /// **'Sesi azalt'**
  String get barVolumeDown;

  /// No description provided for @barVolumeUp.
  ///
  /// In tr, this message translates to:
  /// **'Sesi artır'**
  String get barVolumeUp;

  /// No description provided for @barShowControls.
  ///
  /// In tr, this message translates to:
  /// **'Kontrolleri göster'**
  String get barShowControls;

  /// No description provided for @modeToQuran.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an moduna geç'**
  String get modeToQuran;

  /// No description provided for @modeToTimes.
  ///
  /// In tr, this message translates to:
  /// **'Vakitler moduna dön'**
  String get modeToTimes;

  /// No description provided for @hintToQuran.
  ///
  /// In tr, this message translates to:
  /// **'OK → Kur\'an'**
  String get hintToQuran;

  /// No description provided for @hintToTimes.
  ///
  /// In tr, this message translates to:
  /// **'OK → Vakitler'**
  String get hintToTimes;

  /// No description provided for @barModeQuran.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an'**
  String get barModeQuran;

  /// No description provided for @barModeTimes.
  ///
  /// In tr, this message translates to:
  /// **'Vakitler'**
  String get barModeTimes;

  /// No description provided for @quranVoices.
  ///
  /// In tr, this message translates to:
  /// **'Sesler (indir / sil)'**
  String get quranVoices;

  /// No description provided for @quranVoicesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sesler'**
  String get quranVoicesTitle;

  /// No description provided for @voiceInApp.
  ///
  /// In tr, this message translates to:
  /// **'{name} · uygulamanın içinde'**
  String voiceInApp(Object name);

  /// No description provided for @voiceChoose.
  ///
  /// In tr, this message translates to:
  /// **'{name} · bunu dinle'**
  String voiceChoose(Object name);

  /// No description provided for @voiceDownload.
  ///
  /// In tr, this message translates to:
  /// **'{name} · indir ({size})'**
  String voiceDownload(Object name, Object size);

  /// No description provided for @voiceDownloadUnknown.
  ///
  /// In tr, this message translates to:
  /// **'{name} · indir'**
  String voiceDownloadUnknown(Object name);

  /// No description provided for @voiceDownloading.
  ///
  /// In tr, this message translates to:
  /// **'{name} · indiriliyor {done}/{total} · durdur'**
  String voiceDownloading(Object name, Object done, Object total);

  /// No description provided for @voiceDownloaded.
  ///
  /// In tr, this message translates to:
  /// **'{name} · indirildi ({size}) · sil'**
  String voiceDownloaded(Object name, Object size);

  /// No description provided for @voicePartial.
  ///
  /// In tr, this message translates to:
  /// **'{name} · {done}/{total} indirildi · devam et'**
  String voicePartial(Object name, Object done, Object total);

  /// No description provided for @voiceConfirmDelete.
  ///
  /// In tr, this message translates to:
  /// **'{name} · silinsin mi? Evet için OK'**
  String voiceConfirmDelete(Object name);

  /// No description provided for @voiceError.
  ///
  /// In tr, this message translates to:
  /// **'{name} · indirilemedi (internet?) · tekrar dene'**
  String voiceError(Object name);

  /// No description provided for @voiceNotice.
  ///
  /// In tr, this message translates to:
  /// **'Ses indiriliyor · {name} {done}/{total}'**
  String voiceNotice(Object name, Object done, Object total);

  /// No description provided for @voicesHint.
  ///
  /// In tr, this message translates to:
  /// **'Seçili ses: {name}. İndirilen sesler internetsiz çalar; silmek yer açar.'**
  String voicesHint(Object name);

  /// No description provided for @back.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get back;

  /// No description provided for @quranOfferDownload.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Kur\'an\'ı internetsiz dinlemek için sesi indirin {size} · OK → Sesler'**
  String quranOfferDownload(Object size);

  /// No description provided for @quranChooseAyah.
  ///
  /// In tr, this message translates to:
  /// **'{surah}: hangi ayetten başlasın?'**
  String quranChooseAyah(Object surah);

  /// No description provided for @quranAyahs.
  ///
  /// In tr, this message translates to:
  /// **'Ayetler'**
  String get quranAyahs;

  /// No description provided for @quranLoading.
  ///
  /// In tr, this message translates to:
  /// **'Ses yükleniyor…'**
  String get quranLoading;

  /// No description provided for @voiceOnline.
  ///
  /// In tr, this message translates to:
  /// **'{name} · internetten çalar'**
  String voiceOnline(Object name);

  /// No description provided for @quranReadersTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an okuyan'**
  String get quranReadersTitle;

  /// No description provided for @useMyLocation.
  ///
  /// In tr, this message translates to:
  /// **'Konumumu kullan'**
  String get useMyLocation;

  /// No description provided for @locating.
  ///
  /// In tr, this message translates to:
  /// **'Konumunuz bulunuyor…'**
  String get locating;

  /// No description provided for @locationSame.
  ///
  /// In tr, this message translates to:
  /// **'Konumunuza en yakın ilçe zaten seçili: {place}'**
  String locationSame(String place);

  /// No description provided for @locationDenied.
  ///
  /// In tr, this message translates to:
  /// **'Konum izni verilmedi. İl ve ilçeyi menüden seçebilirsiniz.'**
  String get locationDenied;

  /// No description provided for @locationOff.
  ///
  /// In tr, this message translates to:
  /// **'Konum kapalı. Telefonun ayarlarından açın ya da ilçeyi menüden seçin.'**
  String get locationOff;

  /// No description provided for @locationFailed.
  ///
  /// In tr, this message translates to:
  /// **'Konum alınamadı. İl ve ilçeyi menüden seçebilirsiniz.'**
  String get locationFailed;

  /// No description provided for @locationOutside.
  ///
  /// In tr, this message translates to:
  /// **'Konumunuza yakın bir Diyanet yerleşimi yok. Şehri menüden seçin.'**
  String get locationOutside;

  /// No description provided for @updatePermissionNoticeTouch.
  ///
  /// In tr, this message translates to:
  /// **'Yeni sürüm var · yükleme izni için Ayarlar'**
  String get updatePermissionNoticeTouch;

  /// No description provided for @quranNoAudioTouch.
  ///
  /// In tr, this message translates to:
  /// **'Bu bölümün sesi yok: internete bağlanın ya da sesi indirin (Kur\'an menüsü → Sesler)'**
  String get quranNoAudioTouch;

  /// No description provided for @quranTapForSoundTouch.
  ///
  /// In tr, this message translates to:
  /// **'Sesi başlatmak için ekrana dokunun'**
  String get quranTapForSoundTouch;

  /// No description provided for @quranPauseTouch.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an: duraklat'**
  String get quranPauseTouch;

  /// No description provided for @quranResumeTouch.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an: devam et'**
  String get quranResumeTouch;

  /// No description provided for @quranPausedTouch.
  ///
  /// In tr, this message translates to:
  /// **'Başlatmak için ▶ düğmesine dokunun'**
  String get quranPausedTouch;

  /// No description provided for @modeToQuranTouch.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an moduna geç'**
  String get modeToQuranTouch;

  /// No description provided for @voiceConfirmDeleteTouch.
  ///
  /// In tr, this message translates to:
  /// **'{name} · silinsin mi? Evet için yeniden dokunun'**
  String voiceConfirmDeleteTouch(String name);

  /// No description provided for @quranOfferDownloadTouch.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Kur\'an\'ı internetsiz dinlemek için sesi indirin {size} · Kur\'an menüsü → Sesler'**
  String quranOfferDownloadTouch(String size);

  /// No description provided for @background.
  ///
  /// In tr, this message translates to:
  /// **'Arka plan: {name}'**
  String background(String name);

  /// No description provided for @backgroundSky.
  ///
  /// In tr, this message translates to:
  /// **'Gökyüzü (varsayılan)'**
  String get backgroundSky;

  /// No description provided for @backgroundPhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf'**
  String get backgroundPhoto;

  /// No description provided for @backgroundsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Arka plan'**
  String get backgroundsTitle;

  /// No description provided for @backgroundDefault.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılan'**
  String get backgroundDefault;

  /// No description provided for @backgroundMosques.
  ///
  /// In tr, this message translates to:
  /// **'Camiler'**
  String get backgroundMosques;

  /// No description provided for @backgroundInteriors.
  ///
  /// In tr, this message translates to:
  /// **'Cami içleri'**
  String get backgroundInteriors;

  /// No description provided for @backgroundNature.
  ///
  /// In tr, this message translates to:
  /// **'Doğa'**
  String get backgroundNature;

  /// No description provided for @backgroundHaram.
  ///
  /// In tr, this message translates to:
  /// **'Mekke ve Medine'**
  String get backgroundHaram;

  /// No description provided for @backgroundOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get backgroundOther;

  /// No description provided for @backgroundManage.
  ///
  /// In tr, this message translates to:
  /// **'İndirilenler'**
  String get backgroundManage;

  /// No description provided for @backgroundsClear.
  ///
  /// In tr, this message translates to:
  /// **'İndirilen arka planları sil'**
  String get backgroundsClear;

  /// No description provided for @backgroundsLoading.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf listesi alınıyor… (internet gerekir)'**
  String get backgroundsLoading;

  /// No description provided for @backgroundDownloading.
  ///
  /// In tr, this message translates to:
  /// **'{name} indiriliyor…'**
  String backgroundDownloading(String name);

  /// No description provided for @backgroundFailed.
  ///
  /// In tr, this message translates to:
  /// **'{name} indirilemedi: internet bağlantısını kontrol edin.'**
  String backgroundFailed(String name);

  /// No description provided for @backgroundsCleared.
  ///
  /// In tr, this message translates to:
  /// **'İndirilen arka planlar silindi.'**
  String get backgroundsCleared;

  /// No description provided for @backgroundsUpdate.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafları güncelle'**
  String get backgroundsUpdate;

  /// No description provided for @backgroundsDownloading.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraflar indiriliyor: {done} / {total}'**
  String backgroundsDownloading(int done, int total);

  /// No description provided for @backgroundsReady.
  ///
  /// In tr, this message translates to:
  /// **'{total} fotoğrafın hepsi bu cihazda; internetsiz de açılır.'**
  String backgroundsReady(int total);

  /// No description provided for @backgroundsPartly.
  ///
  /// In tr, this message translates to:
  /// **'{done} / {total} fotoğraf bu cihazda. Kalanlar için internete bağlanıp \"Fotoğrafları güncelle\" seçin.'**
  String backgroundsPartly(int done, int total);

  /// No description provided for @quranVolume.
  ///
  /// In tr, this message translates to:
  /// **'Ses düzeyi: %{percent}'**
  String quranVolume(int percent);

  /// Phone, managing a TV: puts the TV on its last Quran screen, which starts the recitation.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an\'ı başlat (Kur\'an ekranı)'**
  String get quranStartOnTv;

  /// No description provided for @quranStopOnTv.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an\'ı durdur (vakitlere dön)'**
  String get quranStopOnTv;

  /// No description provided for @quranSpeed.
  ///
  /// In tr, this message translates to:
  /// **'Okuma hızı: {speed}'**
  String quranSpeed(String speed);

  /// No description provided for @speedHalf.
  ///
  /// In tr, this message translates to:
  /// **'0,5×'**
  String get speedHalf;

  /// No description provided for @speedSlow.
  ///
  /// In tr, this message translates to:
  /// **'0,75×'**
  String get speedSlow;

  /// No description provided for @speedNormal.
  ///
  /// In tr, this message translates to:
  /// **'1×'**
  String get speedNormal;

  /// No description provided for @speedBrisk.
  ///
  /// In tr, this message translates to:
  /// **'1,25×'**
  String get speedBrisk;

  /// No description provided for @speedFast.
  ///
  /// In tr, this message translates to:
  /// **'1,5×'**
  String get speedFast;

  /// No description provided for @speedTwice.
  ///
  /// In tr, this message translates to:
  /// **'2×'**
  String get speedTwice;

  /// No description provided for @quranRepeat.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar: {mode}'**
  String quranRepeat(String mode);

  /// No description provided for @repeatOff.
  ///
  /// In tr, this message translates to:
  /// **'Yok, okuma sonunda durur'**
  String get repeatOff;

  /// No description provided for @repeatAyah.
  ///
  /// In tr, this message translates to:
  /// **'Her ayet, sonra sonraki'**
  String get repeatAyah;

  /// No description provided for @repeatRange.
  ///
  /// In tr, this message translates to:
  /// **'Ayet aralığı ({from}–{to}. ayetler)'**
  String repeatRange(int from, int to);

  /// No description provided for @repeatAll.
  ///
  /// In tr, this message translates to:
  /// **'Tamamı, bitince baştan'**
  String get repeatAll;

  /// No description provided for @quranRepeatTimes.
  ///
  /// In tr, this message translates to:
  /// **'Kaç kez: {times}'**
  String quranRepeatTimes(String times);

  /// No description provided for @repeatEndless.
  ///
  /// In tr, this message translates to:
  /// **'Sürekli'**
  String get repeatEndless;

  /// No description provided for @repeatTimesValue.
  ///
  /// In tr, this message translates to:
  /// **'{count} kez'**
  String repeatTimesValue(int count);

  /// No description provided for @quranRepeatGap.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar öncesi sessizlik: {gap}'**
  String quranRepeatGap(String gap);

  /// No description provided for @repeatGapNone.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get repeatGapNone;

  /// No description provided for @repeatGapValue.
  ///
  /// In tr, this message translates to:
  /// **'{seconds} sn'**
  String repeatGapValue(int seconds);

  /// No description provided for @quranRangeEnd.
  ///
  /// In tr, this message translates to:
  /// **'Aralık sonu: {ayah}. ayet'**
  String quranRangeEnd(int ayah);

  /// No description provided for @quranRangeHere.
  ///
  /// In tr, this message translates to:
  /// **'Aralığı okunan ayetten başlat'**
  String get quranRangeHere;

  /// The TV's announcement screen (a design of its own) and the editor's title.
  ///
  /// In tr, this message translates to:
  /// **'Duyuru'**
  String get designAnnouncement;

  /// No description provided for @announcementMenu.
  ///
  /// In tr, this message translates to:
  /// **'Duyuru yaz…'**
  String get announcementMenu;

  /// No description provided for @announcementHint.
  ///
  /// In tr, this message translates to:
  /// **'Cemaate göstermek istediğiniz duyuruyu yazın…'**
  String get announcementHint;

  /// No description provided for @announcementSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet ve ekranda göster'**
  String get announcementSave;

  /// No description provided for @announcementRemove.
  ///
  /// In tr, this message translates to:
  /// **'Duyuruyu kaldır'**
  String get announcementRemove;

  /// No description provided for @announcementPhoneNote.
  ///
  /// In tr, this message translates to:
  /// **'Eşleştirdiğiniz telefonlardan da yazılabilir: Menü › Ayarlar › Telefonlar.'**
  String get announcementPhoneNote;

  /// No description provided for @announcementNone.
  ///
  /// In tr, this message translates to:
  /// **'Henüz duyuru yok · Menü › Duyuru'**
  String get announcementNone;

  /// No description provided for @announcementLimit.
  ///
  /// In tr, this message translates to:
  /// **'En çok {lines} satır, {chars} karakter.'**
  String announcementLimit(int lines, int chars);

  /// No description provided for @phonesMenu.
  ///
  /// In tr, this message translates to:
  /// **'Telefonlar…'**
  String get phonesMenu;

  /// No description provided for @phonesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Telefondan yönetim'**
  String get phonesTitle;

  /// No description provided for @phonesStep1.
  ///
  /// In tr, this message translates to:
  /// **'1. Telefona Namaz Vakti uygulamasını kurun.'**
  String get phonesStep1;

  /// No description provided for @phonesStep2.
  ///
  /// In tr, this message translates to:
  /// **'2. Telefondaki uygulamada TV\'yi yönet… › «TV\'nin kodunu okut»u seçin ve kamerayı bu koda tutun.'**
  String get phonesStep2;

  /// No description provided for @phonesStep3.
  ///
  /// In tr, this message translates to:
  /// **'3. Telefondaki kod buradakiyle aynıysa Kabul et\'i seçin; değilse Reddet.'**
  String get phonesStep3;

  /// No description provided for @phonesSecure.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı uçtan uca şifrelidir: ayarları yalnızca kabul ettiğiniz telefonlar değiştirebilir, aradaki sunucu bile okuyamaz.'**
  String get phonesSecure;

  /// No description provided for @phonesExpires.
  ///
  /// In tr, this message translates to:
  /// **'Bu kod {minutes} dakika geçerli.'**
  String phonesExpires(int minutes);

  /// No description provided for @phonesExpired.
  ///
  /// In tr, this message translates to:
  /// **'Kodun süresi doldu.'**
  String get phonesExpired;

  /// No description provided for @phonesOffline.
  ///
  /// In tr, this message translates to:
  /// **'Eşleştirmek için TV\'nin internete bağlı olması gerekir.'**
  String get phonesOffline;

  /// No description provided for @phonesNewCode.
  ///
  /// In tr, this message translates to:
  /// **'Yeni kod göster'**
  String get phonesNewCode;

  /// No description provided for @phonesWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Kabul bekleyen telefonlar'**
  String get phonesWaiting;

  /// No description provided for @phonesPaired.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşmiş telefonlar'**
  String get phonesPaired;

  /// No description provided for @phonesNone.
  ///
  /// In tr, this message translates to:
  /// **'Henüz eşleşmiş telefon yok.'**
  String get phonesNone;

  /// No description provided for @phoneCode.
  ///
  /// In tr, this message translates to:
  /// **'Telefon · kod {code}'**
  String phoneCode(String code);

  /// No description provided for @phoneAccept.
  ///
  /// In tr, this message translates to:
  /// **'Kabul et'**
  String get phoneAccept;

  /// No description provided for @phoneDecline.
  ///
  /// In tr, this message translates to:
  /// **'Reddet'**
  String get phoneDecline;

  /// No description provided for @phoneRemove.
  ///
  /// In tr, this message translates to:
  /// **'Kaldır'**
  String get phoneRemove;

  /// No description provided for @tvsMenu.
  ///
  /// In tr, this message translates to:
  /// **'TV\'yi yönet…'**
  String get tvsMenu;

  /// No description provided for @tvsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yönettiğiniz TV\'ler'**
  String get tvsTitle;

  /// No description provided for @tvsNone.
  ///
  /// In tr, this message translates to:
  /// **'Henüz TV eklenmedi.'**
  String get tvsNone;

  /// No description provided for @tvsHowTo.
  ///
  /// In tr, this message translates to:
  /// **'TV\'de Menü › Ayarlar › Telefonlar\'ı açın, gösterilen kodu aşağıdaki «TV\'nin kodunu okut» düğmesiyle okutun. Yalnızca kendi TV\'nizde gördüğünüz kodu okutun.'**
  String get tvsHowTo;

  /// No description provided for @tvsPaste.
  ///
  /// In tr, this message translates to:
  /// **'Ya da TV\'nin kodunu buraya yapıştırın'**
  String get tvsPaste;

  /// No description provided for @tvsAdd.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get tvsAdd;

  /// No description provided for @tvsBadLink.
  ///
  /// In tr, this message translates to:
  /// **'Bu bir TV kodu değil.'**
  String get tvsBadLink;

  /// No description provided for @tvsOffline.
  ///
  /// In tr, this message translates to:
  /// **'İnternete bağlanılamadı; tekrar deneyin.'**
  String get tvsOffline;

  /// No description provided for @tvsScan.
  ///
  /// In tr, this message translates to:
  /// **'TV\'nin kodunu okut'**
  String get tvsScan;

  /// No description provided for @tvsNoCamera.
  ///
  /// In tr, this message translates to:
  /// **'Kamera açılamadı. Uygulamaya kamera izni verin ya da birkaç saniye bekleyip tekrar deneyin; TV\'nin kodunu yapıştırabilirsiniz de.'**
  String get tvsNoCamera;

  /// No description provided for @tvsSent.
  ///
  /// In tr, this message translates to:
  /// **'İstek gönderildi. TV\'de kod {code} görününce Kabul et\'i seçin.'**
  String tvsSent(String code);

  /// No description provided for @tvWaiting.
  ///
  /// In tr, this message translates to:
  /// **'TV\'de kabul bekliyor · kod {code}'**
  String tvWaiting(String code);

  /// No description provided for @tvLinked.
  ///
  /// In tr, this message translates to:
  /// **'Bağlı'**
  String get tvLinked;

  /// No description provided for @tvRemoved.
  ///
  /// In tr, this message translates to:
  /// **'Bu TV telefonu kaldırdı.'**
  String get tvRemoved;

  /// No description provided for @tvForget.
  ///
  /// In tr, this message translates to:
  /// **'Listeden sil'**
  String get tvForget;

  /// No description provided for @tvRefresh.
  ///
  /// In tr, this message translates to:
  /// **'Yenile'**
  String get tvRefresh;

  /// No description provided for @tvUnnamed.
  ///
  /// In tr, this message translates to:
  /// **'TV'**
  String get tvUnnamed;

  /// Phone: button that names a TV on this phone, to tell TVs apart.
  ///
  /// In tr, this message translates to:
  /// **'Ad ver'**
  String get tvName;

  /// No description provided for @tvNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Cami alt kat'**
  String get tvNameHint;

  /// No description provided for @tvNameSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get tvNameSave;

  /// No description provided for @tvBusy.
  ///
  /// In tr, this message translates to:
  /// **'Gönderildi · TV\'nin göstermesi bekleniyor…'**
  String get tvBusy;

  /// No description provided for @tvSendFailed.
  ///
  /// In tr, this message translates to:
  /// **'Gönderilemedi; internet bağlantısını kontrol edin.'**
  String get tvSendFailed;

  /// No description provided for @tvNeverHeard.
  ///
  /// In tr, this message translates to:
  /// **'TV henüz bilgi göndermedi; biraz sonra Yenile\'yi seçin.'**
  String get tvNeverHeard;

  /// No description provided for @tvForgetSure.
  ///
  /// In tr, this message translates to:
  /// **'Silmek için tekrar dokunun'**
  String get tvForgetSure;

  /// Phone, managing a TV: section with the language and the rest settings.
  ///
  /// In tr, this message translates to:
  /// **'Genel'**
  String get manageGeneral;

  /// No description provided for @manageLook.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm'**
  String get manageLook;

  /// No description provided for @managePrayer.
  ///
  /// In tr, this message translates to:
  /// **'Vakitler ve konum'**
  String get managePrayer;

  /// No description provided for @manageQuran.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an ve ses'**
  String get manageQuran;

  /// No description provided for @manageDone.
  ///
  /// In tr, this message translates to:
  /// **'TV\'de uygulandı.'**
  String get manageDone;

  /// No description provided for @quranScreen.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an ekranı: {name}'**
  String quranScreen(String name);

  /// No description provided for @designAyah.
  ///
  /// In tr, this message translates to:
  /// **'Günün ayeti'**
  String get designAyah;

  /// No description provided for @designHadith.
  ///
  /// In tr, this message translates to:
  /// **'Günün hadisi'**
  String get designHadith;

  /// No description provided for @slideshowMenu.
  ///
  /// In tr, this message translates to:
  /// **'Slayt gösterisi: {state}'**
  String slideshowMenu(String state);

  /// No description provided for @slideshowTitle.
  ///
  /// In tr, this message translates to:
  /// **'Slayt gösterisi'**
  String get slideshowTitle;

  /// No description provided for @slideshowOffNote.
  ///
  /// In tr, this message translates to:
  /// **'Kapalıyken TV seçtiğiniz tek ekranı gösterir.'**
  String get slideshowOffNote;

  /// No description provided for @slideshowOnNote.
  ///
  /// In tr, this message translates to:
  /// **'Açıkken TV aşağıdaki ekranları sırayla gösterir.'**
  String get slideshowOnNote;

  /// No description provided for @slideshowScreens.
  ///
  /// In tr, this message translates to:
  /// **'Eklenecek ekranlar'**
  String get slideshowScreens;

  /// No description provided for @slideshowOrder.
  ///
  /// In tr, this message translates to:
  /// **'Sıra'**
  String get slideshowOrder;

  /// No description provided for @slideshowRound.
  ///
  /// In tr, this message translates to:
  /// **'Bir tur: {time}'**
  String slideshowRound(String time);

  /// No description provided for @slideshowEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz slayt yok. Eklenecek ekranlardan birini seçin.'**
  String get slideshowEmpty;

  /// No description provided for @slideshowSeconds.
  ///
  /// In tr, this message translates to:
  /// **'{seconds} sn'**
  String slideshowSeconds(int seconds);

  /// No description provided for @slideshowDuration.
  ///
  /// In tr, this message translates to:
  /// **'Süre'**
  String get slideshowDuration;

  /// No description provided for @slideshowUp.
  ///
  /// In tr, this message translates to:
  /// **'Yukarı taşı'**
  String get slideshowUp;

  /// No description provided for @slideshowDown.
  ///
  /// In tr, this message translates to:
  /// **'Aşağı taşı'**
  String get slideshowDown;

  /// No description provided for @slideshowRemove.
  ///
  /// In tr, this message translates to:
  /// **'Çıkar'**
  String get slideshowRemove;

  /// No description provided for @slideshowSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet ve uygula'**
  String get slideshowSave;

  /// No description provided for @slideshowFull.
  ///
  /// In tr, this message translates to:
  /// **'En çok {count} slayt eklenebilir.'**
  String slideshowFull(int count);

  /// No description provided for @slideshowSelected.
  ///
  /// In tr, this message translates to:
  /// **'Seçili slayt'**
  String get slideshowSelected;

  /// No description provided for @slideshowPick.
  ///
  /// In tr, this message translates to:
  /// **'Düzenlemek için sıradan bir slayt seçin.'**
  String get slideshowPick;

  /// No description provided for @slideshowNeedsText.
  ///
  /// In tr, this message translates to:
  /// **'Duyuru yazılınca gösterilir.'**
  String get slideshowNeedsText;

  /// No description provided for @slideshowRow.
  ///
  /// In tr, this message translates to:
  /// **'{number}. {screen} · {time}'**
  String slideshowRow(int number, String screen, String time);

  /// No description provided for @slideshowMarked.
  ///
  /// In tr, this message translates to:
  /// **'✓ {label}'**
  String slideshowMarked(String label);

  /// No description provided for @slideshowMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dk {seconds} sn'**
  String slideshowMinutes(int minutes, int seconds);

  /// No description provided for @slideshowMinutesOnly.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dk'**
  String slideshowMinutesOnly(int minutes);

  /// TV row: the TV rests from an hour after isha until 30 minutes before imsak.
  ///
  /// In tr, this message translates to:
  /// **'Gece dinlenmesi: {state}'**
  String nightRest(String state);

  /// No description provided for @nightRestScreen.
  ///
  /// In tr, this message translates to:
  /// **'Dinlenme · ekran {time}\'de kendiliğinden açılır.\nŞimdi açmak için kumandada bir tuşa basın.'**
  String nightRestScreen(String time);

  /// No description provided for @screenNightRest.
  ///
  /// In tr, this message translates to:
  /// **'Açık, gece dinlenir'**
  String get screenNightRest;

  /// No description provided for @screenBothRest.
  ///
  /// In tr, this message translates to:
  /// **'Açık, gece ve kuşlukta dinlenir'**
  String get screenBothRest;

  /// No description provided for @screenMorningRest.
  ///
  /// In tr, this message translates to:
  /// **'Açık, kuşlukta dinlenir'**
  String get screenMorningRest;

  /// TV row: the TV rests from an hour after sunrise until an hour before dhuhr.
  ///
  /// In tr, this message translates to:
  /// **'Kuşluk dinlenmesi: {state}'**
  String morningRest(String state);

  /// No description provided for @tvHeard.
  ///
  /// In tr, this message translates to:
  /// **'TV\'nin son durumu alındı.'**
  String get tvHeard;

  /// No description provided for @tvNotHeard.
  ///
  /// In tr, this message translates to:
  /// **'TV\'ye ulaşılamadı; internet bağlantısını kontrol edin.'**
  String get tvNotHeard;

  /// No description provided for @tvAsking.
  ///
  /// In tr, this message translates to:
  /// **'TV\'ye soruluyor…'**
  String get tvAsking;

  /// Phone, managing a TV: the TV's board answered in the last minutes.
  ///
  /// In tr, this message translates to:
  /// **'● Çevrimiçi'**
  String get tvOnline;

  /// No description provided for @tvOffline.
  ///
  /// In tr, this message translates to:
  /// **'○ Çevrimdışı'**
  String get tvOffline;

  /// No description provided for @tvOfflineSince.
  ///
  /// In tr, this message translates to:
  /// **'○ Çevrimdışı · son görülme: {time}'**
  String tvOfflineSince(String time);

  /// No description provided for @tvOfflineWhy.
  ///
  /// In tr, this message translates to:
  /// **'TV kapalı ya da dinleniyor, TV\'de başka bir uygulama açık ya da internet yok. Gönderdikleriniz TV geri gelince uygulanır.'**
  String get tvOfflineWhy;

  /// No description provided for @tvChecking.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimiçi mi diye bakılıyor…'**
  String get tvChecking;

  /// No description provided for @tvNotChecked.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimiçi olup olmadığına bakılamadı.'**
  String get tvNotChecked;

  /// No description provided for @designWeather.
  ///
  /// In tr, this message translates to:
  /// **'Hava durumu'**
  String get designWeather;

  /// No description provided for @slideshowNeedsForecast.
  ///
  /// In tr, this message translates to:
  /// **'İnternet gerekir; güncel hava tahmini yokken atlanır.'**
  String get slideshowNeedsForecast;

  /// No description provided for @weatherNone.
  ///
  /// In tr, this message translates to:
  /// **'TV internete bağlanınca hava tahmini burada görünür.'**
  String get weatherNone;

  /// No description provided for @weatherToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get weatherToday;

  /// No description provided for @weatherHigh.
  ///
  /// In tr, this message translates to:
  /// **'En yüksek {degrees}°'**
  String weatherHigh(int degrees);

  /// No description provided for @weatherLow.
  ///
  /// In tr, this message translates to:
  /// **'En düşük {degrees}°'**
  String weatherLow(int degrees);

  /// No description provided for @weatherRain.
  ///
  /// In tr, this message translates to:
  /// **'Yağış ihtimali %{percent}'**
  String weatherRain(int percent);

  /// No description provided for @weatherRainShort.
  ///
  /// In tr, this message translates to:
  /// **'%{percent}'**
  String weatherRainShort(int percent);

  /// No description provided for @weatherSource.
  ///
  /// In tr, this message translates to:
  /// **'Hava durumu verileri: Open-Meteo.com'**
  String get weatherSource;

  /// No description provided for @skyClear.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get skyClear;

  /// No description provided for @skyPartly.
  ///
  /// In tr, this message translates to:
  /// **'Parçalı bulutlu'**
  String get skyPartly;

  /// No description provided for @skyCloudy.
  ///
  /// In tr, this message translates to:
  /// **'Bulutlu'**
  String get skyCloudy;

  /// No description provided for @skyFog.
  ///
  /// In tr, this message translates to:
  /// **'Sisli'**
  String get skyFog;

  /// No description provided for @skyDrizzle.
  ///
  /// In tr, this message translates to:
  /// **'Çisenti'**
  String get skyDrizzle;

  /// No description provided for @skyRain.
  ///
  /// In tr, this message translates to:
  /// **'Yağmurlu'**
  String get skyRain;

  /// No description provided for @skySnow.
  ///
  /// In tr, this message translates to:
  /// **'Karlı'**
  String get skySnow;

  /// No description provided for @skyStorm.
  ///
  /// In tr, this message translates to:
  /// **'Gök gürültülü'**
  String get skyStorm;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
