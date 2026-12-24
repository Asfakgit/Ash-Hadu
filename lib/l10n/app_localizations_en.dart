// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Ash Hadu';

  @override
  String get tabHome => 'Home';

  @override
  String get tabPrayer => 'Prayer';

  @override
  String get tabDhikr => 'Dhikr';

  @override
  String get tabFriday => 'Friday';

  @override
  String get tabSettings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'Phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get textSize => 'Text size';

  @override
  String get arabicTextSize => 'Arabic';

  @override
  String get appTextSize => 'Malayalam and English';

  @override
  String get licences => 'Licences';

  @override
  String get fajr => 'Fajr';

  @override
  String get sunrise => 'Sunrise';

  @override
  String get dhuhr => 'Dhuhr';

  @override
  String get asr => 'Asr';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Isha';

  @override
  String get nextPrayer => 'Next';

  @override
  String get location => 'Location';

  @override
  String get chooseLocation => 'Choose a location';

  @override
  String get chooseLocationWhy =>
      'Your location is needed to calculate prayer times. It is kept only on this phone.';

  @override
  String get useGps => 'Find my location (GPS)';

  @override
  String get findingLocation => 'Finding your location…';

  @override
  String get searchTown => 'Search towns';

  @override
  String get noTownFound => 'No town found';

  @override
  String nearTown(String town) {
    return 'Near $town';
  }

  @override
  String get myLocation => 'My location';

  @override
  String get locationServiceOff =>
      'Location is turned off on this phone. Turn it on, or choose a town.';

  @override
  String get locationDenied =>
      'Location permission was not given. You can choose a town instead.';

  @override
  String get locationNotFound =>
      'Your location could not be found. Try again, or choose a town.';

  @override
  String get openPhoneSettings => 'Phone settings';

  @override
  String get prayerSettings => 'Prayer time settings';

  @override
  String get method => 'Calculation method';

  @override
  String get asrMethod => 'Asr time';

  @override
  String get asrShafi => 'Shafi';

  @override
  String get asrHanafi => 'Hanafi';

  @override
  String get adjustments => 'Adjustments (minutes)';

  @override
  String get adjustmentsWhy =>
      'Add or remove minutes to match your masjid\'s timetable.';

  @override
  String minutesValue(String minutes) {
    return '$minutes min';
  }

  @override
  String increase(String name) {
    return '$name: later';
  }

  @override
  String decrease(String name) {
    return '$name: earlier';
  }

  @override
  String get methodKarachi => 'University of Islamic Sciences, Karachi';

  @override
  String get methodMwl => 'Muslim World League';

  @override
  String get methodEgyptian => 'Egyptian General Authority of Survey';

  @override
  String get methodGulf => 'Gulf Region';

  @override
  String get methodDubai => 'Dubai';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodIsna => 'North America (ISNA)';

  @override
  String get methodMoonsighting => 'Moonsighting Committee';

  @override
  String get methodSingapore => 'Singapore';

  @override
  String get methodTurkiye => 'Türkiye (Diyanet)';

  @override
  String get adhan => 'Adhan';

  @override
  String get iqamah => 'Iqamah';

  @override
  String get jumuah => 'Jumu\'ah';

  @override
  String get khutbah => 'Khutbah';

  @override
  String get jumuahPrayer => 'Jumu\'ah prayer';

  @override
  String get masjids => 'Masjids';

  @override
  String get addMasjid => 'Add masjid';

  @override
  String get editMasjid => 'Edit masjid';

  @override
  String get addMasjidWhy => 'Add your masjid to see iqamah times.';

  @override
  String get masjidName => 'Masjid name';

  @override
  String get nameRequired => 'Enter the masjid\'s name';

  @override
  String get afterAdhan => 'After adhan';

  @override
  String get fixedTime => 'Fixed time';

  @override
  String minutesAfter(int minutes) {
    return '$minutes min';
  }

  @override
  String moreMinutes(String name) {
    return '$name: one minute more';
  }

  @override
  String fewerMinutes(String name) {
    return '$name: one minute less';
  }

  @override
  String todayAt(String time) {
    return 'Today $time';
  }

  @override
  String beforeAdhan(String time) {
    return 'This is before today\'s adhan ($time)';
  }

  @override
  String get iqamahBeforeAdhan =>
      'An iqamah time is before the adhan. Update the masjid\'s times.';

  @override
  String get khutbahOrder => 'The khutbah must be before the prayer';

  @override
  String get notSet => 'Not set';

  @override
  String get clear => 'Clear';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String deleteMasjid(String name) {
    return 'Delete $name?';
  }

  @override
  String get discardChanges => 'Discard your changes?';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get chooseTime => 'Choose a time';

  @override
  String get hour => 'Hour';

  @override
  String get minute => 'Minute';

  @override
  String get invalidTime => 'Enter a valid time';

  @override
  String get methodUmmAlQura => 'Umm al-Qura University, Makkah';

  @override
  String get hijriMonths =>
      'Muharram|Safar|Rabi al-Awwal|Rabi al-Akhir|Jumada al-Ula|Jumada al-Akhirah|Rajab|Sha\'ban|Ramadan|Shawwal|Dhul-Qa\'dah|Dhul-Hijjah';

  @override
  String hijriFormat(int day, String month, int year) {
    return '$day $month $year';
  }

  @override
  String get hijriDate => 'Hijri date';

  @override
  String get hijriWhy => 'Change the date to match the local moon sighting.';

  @override
  String get hijriEarlier => 'One day earlier';

  @override
  String get hijriLater => 'One day later';

  @override
  String daysValue(String days) {
    return '$days days';
  }

  @override
  String get timeLeft => 'Time left';

  @override
  String get todayIsFriday => 'Today is Friday';

  @override
  String get openFriday => 'Open the Friday page';

  @override
  String get monthlyTimetable => 'Monthly timetable';

  @override
  String get sunriseShort => 'Sunrise';

  @override
  String get dateColumn => 'Date';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get currentMonth => 'This month';

  @override
  String get alerts => 'Alerts';

  @override
  String get adhanAlerts => 'Adhan alerts';

  @override
  String get iqamahReminders => 'Iqamah reminders';

  @override
  String get reminderBefore => 'Before iqamah';

  @override
  String get khutbahReminderNote =>
      'On Fridays the reminder comes before the khutbah, if you have set its time.';

  @override
  String get modeAdhan => 'Adhan sound';

  @override
  String get modeIqamah => 'Iqamah sound';

  @override
  String get modeTone => 'Short tone';

  @override
  String get modeVibrate => 'Vibrate';

  @override
  String get modeSilent => 'Silent';

  @override
  String get modeOff => 'Off';

  @override
  String get adhanVoice => 'Adhan voice';

  @override
  String get iqamahVoice => 'Iqamah voice';

  @override
  String get wordsTakbir => 'Allahu akbar, Allahu akbar';

  @override
  String get wordsHayya => 'Hayya \'alas-salah, hayya \'alal-falah';

  @override
  String get wordsQadQamat => 'Qad qamatis-salah';

  @override
  String get morningDhikr => 'Morning dhikr';

  @override
  String get eveningDhikr => 'Evening dhikr';

  @override
  String get todayTimes => 'Today\'s times';

  @override
  String playSound(String name) {
    return 'Play $name';
  }

  @override
  String get changeSounds => 'Change sounds in phone settings';

  @override
  String get alertsMissing => 'Alerts late or missing?';

  @override
  String get alertsMissingHelp =>
      'Some phones hold back alerts to save battery. In the phone\'s settings, set this app\'s battery use to \"Unrestricted\".';

  @override
  String get notificationsOff =>
      'Notifications are not allowed, so no alerts can be shown.';

  @override
  String get allowNotifications => 'Allow notifications';

  @override
  String get exactTimeOff =>
      'Exact alarms are not allowed, so alerts may come late.';

  @override
  String get allowExactTime => 'Allow exact time';

  @override
  String get alertsAreOff => 'Prayer alerts are off';

  @override
  String get alertsMayBeLate => 'Alerts may come late';

  @override
  String get tapToTurnOn => 'Tap here to fix this';

  @override
  String get hide => 'Hide';

  @override
  String adhanAlert(String prayer, String time) {
    return '$prayer adhan: $time';
  }

  @override
  String iqamahAlert(String prayer, String time) {
    return '$prayer iqamah: $time';
  }

  @override
  String khutbahAlert(String time) {
    return 'Khutbah: $time';
  }

  @override
  String get renewAlert => 'Open the app to keep getting alerts';

  @override
  String get renewAlertBody => 'You have not opened the app for a while.';

  @override
  String get dhikrMorning => 'Morning';

  @override
  String get dhikrEvening => 'Evening';

  @override
  String get dhikrAfterPrayer => 'After prayer';

  @override
  String get dhikrBeforeSleep => 'Before sleep';

  @override
  String get dhikrDaily => 'Daily duas';

  @override
  String get favourites => 'Favourites';

  @override
  String get noFavourites => 'Tap the star on an item to add it here.';

  @override
  String get addFavourite => 'Add to favourites';

  @override
  String get removeFavourite => 'Remove from favourites';

  @override
  String get tasbih => 'Tasbih counter';

  @override
  String get tapToCount => 'Tap to count';

  @override
  String get target => 'Target';

  @override
  String get noTarget => 'None';

  @override
  String rounds(int count) {
    return 'Rounds: $count';
  }

  @override
  String get reset => 'Start again';

  @override
  String get undo => 'Undo';

  @override
  String get counterReset => 'Counter set to zero';

  @override
  String todayProgress(int done, int total) {
    return 'Today: $done/$total';
  }

  @override
  String get done => 'Done';

  @override
  String source(String source) {
    return 'Source: $source';
  }

  @override
  String get unverified => 'Unverified content. Hidden in release versions.';

  @override
  String get dhikrSoon => 'Verified dhikr will be added soon.';

  @override
  String get fridayChecklist => 'Friday checklist';

  @override
  String get taskGhusl => 'Ghusl';

  @override
  String get taskClothes => 'Wear clean clothes';

  @override
  String get taskEarly => 'Go early to the masjid';

  @override
  String get taskKahf => 'Recite Surah Al-Kahf';

  @override
  String get taskSalawat => 'Say salawat';

  @override
  String get taskDua => 'Make dua in the hour of acceptance';

  @override
  String get fridayReminder => 'Friday morning reminder';

  @override
  String get fridayAlertBody => 'Tap to see today\'s checklist.';

  @override
  String get hadithsSoon => 'Verified hadiths will be added soon.';

  @override
  String get shareImage => 'Share as image';

  @override
  String get share => 'Share';

  @override
  String get shareFailed => 'Could not share.';

  @override
  String get alertsOnlyOnPhone =>
      'Alerts work only in the phone app, not on this website.';
}
