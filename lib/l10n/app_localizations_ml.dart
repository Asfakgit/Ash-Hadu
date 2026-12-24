// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appName => 'Ash Hadu';

  @override
  String get tabHome => 'ഹോം';

  @override
  String get tabPrayer => 'നമസ്കാരം';

  @override
  String get tabDhikr => 'ദിക്ർ';

  @override
  String get tabFriday => 'വെള്ളിയാഴ്ച';

  @override
  String get tabSettings => 'ക്രമീകരണം';

  @override
  String get language => 'ഭാഷ';

  @override
  String get theme => 'തീം';

  @override
  String get themeSystem => 'ഫോൺ';

  @override
  String get themeLight => 'ലൈറ്റ്';

  @override
  String get themeDark => 'ഡാർക്ക്';

  @override
  String get textSize => 'അക്ഷര വലുപ്പം';

  @override
  String get arabicTextSize => 'അറബി';

  @override
  String get appTextSize => 'മലയാളം';

  @override
  String get licences => 'ലൈസൻസുകൾ';

  @override
  String get fajr => 'സുബ്ഹ്';

  @override
  String get sunrise => 'സൂര്യോദയം';

  @override
  String get dhuhr => 'ളുഹ്ർ';

  @override
  String get asr => 'അസ്ർ';

  @override
  String get maghrib => 'മഗ്‌രിബ്';

  @override
  String get isha => 'ഇശാഅ്';

  @override
  String get nextPrayer => 'അടുത്തത്';

  @override
  String get location => 'സ്ഥലം';

  @override
  String get chooseLocation => 'സ്ഥലം തിരഞ്ഞെടുക്കുക';

  @override
  String get chooseLocationWhy =>
      'നമസ്കാര സമയം കണക്കാക്കാൻ നിങ്ങളുടെ സ്ഥലം വേണം. ഇത് ഫോണിൽ മാത്രം സൂക്ഷിക്കും.';

  @override
  String get useGps => 'എന്റെ സ്ഥലം കണ്ടെത്തുക (GPS)';

  @override
  String get findingLocation => 'സ്ഥലം കണ്ടെത്തുന്നു…';

  @override
  String get searchTown => 'പട്ടണം തിരയുക';

  @override
  String get noTownFound => 'പട്ടണം കണ്ടെത്തിയില്ല';

  @override
  String nearTown(String town) {
    return '$town (സമീപം)';
  }

  @override
  String get myLocation => 'എന്റെ സ്ഥലം';

  @override
  String get locationServiceOff =>
      'ഫോണിലെ ലൊക്കേഷൻ ഓഫാണ്. അത് ഓണാക്കുക, അല്ലെങ്കിൽ പട്ടണം തിരഞ്ഞെടുക്കുക.';

  @override
  String get locationDenied =>
      'ലൊക്കേഷൻ അനുമതി ലഭിച്ചില്ല. പട്ടണം തിരഞ്ഞെടുക്കാം.';

  @override
  String get locationNotFound =>
      'സ്ഥലം കണ്ടെത്താനായില്ല. വീണ്ടും ശ്രമിക്കുക, അല്ലെങ്കിൽ പട്ടണം തിരഞ്ഞെടുക്കുക.';

  @override
  String get openPhoneSettings => 'ഫോൺ ക്രമീകരണം';

  @override
  String get prayerSettings => 'നമസ്കാര സമയ ക്രമീകരണം';

  @override
  String get method => 'കണക്കാക്കുന്ന രീതി';

  @override
  String get asrMethod => 'അസ്ർ സമയം';

  @override
  String get asrShafi => 'ശാഫിഈ';

  @override
  String get asrHanafi => 'ഹനഫി';

  @override
  String get adjustments => 'സമയ മാറ്റം (മിനിറ്റ്)';

  @override
  String get adjustmentsWhy =>
      'നിങ്ങളുടെ മസ്ജിദിലെ സമയവുമായി ഒത്തുപോകാൻ മിനിറ്റുകൾ കൂട്ടുകയോ കുറയ്ക്കുകയോ ചെയ്യുക.';

  @override
  String minutesValue(String minutes) {
    return '$minutes മി.';
  }

  @override
  String increase(String name) {
    return '$name: കൂട്ടുക';
  }

  @override
  String decrease(String name) {
    return '$name: കുറയ്ക്കുക';
  }

  @override
  String get methodKarachi => 'ഇസ്‌ലാമിക് സയൻസസ് യൂണിവേഴ്സിറ്റി, കറാച്ചി';

  @override
  String get methodMwl => 'മുസ്‌ലിം വേൾഡ് ലീഗ്';

  @override
  String get methodEgyptian => 'ഈജിപ്ഷ്യൻ സർവേ അതോറിറ്റി';

  @override
  String get methodGulf => 'ഗൾഫ് മേഖല';

  @override
  String get methodDubai => 'ദുബായ്';

  @override
  String get methodKuwait => 'കുവൈത്ത്';

  @override
  String get methodQatar => 'ഖത്തർ';

  @override
  String get methodIsna => 'വടക്കേ അമേരിക്ക (ISNA)';

  @override
  String get methodMoonsighting => 'മൂൺസൈറ്റിംഗ് കമ്മിറ്റി';

  @override
  String get methodSingapore => 'സിംഗപ്പൂർ';

  @override
  String get methodTurkiye => 'തുർക്കി (ദിയാനത്)';

  @override
  String get adhan => 'ബാങ്ക്';

  @override
  String get iqamah => 'ഇഖാമത്ത്';

  @override
  String get jumuah => 'ജുമുഅ';

  @override
  String get khutbah => 'ഖുതുബ';

  @override
  String get jumuahPrayer => 'ജുമുഅ നമസ്കാരം';

  @override
  String get masjids => 'മസ്ജിദുകൾ';

  @override
  String get addMasjid => 'മസ്ജിദ് ചേർക്കുക';

  @override
  String get editMasjid => 'മസ്ജിദ് തിരുത്തുക';

  @override
  String get addMasjidWhy => 'ഇഖാമത്ത് സമയം കാണാൻ നിങ്ങളുടെ മസ്ജിദ് ചേർക്കുക.';

  @override
  String get masjidName => 'മസ്ജിദിന്റെ പേര്';

  @override
  String get nameRequired => 'മസ്ജിദിന്റെ പേര് നൽകുക';

  @override
  String get afterAdhan => 'ബാങ്കിന് ശേഷം';

  @override
  String get fixedTime => 'നിശ്ചിത സമയം';

  @override
  String minutesAfter(int minutes) {
    return '$minutes മിനിറ്റ്';
  }

  @override
  String moreMinutes(String name) {
    return '$name: ഒരു മിനിറ്റ് കൂട്ടുക';
  }

  @override
  String fewerMinutes(String name) {
    return '$name: ഒരു മിനിറ്റ് കുറയ്ക്കുക';
  }

  @override
  String todayAt(String time) {
    return 'ഇന്ന് $time';
  }

  @override
  String beforeAdhan(String time) {
    return 'ഇന്നത്തെ ബാങ്കിന് ($time) മുമ്പാണ് ഈ സമയം';
  }

  @override
  String get iqamahBeforeAdhan =>
      'ഇഖാമത്ത് സമയം ബാങ്കിന് മുമ്പാണ്. മസ്ജിദിലെ സമയം പുതുക്കുക.';

  @override
  String get khutbahOrder => 'ഖുതുബ നമസ്കാരത്തിന് മുമ്പായിരിക്കണം';

  @override
  String get notSet => 'നൽകിയിട്ടില്ല';

  @override
  String get clear => 'മായ്ക്കുക';

  @override
  String get save => 'സേവ് ചെയ്യുക';

  @override
  String get delete => 'ഇല്ലാതാക്കുക';

  @override
  String get cancel => 'റദ്ദാക്കുക';

  @override
  String get ok => 'ശരി';

  @override
  String deleteMasjid(String name) {
    return '$name ഇല്ലാതാക്കണോ?';
  }

  @override
  String get discardChanges => 'മാറ്റങ്ങൾ ഉപേക്ഷിക്കണോ?';

  @override
  String get discard => 'ഉപേക്ഷിക്കുക';

  @override
  String get keepEditing => 'തിരുത്തൽ തുടരുക';

  @override
  String get chooseTime => 'സമയം തിരഞ്ഞെടുക്കുക';

  @override
  String get hour => 'മണിക്കൂർ';

  @override
  String get minute => 'മിനിറ്റ്';

  @override
  String get invalidTime => 'ശരിയായ സമയം നൽകുക';

  @override
  String get methodUmmAlQura => 'ഉമ്മുൽ ഖുറാ യൂണിവേഴ്സിറ്റി, മക്ക';

  @override
  String get hijriMonths =>
      'മുഹർറം|സഫർ|റബീഉൽ അവ്വൽ|റബീഉൽ ആഖിർ|ജുമാദുൽ ഊലാ|ജുമാദുൽ ആഖിറ|റജബ്|ശഅ്ബാൻ|റമദാൻ|ശവ്വാൽ|ദുൽഖഅ്ദ്|ദുൽഹിജ്ജ';

  @override
  String hijriFormat(int day, String month, int year) {
    return '$day $month $year';
  }

  @override
  String get hijriDate => 'ഹിജ്റ തീയതി';

  @override
  String get hijriWhy => 'നാട്ടിലെ മാസപ്പിറവി അനുസരിച്ച് തീയതി മാറ്റുക.';

  @override
  String get hijriEarlier => 'ഒരു ദിവസം കുറയ്ക്കുക';

  @override
  String get hijriLater => 'ഒരു ദിവസം കൂട്ടുക';

  @override
  String daysValue(String days) {
    return '$days ദിവസം';
  }

  @override
  String get timeLeft => 'ബാക്കി സമയം';

  @override
  String get todayIsFriday => 'ഇന്ന് വെള്ളിയാഴ്ച';

  @override
  String get openFriday => 'വെള്ളിയാഴ്ച പേജ് തുറക്കുക';

  @override
  String get monthlyTimetable => 'മാസത്തെ സമയപ്പട്ടിക';

  @override
  String get sunriseShort => 'ഉദയം';

  @override
  String get dateColumn => 'തീയതി';

  @override
  String get previousMonth => 'മുൻ മാസം';

  @override
  String get nextMonth => 'അടുത്ത മാസം';

  @override
  String get currentMonth => 'ഈ മാസം';

  @override
  String get alerts => 'അറിയിപ്പുകൾ';

  @override
  String get adhanAlerts => 'ബാങ്ക് അറിയിപ്പ്';

  @override
  String get iqamahReminders => 'ഇഖാമത്ത് ഓർമ്മപ്പെടുത്തൽ';

  @override
  String get reminderBefore => 'ഇഖാമത്തിന് മുമ്പ്';

  @override
  String get khutbahReminderNote =>
      'വെള്ളിയാഴ്ച, ഖുതുബ സമയം നൽകിയിട്ടുണ്ടെങ്കിൽ ഓർമ്മപ്പെടുത്തൽ ഖുതുബയ്ക്ക് മുമ്പായിരിക്കും.';

  @override
  String get modeAdhan => 'ബാങ്ക് ശബ്ദം';

  @override
  String get modeIqamah => 'ഇഖാമത്ത് ശബ്ദം';

  @override
  String get modeTone => 'ചെറിയ ശബ്ദം';

  @override
  String get modeVibrate => 'വൈബ്രേഷൻ';

  @override
  String get modeSilent => 'നിശ്ശബ്ദം';

  @override
  String get modeOff => 'വേണ്ട';

  @override
  String get adhanVoice => 'ബാങ്കിന്റെ ശബ്ദം';

  @override
  String get iqamahVoice => 'ഇഖാമത്തിന്റെ ശബ്ദം';

  @override
  String get wordsTakbir => 'അല്ലാഹു അക്ബർ, അല്ലാഹു അക്ബർ';

  @override
  String get wordsHayya => 'ഹയ്യ അലസ്സ്വലാഹ്, ഹയ്യ അലൽ ഫലാഹ്';

  @override
  String get wordsQadQamat => 'ഖദ് ഖാമതിസ്സ്വലാഹ്';

  @override
  String get morningDhikr => 'രാവിലത്തെ ദിക്ർ';

  @override
  String get eveningDhikr => 'വൈകുന്നേരത്തെ ദിക്ർ';

  @override
  String get todayTimes => 'ഇന്നത്തെ സമയങ്ങൾ';

  @override
  String playSound(String name) {
    return '$name കേൾക്കുക';
  }

  @override
  String get changeSounds => 'ഫോണിൽ ശബ്ദം മാറ്റുക';

  @override
  String get alertsMissing => 'അറിയിപ്പ് വൈകുന്നുണ്ടോ?';

  @override
  String get alertsMissingHelp =>
      'ചില ഫോണുകൾ ബാറ്ററി ലാഭിക്കാൻ അറിയിപ്പുകൾ തടയും. ഫോൺ ക്രമീകരണത്തിൽ ഈ ആപ്പിന്റെ ബാറ്ററി ഉപയോഗം \"Unrestricted\" ആക്കുക.';

  @override
  String get notificationsOff =>
      'അറിയിപ്പിന് അനുമതിയില്ല. അനുമതി നൽകാതെ ബാങ്ക് അറിയിപ്പ് വരില്ല.';

  @override
  String get allowNotifications => 'അറിയിപ്പ് അനുവദിക്കുക';

  @override
  String get exactTimeOff =>
      'കൃത്യസമയത്തെ അലാറത്തിന് അനുമതിയില്ല. അറിയിപ്പുകൾ വൈകിയേക്കാം.';

  @override
  String get allowExactTime => 'കൃത്യസമയം അനുവദിക്കുക';

  @override
  String get alertsAreOff => 'ബാങ്ക് അറിയിപ്പ് ഓഫാണ്';

  @override
  String get alertsMayBeLate => 'അറിയിപ്പുകൾ വൈകിയേക്കാം';

  @override
  String get tapToTurnOn => 'ശരിയാക്കാൻ ഇവിടെ തൊടുക';

  @override
  String get hide => 'മറയ്ക്കുക';

  @override
  String adhanAlert(String prayer, String time) {
    return '$prayer ബാങ്ക്: $time';
  }

  @override
  String iqamahAlert(String prayer, String time) {
    return '$prayer ഇഖാമത്ത്: $time';
  }

  @override
  String khutbahAlert(String time) {
    return 'ഖുതുബ: $time';
  }

  @override
  String get renewAlert => 'അറിയിപ്പുകൾ തുടരാൻ ആപ്പ് തുറക്കുക';

  @override
  String get renewAlertBody => 'കുറച്ചുകാലമായി ആപ്പ് തുറന്നിട്ടില്ല.';

  @override
  String get dhikrMorning => 'രാവിലെ';

  @override
  String get dhikrEvening => 'വൈകുന്നേരം';

  @override
  String get dhikrAfterPrayer => 'നമസ്കാര ശേഷം';

  @override
  String get dhikrBeforeSleep => 'ഉറങ്ങുന്നതിന് മുമ്പ്';

  @override
  String get dhikrDaily => 'നിത്യജീവിതത്തിലെ ദുആകൾ';

  @override
  String get favourites => 'ഇഷ്ടപ്പെട്ടവ';

  @override
  String get noFavourites => 'നക്ഷത്രത്തിൽ തൊട്ടാൽ ഇവിടെ ചേർക്കാം.';

  @override
  String get addFavourite => 'ഇഷ്ടപ്പെട്ടവയിൽ ചേർക്കുക';

  @override
  String get removeFavourite => 'ഇഷ്ടപ്പെട്ടവയിൽ നിന്ന് നീക്കുക';

  @override
  String get tasbih => 'തസ്ബീഹ് കൗണ്ടർ';

  @override
  String get tapToCount => 'എണ്ണാൻ തൊടുക';

  @override
  String get target => 'ലക്ഷ്യം';

  @override
  String get noTarget => 'ഇല്ല';

  @override
  String rounds(int count) {
    return 'റൗണ്ട്: $count';
  }

  @override
  String get reset => 'വീണ്ടും തുടങ്ങുക';

  @override
  String get undo => 'തിരികെ';

  @override
  String get counterReset => 'കൗണ്ടർ പൂജ്യമാക്കി';

  @override
  String todayProgress(int done, int total) {
    return 'ഇന്ന്: $done/$total';
  }

  @override
  String get done => 'പൂർത്തിയായി';

  @override
  String source(String source) {
    return 'അവലംബം: $source';
  }

  @override
  String get unverified => 'പരിശോധിക്കാത്ത ഉള്ളടക്കം. റിലീസ് പതിപ്പിൽ കാണില്ല.';

  @override
  String get dhikrSoon => 'പരിശോധിച്ചുറപ്പിച്ച ദിക്റുകൾ ഉടൻ ചേർക്കും.';

  @override
  String get fridayChecklist => 'വെള്ളിയാഴ്ചയിലെ കാര്യങ്ങൾ';

  @override
  String get taskGhusl => 'കുളിക്കുക (ഗുസ്ൽ)';

  @override
  String get taskClothes => 'വൃത്തിയുള്ള വസ്ത്രം ധരിക്കുക';

  @override
  String get taskEarly => 'മസ്ജിദിലേക്ക് നേരത്തെ പോകുക';

  @override
  String get taskKahf => 'സൂറത്തുൽ കഹ്ഫ് ഓതുക';

  @override
  String get taskSalawat => 'സ്വലാത്ത് ചൊല്ലുക';

  @override
  String get taskDua => 'ഉത്തരം ലഭിക്കുന്ന സമയത്ത് ദുആ ചെയ്യുക';

  @override
  String get fridayReminder => 'വെള്ളിയാഴ്ച രാവിലെ ഓർമ്മപ്പെടുത്തൽ';

  @override
  String get fridayAlertBody => 'ഇന്നത്തെ കാര്യങ്ങൾ കാണാൻ തൊടുക.';

  @override
  String get hadithsSoon => 'പരിശോധിച്ചുറപ്പിച്ച ഹദീസുകൾ ഉടൻ ചേർക്കും.';

  @override
  String get shareImage => 'ചിത്രമായി പങ്കിടുക';

  @override
  String get share => 'പങ്കിടുക';

  @override
  String get shareFailed => 'പങ്കിടാൻ കഴിഞ്ഞില്ല.';

  @override
  String get alertsOnlyOnPhone =>
      'അറിയിപ്പുകൾ ഫോണിലെ ആപ്പിൽ മാത്രമേ ലഭിക്കൂ, വെബ്സൈറ്റിൽ ലഭിക്കില്ല.';
}
