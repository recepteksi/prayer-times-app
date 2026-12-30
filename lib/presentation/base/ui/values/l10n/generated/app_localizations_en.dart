// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get monthJanuary => 'January';

  @override
  String get monthFebruary => 'February';

  @override
  String get monthMarch => 'March';

  @override
  String get monthApril => 'April';

  @override
  String get monthMay => 'May';

  @override
  String get monthJune => 'June';

  @override
  String get monthJuly => 'July';

  @override
  String get monthAugust => 'August';

  @override
  String get monthSeptember => 'September';

  @override
  String get monthOctober => 'October';

  @override
  String get monthNovember => 'November';

  @override
  String get monthDecember => 'December';

  @override
  String get weekdayMonday => 'Monday';

  @override
  String get weekdayTuesday => 'Tuesday';

  @override
  String get weekdayWednesday => 'Wednesday';

  @override
  String get weekdayThursday => 'Thursday';

  @override
  String get weekdayFriday => 'Friday';

  @override
  String get weekdaySaturday => 'Saturday';

  @override
  String get weekdaySunday => 'Sunday';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get fajrPrayer => 'Fajr Jamaah';

  @override
  String get fridayPrayer => 'Jumuah';

  @override
  String untilPrayer(String prayer) {
    return 'UNTIL $prayer';
  }

  @override
  String prayerStarted(String prayer) {
    return '$prayer TIME HAS BEGUN';
  }

  @override
  String timeToNext(String prayer, int hours, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours h ',
      zero: '',
    );
    return '$prayer in $_temp0$minutes min';
  }

  @override
  String get source =>
      'Source: Presidency of Religious Affairs of Türkiye (Diyanet)  ·  Quran text: tanzil.net  ·  Locations: GeoNames  ·  Privacy: prayer-times-tv.vercel.app/privacy';

  @override
  String get syncing => 'Updating prayer times…';

  @override
  String get calculatedConnectWifi =>
      'Calculated times · connect Wi-Fi for Diyanet times';

  @override
  String dataEndsConnectWifi(int days) {
    return 'Prayer-time data ends in $days days · connect Wi-Fi';
  }

  @override
  String get clockWrong =>
      'The TV\'s clock looks wrong. Menu → Date and time settings';

  @override
  String get verseOfDay => 'Verse of the Day';

  @override
  String get hadithOfDay => 'Hadith of the Day';

  @override
  String get prayerOfDay => 'Prayer of the Day';

  @override
  String get settings => 'Settings';

  @override
  String get noOfficialData => 'No Diyanet data; calculated times are used.';

  @override
  String officialDataUntil(String date) {
    return 'Diyanet data stored until $date. Times after that are calculated.';
  }

  @override
  String get downloading => 'Downloading…';

  @override
  String get downloadingFromDiyanet => 'Downloading from Diyanet…';

  @override
  String daysSaved(int days) {
    return '$days days of prayer times saved.';
  }

  @override
  String get alreadyUpToDate =>
      'Stored times are up to date. Diyanet has not published the new year yet.';

  @override
  String get downloadFailed =>
      'Download failed: check the internet connection.';

  @override
  String get updateNow => 'Update prayer times now (needs internet)';

  @override
  String screenDesign(String name) {
    return 'Screen design: $name';
  }

  @override
  String get designClassic => 'Classic';

  @override
  String get designBalanced => 'Times and verse';

  @override
  String get designVerse => 'Verse and hadith';

  @override
  String get designClock => 'Large clock';

  @override
  String get designMihrab => 'Mihrab';

  @override
  String get designTimeline => 'Day timeline';

  @override
  String get designSimple => 'Simple with prayer';

  @override
  String colorTheme(String name) {
    return 'Colour theme: $name';
  }

  @override
  String get colorsNavyGold => 'Navy and gold';

  @override
  String get colorsEmerald => 'Emerald';

  @override
  String get colorsIznik => 'Iznik turquoise';

  @override
  String get colorsSilver => 'Silver';

  @override
  String get colorsRose => 'Dusty rose';

  @override
  String get colorsEarth => 'Earth';

  @override
  String font(String name) {
    return 'Typeface: $name';
  }

  @override
  String get fontStandard => 'Standard';

  @override
  String get fontSerif => 'Serif (classic)';

  @override
  String get fontRounded => 'Rounded';

  @override
  String screenMargin(String name) {
    return 'Screen margin: $name';
  }

  @override
  String get marginNone => 'None';

  @override
  String get marginSmall => 'Small';

  @override
  String get marginMedium => 'Medium';

  @override
  String get marginLarge => 'Large';

  @override
  String fajrRule(String rule) {
    return 'Fajr jamaah: $rule';
  }

  @override
  String fajrRuleAuto(String rule) {
    return 'Automatic · $rule';
  }

  @override
  String get fajrRuleAfterImsak => 'Winter (fajr + 30 min)';

  @override
  String get fajrRuleBeforeSunrise => 'Summer (sunrise − 30 min)';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get checkAppUpdate => 'Check for app update';

  @override
  String get checkingAppUpdate => 'Checking for a new version…';

  @override
  String get appUpToDate => 'The app is up to date.';

  @override
  String appUpdateInstalling(String version) {
    return 'Installing new version $version… The screen will go off for a few seconds.';
  }

  @override
  String appUpdateNeedsPermission(String version, String why) {
    return 'Version $version is available. First allow it with \"Allow updates\", then \"Check for app update\". If the permission already looks on, turn the TV off and on. (code: $why)';
  }

  @override
  String appUpdateBlocked(String version, String why) {
    return 'Version $version is available, but this TV does not let apps update themselves. Install the new version from USB. (code: $why)';
  }

  @override
  String get appUpdateFailed =>
      'Could not check for updates: check the internet connection.';

  @override
  String appUpdateCheckFailed(String reason) {
    return 'Could not check for updates although the internet works; the server or store did not answer ($reason). Try again a little later.';
  }

  @override
  String get appUpdateNotConfigured =>
      'No remote update address is set in this version.';

  @override
  String get grantInstall => 'Allow updates';

  @override
  String get updatePermissionNotice =>
      'New version available · OK → Menu to allow installing';

  @override
  String get updateInstallingNotice => 'Installing new version…';

  @override
  String appUpdateInStore(String version, String store) {
    return 'Version $version is ready on $store. Choose \"Update\" to install it.';
  }

  @override
  String get storeNotOpened =>
      'Could not open the store. Update the app from the store app itself.';

  @override
  String updateFromStore(String version, String store) {
    return 'Update: version $version ($store)';
  }

  @override
  String updateInStoreNotice(String version) {
    return 'New version $version · Settings → Update';
  }

  @override
  String get storeGooglePlay => 'Google Play';

  @override
  String get storeAppStore => 'App Store';

  @override
  String autoStart(String state) {
    return 'Open when the TV turns on: $state';
  }

  @override
  String get grantAutoStart => 'Allow opening by itself';

  @override
  String keepScreenOn(String state) {
    return 'Keep the screen on: $state';
  }

  @override
  String get restScreenOff => 'Screen off while resting: allow it';

  @override
  String tvSleepTimer(int minutes) {
    return 'The TV turns itself off after $minutes min · turn it off in TV settings';
  }

  @override
  String get otherApps => 'Other apps (TV home screen)';

  @override
  String get dateSettings => 'Date and time settings';

  @override
  String get tvSettings => 'TV settings';

  @override
  String homeMode(String state) {
    return 'Home-screen mode (fallback): $state';
  }

  @override
  String get on => 'On';

  @override
  String get off => 'Off';

  @override
  String get close => 'Close';

  @override
  String fullScreen(String state) {
    return 'Full screen: $state';
  }

  @override
  String location(String place) {
    return 'Location: $place';
  }

  @override
  String get chooseCountry => 'Location: choose a country';

  @override
  String get otherCountriesHint => 'Another country: at the top of the list.';

  @override
  String get otherCountries => 'Other countries…';

  @override
  String chooseCity(String area) {
    return '$area: choose a city';
  }

  @override
  String chooseLetter(String area) {
    return '$area: choose the first letter';
  }

  @override
  String get chooseProvince => 'Location: choose a province';

  @override
  String chooseDistrict(String province) {
    return '$province: choose a district';
  }

  @override
  String get loadingList => 'Loading list…';

  @override
  String get pickerHint =>
      'Choose with the arrow keys, confirm with OK, go back with Back.';

  @override
  String placeDownloading(String place) {
    return 'Downloading $place times from Diyanet…';
  }

  @override
  String placeChanged(String place) {
    return 'Location changed: $place';
  }

  @override
  String placeNeedsInternet(String place) {
    return 'Location not changed: downloading the $place times needs internet.';
  }

  @override
  String get homeChooser => 'Home screen';

  @override
  String get watchChannel => 'Open by itself';

  @override
  String get watchNotice =>
      'The prayer-times screen opens when the TV turns on';

  @override
  String get screenOffExplain =>
      'Lets the night rest switch the TV\'s screen off, so the TV does not stay lit and warm all night. The screen comes back on by itself before the dawn prayer, and any key on the remote brings it back sooner.';

  @override
  String get designQuranSide => 'Quran · times at the side';

  @override
  String get designQuranBand => 'Quran · times below';

  @override
  String language(String name) {
    return 'Language: $name';
  }

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String quranMealSize(int percent) {
    return 'Translation text size: $percent%';
  }

  @override
  String quranArabicSize(int percent) {
    return 'Arabic text size: $percent%';
  }

  @override
  String quranReciter(String name) {
    return 'Reciter: $name';
  }

  @override
  String quranReading(String what) {
    return 'Reading: $what';
  }

  @override
  String quranWhole(String surah) {
    return 'Whole Quran (from $surah)';
  }

  @override
  String get quranChoose => 'Choose what to read';

  @override
  String get quranPassages => 'Selected passages';

  @override
  String quranNoPassages(String reciter) {
    return 'No passage recordings by $reciter. Choose from the whole Quran.';
  }

  @override
  String get quranSurahs => 'Whole Quran · starting surah';

  @override
  String get quranNoAudio =>
      'No sound for this part: connect to Wi-Fi or download the voice (OK → Voices)';

  @override
  String get quranCredit =>
      'Translation: Saheeh International · Quran text and word timings: quran.com';

  @override
  String get quranStarting => 'Opening the Quran…';

  @override
  String get quranTapForSound =>
      'Press OK or tap the screen to start the sound';

  @override
  String get quranPause => 'Quran: pause (▲)';

  @override
  String get quranResume => 'Quran: resume (▲)';

  @override
  String get quranRestart => 'Read the passage from the start';

  @override
  String get quranPaused => 'Press ▲ or ▶ to start';

  @override
  String get quranMenuTitle => 'Quran';

  @override
  String get openSettings => 'Settings…';

  @override
  String get barPreviousDesign => 'Previous screen design';

  @override
  String get barNextDesign => 'Next screen design';

  @override
  String get barPreviousAyah => 'Previous ayah';

  @override
  String get barNextAyah => 'Next ayah';

  @override
  String get barVolumeDown => 'Volume down';

  @override
  String get barVolumeUp => 'Volume up';

  @override
  String get barShowControls => 'Show controls';

  @override
  String get modeToQuran => 'Switch to Quran mode';

  @override
  String get modeToTimes => 'Back to prayer times';

  @override
  String get hintToQuran => 'OK → Quran';

  @override
  String get hintToTimes => 'OK → Prayer times';

  @override
  String get barModeQuran => 'Quran';

  @override
  String get barModeTimes => 'Prayer times';

  @override
  String get quranVoices => 'Voices (download / delete)';

  @override
  String get quranVoicesTitle => 'Voices';

  @override
  String voiceInApp(Object name) {
    return '$name · inside the app';
  }

  @override
  String voiceChoose(Object name) {
    return '$name · listen to this';
  }

  @override
  String voiceDownload(Object name, Object size) {
    return '$name · download ($size)';
  }

  @override
  String voiceDownloadUnknown(Object name) {
    return '$name · download';
  }

  @override
  String voiceDownloading(Object name, Object done, Object total) {
    return '$name · downloading $done/$total · stop';
  }

  @override
  String voiceDownloaded(Object name, Object size) {
    return '$name · downloaded ($size) · delete';
  }

  @override
  String voicePartial(Object name, Object done, Object total) {
    return '$name · $done/$total downloaded · continue';
  }

  @override
  String voiceConfirmDelete(Object name) {
    return '$name · delete? OK = yes';
  }

  @override
  String voiceError(Object name) {
    return '$name · download failed (internet?) · retry';
  }

  @override
  String voiceNotice(Object name, Object done, Object total) {
    return 'Downloading voice · $name $done/$total';
  }

  @override
  String voicesHint(Object name) {
    return 'Chosen voice: $name. Downloaded voices play without internet; deleting frees space.';
  }

  @override
  String get back => 'Back';

  @override
  String quranOfferDownload(Object size) {
    return 'To listen without internet, download the voice $size · OK → Voices';
  }

  @override
  String quranChooseAyah(Object surah) {
    return '$surah: start from which ayah?';
  }

  @override
  String get quranAyahs => 'Ayahs';

  @override
  String get quranLoading => 'Loading the sound…';

  @override
  String voiceOnline(Object name) {
    return '$name · plays online';
  }

  @override
  String get quranReadersTitle => 'Reciter';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get locating => 'Finding your location…';

  @override
  String locationSame(String place) {
    return 'The district nearest to you is already chosen: $place';
  }

  @override
  String get locationDenied =>
      'Location permission was not given. You can choose the province and district in the menu.';

  @override
  String get locationOff =>
      'Location is off. Turn it on in the phone\'s settings or choose the district in the menu.';

  @override
  String get locationFailed =>
      'Could not get your location. You can choose the province and district in the menu.';

  @override
  String get locationOutside =>
      'No Diyanet place is near your location. Choose the city in the menu.';

  @override
  String get updatePermissionNoticeTouch =>
      'New version available · allow installing in Settings';

  @override
  String get quranNoAudioTouch =>
      'No sound for this part: connect to the internet or download the voice (Quran menu → Voices)';

  @override
  String get quranTapForSoundTouch => 'Tap the screen to start the sound';

  @override
  String get quranPauseTouch => 'Quran: pause';

  @override
  String get quranResumeTouch => 'Quran: resume';

  @override
  String get quranPausedTouch => 'Tap ▶ to start';

  @override
  String get modeToQuranTouch => 'Switch to Quran mode';

  @override
  String voiceConfirmDeleteTouch(String name) {
    return '$name · delete? Tap again = yes';
  }

  @override
  String quranOfferDownloadTouch(String size) {
    return 'To listen without internet, download the voice $size · Quran menu → Voices';
  }

  @override
  String background(String name) {
    return 'Background: $name';
  }

  @override
  String get backgroundSky => 'Sky (default)';

  @override
  String get backgroundPhoto => 'Photo';

  @override
  String get backgroundsTitle => 'Background';

  @override
  String get backgroundDefault => 'Default';

  @override
  String get backgroundMosques => 'Mosques';

  @override
  String get backgroundInteriors => 'Mosque interiors';

  @override
  String get backgroundNature => 'Nature';

  @override
  String get backgroundHaram => 'Mecca and Medina';

  @override
  String get backgroundOther => 'Other';

  @override
  String get backgroundManage => 'Downloads';

  @override
  String get backgroundsClear => 'Delete downloaded backgrounds';

  @override
  String get backgroundsLoading =>
      'Getting the photo list… (needs the internet)';

  @override
  String backgroundDownloading(String name) {
    return 'Downloading $name…';
  }

  @override
  String backgroundFailed(String name) {
    return 'Could not download $name: check the internet connection.';
  }

  @override
  String get backgroundsCleared => 'Downloaded backgrounds deleted.';

  @override
  String get backgroundsUpdate => 'Update photos';

  @override
  String backgroundsDownloading(int done, int total) {
    return 'Downloading photos: $done / $total';
  }

  @override
  String backgroundsReady(int total) {
    return 'All $total photos are on this device; they open without the internet.';
  }

  @override
  String backgroundsPartly(int done, int total) {
    return '$done / $total photos are on this device. Connect to the internet and choose \"Update photos\" for the rest.';
  }

  @override
  String quranVolume(int percent) {
    return 'Volume: $percent%';
  }

  @override
  String get quranStartOnTv => 'Start the Quran (Quran screen)';

  @override
  String get quranStopOnTv => 'Stop the Quran (back to the times)';

  @override
  String quranSpeed(String speed) {
    return 'Reading speed: $speed';
  }

  @override
  String get speedHalf => '0.5×';

  @override
  String get speedSlow => '0.75×';

  @override
  String get speedNormal => '1×';

  @override
  String get speedBrisk => '1.25×';

  @override
  String get speedFast => '1.5×';

  @override
  String get speedTwice => '2×';

  @override
  String quranRepeat(String mode) {
    return 'Repeat: $mode';
  }

  @override
  String get repeatOff => 'None, stops at the end';

  @override
  String get repeatAyah => 'Each ayah, then the next';

  @override
  String repeatRange(int from, int to) {
    return 'Ayahs $from–$to';
  }

  @override
  String get repeatAll => 'All of it, again from the start';

  @override
  String quranRepeatTimes(String times) {
    return 'How many times: $times';
  }

  @override
  String get repeatEndless => 'Endless';

  @override
  String repeatTimesValue(int count) {
    return '$count times';
  }

  @override
  String quranRepeatGap(String gap) {
    return 'Silence before a repeat: $gap';
  }

  @override
  String get repeatGapNone => 'None';

  @override
  String repeatGapValue(int seconds) {
    return '$seconds s';
  }

  @override
  String quranRangeEnd(int ayah) {
    return 'Range ends at ayah $ayah';
  }

  @override
  String get quranRangeHere => 'Start the range at the ayah being read';

  @override
  String get designAnnouncement => 'Announcement';

  @override
  String get announcementMenu => 'Write an announcement…';

  @override
  String get announcementHint =>
      'Write the announcement to show to the congregation…';

  @override
  String get announcementSave => 'Save and show on screen';

  @override
  String get announcementRemove => 'Remove the announcement';

  @override
  String get announcementPhoneNote =>
      'Paired phones can write it too: Menu › Settings › Phones.';

  @override
  String get announcementNone => 'No announcement yet · Menu › Announcement';

  @override
  String announcementLimit(int lines, int chars) {
    return 'At most $lines lines, $chars characters.';
  }

  @override
  String get phonesMenu => 'Phones…';

  @override
  String get phonesTitle => 'Manage from a phone';

  @override
  String get phonesStep1 => '1. Install the Prayer Times app on the phone.';

  @override
  String get phonesStep2 =>
      '2. In the app on the phone choose Manage a TV… › “Scan the TV\'s code” and point the camera at this code.';

  @override
  String get phonesStep3 =>
      '3. Choose Accept only if the phone shows the same code as here; otherwise Decline.';

  @override
  String get phonesSecure =>
      'The link is end-to-end encrypted: only phones you accept can change settings, and not even the server in between can read them.';

  @override
  String phonesExpires(int minutes) {
    return 'This code works for $minutes minutes.';
  }

  @override
  String get phonesExpired => 'The code has expired.';

  @override
  String get phonesOffline => 'The TV must be online to pair a phone.';

  @override
  String get phonesNewCode => 'Show a new code';

  @override
  String get phonesWaiting => 'Phones waiting';

  @override
  String get phonesPaired => 'Paired phones';

  @override
  String get phonesNone => 'No phone is paired yet.';

  @override
  String phoneCode(String code) {
    return 'Phone · code $code';
  }

  @override
  String get phoneAccept => 'Accept';

  @override
  String get phoneDecline => 'Decline';

  @override
  String get phoneRemove => 'Remove';

  @override
  String get tvsMenu => 'Manage a TV…';

  @override
  String get tvsTitle => 'Your TVs';

  @override
  String get tvsNone => 'No TV added yet.';

  @override
  String get tvsHowTo =>
      'On the TV open Menu › Settings › Phones, then read the code it shows with the “Scan the TV\'s code” button below. Only scan a code you see on your own TV.';

  @override
  String get tvsPaste => 'Or paste the TV\'s code here';

  @override
  String get tvsAdd => 'Add';

  @override
  String get tvsBadLink => 'This is not a TV\'s code.';

  @override
  String get tvsOffline => 'Couldn\'t connect; try again.';

  @override
  String get tvsScan => 'Scan the TV\'s code';

  @override
  String get tvsNoCamera =>
      'The camera couldn\'t open. Allow the camera for the app, or wait a few seconds and try again; you can also paste the TV\'s code.';

  @override
  String tvsSent(String code) {
    return 'Request sent. Choose Accept on the TV when it shows code $code.';
  }

  @override
  String tvWaiting(String code) {
    return 'Waiting for the TV · code $code';
  }

  @override
  String get tvLinked => 'Linked';

  @override
  String get tvRemoved => 'This TV removed the phone.';

  @override
  String get tvForget => 'Remove from the list';

  @override
  String get tvRefresh => 'Refresh';

  @override
  String get tvUnnamed => 'TV';

  @override
  String get tvName => 'Name';

  @override
  String get tvNameHint => 'e.g. Mosque, lower floor';

  @override
  String get tvNameSave => 'Save';

  @override
  String get tvBusy => 'Sent · waiting for the TV to show it…';

  @override
  String get tvSendFailed => 'Couldn\'t send; check the internet connection.';

  @override
  String get tvNeverHeard =>
      'The TV hasn\'t reported yet; choose Refresh in a moment.';

  @override
  String get tvForgetSure => 'Tap again to remove';

  @override
  String get manageGeneral => 'General';

  @override
  String get manageLook => 'Look';

  @override
  String get managePrayer => 'Times and place';

  @override
  String get manageQuran => 'Quran and sound';

  @override
  String get manageDone => 'Done on the TV.';

  @override
  String quranScreen(String name) {
    return 'Quran screen: $name';
  }

  @override
  String get designAyah => 'Verse of the day';

  @override
  String get designHadith => 'Hadith of the day';

  @override
  String slideshowMenu(String state) {
    return 'Slideshow: $state';
  }

  @override
  String get slideshowTitle => 'Slideshow';

  @override
  String get slideshowOffNote =>
      'While off, the TV shows the one screen you chose.';

  @override
  String get slideshowOnNote =>
      'While on, the TV shows the screens below in turn.';

  @override
  String get slideshowScreens => 'Screens to add';

  @override
  String get slideshowOrder => 'Order';

  @override
  String slideshowRound(String time) {
    return 'One round: $time';
  }

  @override
  String get slideshowEmpty =>
      'No slides yet. Choose one of the screens to add.';

  @override
  String slideshowSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get slideshowDuration => 'Duration';

  @override
  String get slideshowUp => 'Move up';

  @override
  String get slideshowDown => 'Move down';

  @override
  String get slideshowRemove => 'Remove';

  @override
  String get slideshowSave => 'Save and apply';

  @override
  String slideshowFull(int count) {
    return 'At most $count slides.';
  }

  @override
  String get slideshowSelected => 'Selected slide';

  @override
  String get slideshowPick => 'Choose a slide in the order to edit it.';

  @override
  String get slideshowNeedsText => 'Shown once there is an announcement.';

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
    return '$minutes min $seconds s';
  }

  @override
  String slideshowMinutesOnly(int minutes) {
    return '$minutes min';
  }

  @override
  String nightRest(String state) {
    return 'Night rest: $state';
  }

  @override
  String nightRestScreen(String time) {
    return 'Resting · the screen comes back by itself at $time.\nPress any key on the remote to bring it back now.';
  }

  @override
  String get screenNightRest => 'On, rests at night';

  @override
  String get screenBothRest => 'On, rests at night and mid-morning';

  @override
  String get screenMorningRest => 'On, rests mid-morning';

  @override
  String morningRest(String state) {
    return 'Mid-morning rest: $state';
  }

  @override
  String get tvHeard => 'Got the TV\'s latest state.';

  @override
  String get tvNotHeard =>
      'Couldn\'t reach the TV; check the internet connection.';

  @override
  String get tvAsking => 'Asking the TV…';

  @override
  String get tvOnline => '● Online';

  @override
  String get tvOffline => '○ Offline';

  @override
  String tvOfflineSince(String time) {
    return '○ Offline · last seen: $time';
  }

  @override
  String get tvOfflineWhy =>
      'The TV is off or resting, another app is open on it, or it has no internet. What you send is shown when it is back.';

  @override
  String get tvChecking => 'Checking whether it is online…';

  @override
  String get tvNotChecked => 'Couldn\'t check whether it is online.';

  @override
  String get designWeather => 'Weather';

  @override
  String get slideshowNeedsForecast =>
      'Needs the internet; skipped while there is no current forecast.';

  @override
  String get weatherNone => 'The forecast appears here once the TV is online.';

  @override
  String get weatherToday => 'Today';

  @override
  String weatherHigh(int degrees) {
    return 'High $degrees°';
  }

  @override
  String weatherLow(int degrees) {
    return 'Low $degrees°';
  }

  @override
  String weatherRain(int percent) {
    return 'Chance of rain $percent%';
  }

  @override
  String weatherRainShort(int percent) {
    return '$percent%';
  }

  @override
  String get weatherSource => 'Weather data by Open-Meteo.com';

  @override
  String get skyClear => 'Clear';

  @override
  String get skyPartly => 'Partly cloudy';

  @override
  String get skyCloudy => 'Cloudy';

  @override
  String get skyFog => 'Fog';

  @override
  String get skyDrizzle => 'Drizzle';

  @override
  String get skyRain => 'Rain';

  @override
  String get skySnow => 'Snow';

  @override
  String get skyStorm => 'Thunderstorm';
}
