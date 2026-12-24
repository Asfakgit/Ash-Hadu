import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ml.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
    Locale('ml'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In ml, this message translates to:
  /// **'Ash Hadu'**
  String get appName;

  /// No description provided for @tabHome.
  ///
  /// In ml, this message translates to:
  /// **'ഹോം'**
  String get tabHome;

  /// No description provided for @tabPrayer.
  ///
  /// In ml, this message translates to:
  /// **'നമസ്കാരം'**
  String get tabPrayer;

  /// No description provided for @tabDhikr.
  ///
  /// In ml, this message translates to:
  /// **'ദിക്ർ'**
  String get tabDhikr;

  /// No description provided for @tabFriday.
  ///
  /// In ml, this message translates to:
  /// **'വെള്ളിയാഴ്ച'**
  String get tabFriday;

  /// No description provided for @tabSettings.
  ///
  /// In ml, this message translates to:
  /// **'ക്രമീകരണം'**
  String get tabSettings;

  /// No description provided for @language.
  ///
  /// In ml, this message translates to:
  /// **'ഭാഷ'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In ml, this message translates to:
  /// **'തീം'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In ml, this message translates to:
  /// **'ഫോൺ'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ml, this message translates to:
  /// **'ലൈറ്റ്'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ml, this message translates to:
  /// **'ഡാർക്ക്'**
  String get themeDark;

  /// No description provided for @textSize.
  ///
  /// In ml, this message translates to:
  /// **'അക്ഷര വലുപ്പം'**
  String get textSize;

  /// No description provided for @arabicTextSize.
  ///
  /// In ml, this message translates to:
  /// **'അറബി'**
  String get arabicTextSize;

  /// No description provided for @appTextSize.
  ///
  /// In ml, this message translates to:
  /// **'മലയാളം'**
  String get appTextSize;

  /// No description provided for @licences.
  ///
  /// In ml, this message translates to:
  /// **'ലൈസൻസുകൾ'**
  String get licences;

  /// No description provided for @fajr.
  ///
  /// In ml, this message translates to:
  /// **'സുബ്ഹ്'**
  String get fajr;

  /// No description provided for @sunrise.
  ///
  /// In ml, this message translates to:
  /// **'സൂര്യോദയം'**
  String get sunrise;

  /// No description provided for @dhuhr.
  ///
  /// In ml, this message translates to:
  /// **'ളുഹ്ർ'**
  String get dhuhr;

  /// No description provided for @asr.
  ///
  /// In ml, this message translates to:
  /// **'അസ്ർ'**
  String get asr;

  /// No description provided for @maghrib.
  ///
  /// In ml, this message translates to:
  /// **'മഗ്‌രിബ്'**
  String get maghrib;

  /// No description provided for @isha.
  ///
  /// In ml, this message translates to:
  /// **'ഇശാഅ്'**
  String get isha;

  /// No description provided for @nextPrayer.
  ///
  /// In ml, this message translates to:
  /// **'അടുത്തത്'**
  String get nextPrayer;

  /// No description provided for @location.
  ///
  /// In ml, this message translates to:
  /// **'സ്ഥലം'**
  String get location;

  /// No description provided for @chooseLocation.
  ///
  /// In ml, this message translates to:
  /// **'സ്ഥലം തിരഞ്ഞെടുക്കുക'**
  String get chooseLocation;

  /// No description provided for @chooseLocationWhy.
  ///
  /// In ml, this message translates to:
  /// **'നമസ്കാര സമയം കണക്കാക്കാൻ നിങ്ങളുടെ സ്ഥലം വേണം. ഇത് ഫോണിൽ മാത്രം സൂക്ഷിക്കും.'**
  String get chooseLocationWhy;

  /// No description provided for @useGps.
  ///
  /// In ml, this message translates to:
  /// **'എന്റെ സ്ഥലം കണ്ടെത്തുക (GPS)'**
  String get useGps;

  /// No description provided for @findingLocation.
  ///
  /// In ml, this message translates to:
  /// **'സ്ഥലം കണ്ടെത്തുന്നു…'**
  String get findingLocation;

  /// No description provided for @searchTown.
  ///
  /// In ml, this message translates to:
  /// **'പട്ടണം തിരയുക'**
  String get searchTown;

  /// No description provided for @noTownFound.
  ///
  /// In ml, this message translates to:
  /// **'പട്ടണം കണ്ടെത്തിയില്ല'**
  String get noTownFound;

  /// No description provided for @nearTown.
  ///
  /// In ml, this message translates to:
  /// **'{town} (സമീപം)'**
  String nearTown(String town);

  /// No description provided for @myLocation.
  ///
  /// In ml, this message translates to:
  /// **'എന്റെ സ്ഥലം'**
  String get myLocation;

  /// No description provided for @locationServiceOff.
  ///
  /// In ml, this message translates to:
  /// **'ഫോണിലെ ലൊക്കേഷൻ ഓഫാണ്. അത് ഓണാക്കുക, അല്ലെങ്കിൽ പട്ടണം തിരഞ്ഞെടുക്കുക.'**
  String get locationServiceOff;

  /// No description provided for @locationDenied.
  ///
  /// In ml, this message translates to:
  /// **'ലൊക്കേഷൻ അനുമതി ലഭിച്ചില്ല. പട്ടണം തിരഞ്ഞെടുക്കാം.'**
  String get locationDenied;

  /// No description provided for @locationNotFound.
  ///
  /// In ml, this message translates to:
  /// **'സ്ഥലം കണ്ടെത്താനായില്ല. വീണ്ടും ശ്രമിക്കുക, അല്ലെങ്കിൽ പട്ടണം തിരഞ്ഞെടുക്കുക.'**
  String get locationNotFound;

  /// No description provided for @openPhoneSettings.
  ///
  /// In ml, this message translates to:
  /// **'ഫോൺ ക്രമീകരണം'**
  String get openPhoneSettings;

  /// No description provided for @prayerSettings.
  ///
  /// In ml, this message translates to:
  /// **'നമസ്കാര സമയ ക്രമീകരണം'**
  String get prayerSettings;

  /// No description provided for @method.
  ///
  /// In ml, this message translates to:
  /// **'കണക്കാക്കുന്ന രീതി'**
  String get method;

  /// No description provided for @asrMethod.
  ///
  /// In ml, this message translates to:
  /// **'അസ്ർ സമയം'**
  String get asrMethod;

  /// No description provided for @asrShafi.
  ///
  /// In ml, this message translates to:
  /// **'ശാഫിഈ'**
  String get asrShafi;

  /// No description provided for @asrHanafi.
  ///
  /// In ml, this message translates to:
  /// **'ഹനഫി'**
  String get asrHanafi;

  /// No description provided for @adjustments.
  ///
  /// In ml, this message translates to:
  /// **'സമയ മാറ്റം (മിനിറ്റ്)'**
  String get adjustments;

  /// No description provided for @adjustmentsWhy.
  ///
  /// In ml, this message translates to:
  /// **'നിങ്ങളുടെ മസ്ജിദിലെ സമയവുമായി ഒത്തുപോകാൻ മിനിറ്റുകൾ കൂട്ടുകയോ കുറയ്ക്കുകയോ ചെയ്യുക.'**
  String get adjustmentsWhy;

  /// No description provided for @minutesValue.
  ///
  /// In ml, this message translates to:
  /// **'{minutes} മി.'**
  String minutesValue(String minutes);

  /// No description provided for @increase.
  ///
  /// In ml, this message translates to:
  /// **'{name}: കൂട്ടുക'**
  String increase(String name);

  /// No description provided for @decrease.
  ///
  /// In ml, this message translates to:
  /// **'{name}: കുറയ്ക്കുക'**
  String decrease(String name);

  /// No description provided for @methodKarachi.
  ///
  /// In ml, this message translates to:
  /// **'ഇസ്‌ലാമിക് സയൻസസ് യൂണിവേഴ്സിറ്റി, കറാച്ചി'**
  String get methodKarachi;

  /// No description provided for @methodMwl.
  ///
  /// In ml, this message translates to:
  /// **'മുസ്‌ലിം വേൾഡ് ലീഗ്'**
  String get methodMwl;

  /// No description provided for @methodEgyptian.
  ///
  /// In ml, this message translates to:
  /// **'ഈജിപ്ഷ്യൻ സർവേ അതോറിറ്റി'**
  String get methodEgyptian;

  /// No description provided for @methodGulf.
  ///
  /// In ml, this message translates to:
  /// **'ഗൾഫ് മേഖല'**
  String get methodGulf;

  /// No description provided for @methodDubai.
  ///
  /// In ml, this message translates to:
  /// **'ദുബായ്'**
  String get methodDubai;

  /// No description provided for @methodKuwait.
  ///
  /// In ml, this message translates to:
  /// **'കുവൈത്ത്'**
  String get methodKuwait;

  /// No description provided for @methodQatar.
  ///
  /// In ml, this message translates to:
  /// **'ഖത്തർ'**
  String get methodQatar;

  /// No description provided for @methodIsna.
  ///
  /// In ml, this message translates to:
  /// **'വടക്കേ അമേരിക്ക (ISNA)'**
  String get methodIsna;

  /// No description provided for @methodMoonsighting.
  ///
  /// In ml, this message translates to:
  /// **'മൂൺസൈറ്റിംഗ് കമ്മിറ്റി'**
  String get methodMoonsighting;

  /// No description provided for @methodSingapore.
  ///
  /// In ml, this message translates to:
  /// **'സിംഗപ്പൂർ'**
  String get methodSingapore;

  /// No description provided for @methodTurkiye.
  ///
  /// In ml, this message translates to:
  /// **'തുർക്കി (ദിയാനത്)'**
  String get methodTurkiye;

  /// No description provided for @adhan.
  ///
  /// In ml, this message translates to:
  /// **'ബാങ്ക്'**
  String get adhan;

  /// No description provided for @iqamah.
  ///
  /// In ml, this message translates to:
  /// **'ഇഖാമത്ത്'**
  String get iqamah;

  /// No description provided for @jumuah.
  ///
  /// In ml, this message translates to:
  /// **'ജുമുഅ'**
  String get jumuah;

  /// No description provided for @khutbah.
  ///
  /// In ml, this message translates to:
  /// **'ഖുതുബ'**
  String get khutbah;

  /// No description provided for @jumuahPrayer.
  ///
  /// In ml, this message translates to:
  /// **'ജുമുഅ നമസ്കാരം'**
  String get jumuahPrayer;

  /// No description provided for @masjids.
  ///
  /// In ml, this message translates to:
  /// **'മസ്ജിദുകൾ'**
  String get masjids;

  /// No description provided for @addMasjid.
  ///
  /// In ml, this message translates to:
  /// **'മസ്ജിദ് ചേർക്കുക'**
  String get addMasjid;

  /// No description provided for @editMasjid.
  ///
  /// In ml, this message translates to:
  /// **'മസ്ജിദ് തിരുത്തുക'**
  String get editMasjid;

  /// No description provided for @addMasjidWhy.
  ///
  /// In ml, this message translates to:
  /// **'ഇഖാമത്ത് സമയം കാണാൻ നിങ്ങളുടെ മസ്ജിദ് ചേർക്കുക.'**
  String get addMasjidWhy;

  /// No description provided for @masjidName.
  ///
  /// In ml, this message translates to:
  /// **'മസ്ജിദിന്റെ പേര്'**
  String get masjidName;

  /// No description provided for @nameRequired.
  ///
  /// In ml, this message translates to:
  /// **'മസ്ജിദിന്റെ പേര് നൽകുക'**
  String get nameRequired;

  /// No description provided for @afterAdhan.
  ///
  /// In ml, this message translates to:
  /// **'ബാങ്കിന് ശേഷം'**
  String get afterAdhan;

  /// No description provided for @fixedTime.
  ///
  /// In ml, this message translates to:
  /// **'നിശ്ചിത സമയം'**
  String get fixedTime;

  /// No description provided for @minutesAfter.
  ///
  /// In ml, this message translates to:
  /// **'{minutes} മിനിറ്റ്'**
  String minutesAfter(int minutes);

  /// No description provided for @moreMinutes.
  ///
  /// In ml, this message translates to:
  /// **'{name}: ഒരു മിനിറ്റ് കൂട്ടുക'**
  String moreMinutes(String name);

  /// No description provided for @fewerMinutes.
  ///
  /// In ml, this message translates to:
  /// **'{name}: ഒരു മിനിറ്റ് കുറയ്ക്കുക'**
  String fewerMinutes(String name);

  /// No description provided for @todayAt.
  ///
  /// In ml, this message translates to:
  /// **'ഇന്ന് {time}'**
  String todayAt(String time);

  /// No description provided for @beforeAdhan.
  ///
  /// In ml, this message translates to:
  /// **'ഇന്നത്തെ ബാങ്കിന് ({time}) മുമ്പാണ് ഈ സമയം'**
  String beforeAdhan(String time);

  /// No description provided for @iqamahBeforeAdhan.
  ///
  /// In ml, this message translates to:
  /// **'ഇഖാമത്ത് സമയം ബാങ്കിന് മുമ്പാണ്. മസ്ജിദിലെ സമയം പുതുക്കുക.'**
  String get iqamahBeforeAdhan;

  /// No description provided for @khutbahOrder.
  ///
  /// In ml, this message translates to:
  /// **'ഖുതുബ നമസ്കാരത്തിന് മുമ്പായിരിക്കണം'**
  String get khutbahOrder;

  /// No description provided for @notSet.
  ///
  /// In ml, this message translates to:
  /// **'നൽകിയിട്ടില്ല'**
  String get notSet;

  /// No description provided for @clear.
  ///
  /// In ml, this message translates to:
  /// **'മായ്ക്കുക'**
  String get clear;

  /// No description provided for @save.
  ///
  /// In ml, this message translates to:
  /// **'സേവ് ചെയ്യുക'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In ml, this message translates to:
  /// **'ഇല്ലാതാക്കുക'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In ml, this message translates to:
  /// **'റദ്ദാക്കുക'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In ml, this message translates to:
  /// **'ശരി'**
  String get ok;

  /// No description provided for @deleteMasjid.
  ///
  /// In ml, this message translates to:
  /// **'{name} ഇല്ലാതാക്കണോ?'**
  String deleteMasjid(String name);

  /// No description provided for @discardChanges.
  ///
  /// In ml, this message translates to:
  /// **'മാറ്റങ്ങൾ ഉപേക്ഷിക്കണോ?'**
  String get discardChanges;

  /// No description provided for @discard.
  ///
  /// In ml, this message translates to:
  /// **'ഉപേക്ഷിക്കുക'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In ml, this message translates to:
  /// **'തിരുത്തൽ തുടരുക'**
  String get keepEditing;

  /// No description provided for @chooseTime.
  ///
  /// In ml, this message translates to:
  /// **'സമയം തിരഞ്ഞെടുക്കുക'**
  String get chooseTime;

  /// No description provided for @hour.
  ///
  /// In ml, this message translates to:
  /// **'മണിക്കൂർ'**
  String get hour;

  /// No description provided for @minute.
  ///
  /// In ml, this message translates to:
  /// **'മിനിറ്റ്'**
  String get minute;

  /// No description provided for @invalidTime.
  ///
  /// In ml, this message translates to:
  /// **'ശരിയായ സമയം നൽകുക'**
  String get invalidTime;

  /// No description provided for @methodUmmAlQura.
  ///
  /// In ml, this message translates to:
  /// **'ഉമ്മുൽ ഖുറാ യൂണിവേഴ്സിറ്റി, മക്ക'**
  String get methodUmmAlQura;

  /// No description provided for @hijriMonths.
  ///
  /// In ml, this message translates to:
  /// **'മുഹർറം|സഫർ|റബീഉൽ അവ്വൽ|റബീഉൽ ആഖിർ|ജുമാദുൽ ഊലാ|ജുമാദുൽ ആഖിറ|റജബ്|ശഅ്ബാൻ|റമദാൻ|ശവ്വാൽ|ദുൽഖഅ്ദ്|ദുൽഹിജ്ജ'**
  String get hijriMonths;

  /// No description provided for @hijriFormat.
  ///
  /// In ml, this message translates to:
  /// **'{day} {month} {year}'**
  String hijriFormat(int day, String month, int year);

  /// No description provided for @hijriDate.
  ///
  /// In ml, this message translates to:
  /// **'ഹിജ്റ തീയതി'**
  String get hijriDate;

  /// No description provided for @hijriWhy.
  ///
  /// In ml, this message translates to:
  /// **'നാട്ടിലെ മാസപ്പിറവി അനുസരിച്ച് തീയതി മാറ്റുക.'**
  String get hijriWhy;

  /// No description provided for @hijriEarlier.
  ///
  /// In ml, this message translates to:
  /// **'ഒരു ദിവസം കുറയ്ക്കുക'**
  String get hijriEarlier;

  /// No description provided for @hijriLater.
  ///
  /// In ml, this message translates to:
  /// **'ഒരു ദിവസം കൂട്ടുക'**
  String get hijriLater;

  /// No description provided for @daysValue.
  ///
  /// In ml, this message translates to:
  /// **'{days} ദിവസം'**
  String daysValue(String days);

  /// No description provided for @timeLeft.
  ///
  /// In ml, this message translates to:
  /// **'ബാക്കി സമയം'**
  String get timeLeft;

  /// No description provided for @todayIsFriday.
  ///
  /// In ml, this message translates to:
  /// **'ഇന്ന് വെള്ളിയാഴ്ച'**
  String get todayIsFriday;

  /// No description provided for @openFriday.
  ///
  /// In ml, this message translates to:
  /// **'വെള്ളിയാഴ്ച പേജ് തുറക്കുക'**
  String get openFriday;

  /// No description provided for @monthlyTimetable.
  ///
  /// In ml, this message translates to:
  /// **'മാസത്തെ സമയപ്പട്ടിക'**
  String get monthlyTimetable;

  /// No description provided for @sunriseShort.
  ///
  /// In ml, this message translates to:
  /// **'ഉദയം'**
  String get sunriseShort;

  /// No description provided for @dateColumn.
  ///
  /// In ml, this message translates to:
  /// **'തീയതി'**
  String get dateColumn;

  /// No description provided for @previousMonth.
  ///
  /// In ml, this message translates to:
  /// **'മുൻ മാസം'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In ml, this message translates to:
  /// **'അടുത്ത മാസം'**
  String get nextMonth;

  /// No description provided for @currentMonth.
  ///
  /// In ml, this message translates to:
  /// **'ഈ മാസം'**
  String get currentMonth;

  /// No description provided for @alerts.
  ///
  /// In ml, this message translates to:
  /// **'അറിയിപ്പുകൾ'**
  String get alerts;

  /// No description provided for @adhanAlerts.
  ///
  /// In ml, this message translates to:
  /// **'ബാങ്ക് അറിയിപ്പ്'**
  String get adhanAlerts;

  /// No description provided for @iqamahReminders.
  ///
  /// In ml, this message translates to:
  /// **'ഇഖാമത്ത് ഓർമ്മപ്പെടുത്തൽ'**
  String get iqamahReminders;

  /// No description provided for @reminderBefore.
  ///
  /// In ml, this message translates to:
  /// **'ഇഖാമത്തിന് മുമ്പ്'**
  String get reminderBefore;

  /// No description provided for @khutbahReminderNote.
  ///
  /// In ml, this message translates to:
  /// **'വെള്ളിയാഴ്ച, ഖുതുബ സമയം നൽകിയിട്ടുണ്ടെങ്കിൽ ഓർമ്മപ്പെടുത്തൽ ഖുതുബയ്ക്ക് മുമ്പായിരിക്കും.'**
  String get khutbahReminderNote;

  /// No description provided for @modeAdhan.
  ///
  /// In ml, this message translates to:
  /// **'ബാങ്ക് ശബ്ദം'**
  String get modeAdhan;

  /// No description provided for @modeIqamah.
  ///
  /// In ml, this message translates to:
  /// **'ഇഖാമത്ത് ശബ്ദം'**
  String get modeIqamah;

  /// No description provided for @modeTone.
  ///
  /// In ml, this message translates to:
  /// **'ചെറിയ ശബ്ദം'**
  String get modeTone;

  /// No description provided for @modeVibrate.
  ///
  /// In ml, this message translates to:
  /// **'വൈബ്രേഷൻ'**
  String get modeVibrate;

  /// No description provided for @modeSilent.
  ///
  /// In ml, this message translates to:
  /// **'നിശ്ശബ്ദം'**
  String get modeSilent;

  /// No description provided for @modeOff.
  ///
  /// In ml, this message translates to:
  /// **'വേണ്ട'**
  String get modeOff;

  /// No description provided for @adhanVoice.
  ///
  /// In ml, this message translates to:
  /// **'ബാങ്കിന്റെ ശബ്ദം'**
  String get adhanVoice;

  /// No description provided for @iqamahVoice.
  ///
  /// In ml, this message translates to:
  /// **'ഇഖാമത്തിന്റെ ശബ്ദം'**
  String get iqamahVoice;

  /// No description provided for @wordsTakbir.
  ///
  /// In ml, this message translates to:
  /// **'അല്ലാഹു അക്ബർ, അല്ലാഹു അക്ബർ'**
  String get wordsTakbir;

  /// No description provided for @wordsHayya.
  ///
  /// In ml, this message translates to:
  /// **'ഹയ്യ അലസ്സ്വലാഹ്, ഹയ്യ അലൽ ഫലാഹ്'**
  String get wordsHayya;

  /// No description provided for @wordsQadQamat.
  ///
  /// In ml, this message translates to:
  /// **'ഖദ് ഖാമതിസ്സ്വലാഹ്'**
  String get wordsQadQamat;

  /// No description provided for @morningDhikr.
  ///
  /// In ml, this message translates to:
  /// **'രാവിലത്തെ ദിക്ർ'**
  String get morningDhikr;

  /// No description provided for @eveningDhikr.
  ///
  /// In ml, this message translates to:
  /// **'വൈകുന്നേരത്തെ ദിക്ർ'**
  String get eveningDhikr;

  /// No description provided for @todayTimes.
  ///
  /// In ml, this message translates to:
  /// **'ഇന്നത്തെ സമയങ്ങൾ'**
  String get todayTimes;

  /// No description provided for @playSound.
  ///
  /// In ml, this message translates to:
  /// **'{name} കേൾക്കുക'**
  String playSound(String name);

  /// No description provided for @changeSounds.
  ///
  /// In ml, this message translates to:
  /// **'ഫോണിൽ ശബ്ദം മാറ്റുക'**
  String get changeSounds;

  /// No description provided for @alertsMissing.
  ///
  /// In ml, this message translates to:
  /// **'അറിയിപ്പ് വൈകുന്നുണ്ടോ?'**
  String get alertsMissing;

  /// No description provided for @alertsMissingHelp.
  ///
  /// In ml, this message translates to:
  /// **'ചില ഫോണുകൾ ബാറ്ററി ലാഭിക്കാൻ അറിയിപ്പുകൾ തടയും. ഫോൺ ക്രമീകരണത്തിൽ ഈ ആപ്പിന്റെ ബാറ്ററി ഉപയോഗം \"Unrestricted\" ആക്കുക.'**
  String get alertsMissingHelp;

  /// No description provided for @notificationsOff.
  ///
  /// In ml, this message translates to:
  /// **'അറിയിപ്പിന് അനുമതിയില്ല. അനുമതി നൽകാതെ ബാങ്ക് അറിയിപ്പ് വരില്ല.'**
  String get notificationsOff;

  /// No description provided for @allowNotifications.
  ///
  /// In ml, this message translates to:
  /// **'അറിയിപ്പ് അനുവദിക്കുക'**
  String get allowNotifications;

  /// No description provided for @exactTimeOff.
  ///
  /// In ml, this message translates to:
  /// **'കൃത്യസമയത്തെ അലാറത്തിന് അനുമതിയില്ല. അറിയിപ്പുകൾ വൈകിയേക്കാം.'**
  String get exactTimeOff;

  /// No description provided for @allowExactTime.
  ///
  /// In ml, this message translates to:
  /// **'കൃത്യസമയം അനുവദിക്കുക'**
  String get allowExactTime;

  /// No description provided for @alertsAreOff.
  ///
  /// In ml, this message translates to:
  /// **'ബാങ്ക് അറിയിപ്പ് ഓഫാണ്'**
  String get alertsAreOff;

  /// No description provided for @alertsMayBeLate.
  ///
  /// In ml, this message translates to:
  /// **'അറിയിപ്പുകൾ വൈകിയേക്കാം'**
  String get alertsMayBeLate;

  /// No description provided for @tapToTurnOn.
  ///
  /// In ml, this message translates to:
  /// **'ശരിയാക്കാൻ ഇവിടെ തൊടുക'**
  String get tapToTurnOn;

  /// No description provided for @hide.
  ///
  /// In ml, this message translates to:
  /// **'മറയ്ക്കുക'**
  String get hide;

  /// No description provided for @adhanAlert.
  ///
  /// In ml, this message translates to:
  /// **'{prayer} ബാങ്ക്: {time}'**
  String adhanAlert(String prayer, String time);

  /// No description provided for @iqamahAlert.
  ///
  /// In ml, this message translates to:
  /// **'{prayer} ഇഖാമത്ത്: {time}'**
  String iqamahAlert(String prayer, String time);

  /// No description provided for @khutbahAlert.
  ///
  /// In ml, this message translates to:
  /// **'ഖുതുബ: {time}'**
  String khutbahAlert(String time);

  /// No description provided for @renewAlert.
  ///
  /// In ml, this message translates to:
  /// **'അറിയിപ്പുകൾ തുടരാൻ ആപ്പ് തുറക്കുക'**
  String get renewAlert;

  /// No description provided for @renewAlertBody.
  ///
  /// In ml, this message translates to:
  /// **'കുറച്ചുകാലമായി ആപ്പ് തുറന്നിട്ടില്ല.'**
  String get renewAlertBody;

  /// No description provided for @dhikrMorning.
  ///
  /// In ml, this message translates to:
  /// **'രാവിലെ'**
  String get dhikrMorning;

  /// No description provided for @dhikrEvening.
  ///
  /// In ml, this message translates to:
  /// **'വൈകുന്നേരം'**
  String get dhikrEvening;

  /// No description provided for @dhikrAfterPrayer.
  ///
  /// In ml, this message translates to:
  /// **'നമസ്കാര ശേഷം'**
  String get dhikrAfterPrayer;

  /// No description provided for @dhikrBeforeSleep.
  ///
  /// In ml, this message translates to:
  /// **'ഉറങ്ങുന്നതിന് മുമ്പ്'**
  String get dhikrBeforeSleep;

  /// No description provided for @dhikrDaily.
  ///
  /// In ml, this message translates to:
  /// **'നിത്യജീവിതത്തിലെ ദുആകൾ'**
  String get dhikrDaily;

  /// No description provided for @favourites.
  ///
  /// In ml, this message translates to:
  /// **'ഇഷ്ടപ്പെട്ടവ'**
  String get favourites;

  /// No description provided for @noFavourites.
  ///
  /// In ml, this message translates to:
  /// **'നക്ഷത്രത്തിൽ തൊട്ടാൽ ഇവിടെ ചേർക്കാം.'**
  String get noFavourites;

  /// No description provided for @addFavourite.
  ///
  /// In ml, this message translates to:
  /// **'ഇഷ്ടപ്പെട്ടവയിൽ ചേർക്കുക'**
  String get addFavourite;

  /// No description provided for @removeFavourite.
  ///
  /// In ml, this message translates to:
  /// **'ഇഷ്ടപ്പെട്ടവയിൽ നിന്ന് നീക്കുക'**
  String get removeFavourite;

  /// No description provided for @tasbih.
  ///
  /// In ml, this message translates to:
  /// **'തസ്ബീഹ് കൗണ്ടർ'**
  String get tasbih;

  /// No description provided for @tapToCount.
  ///
  /// In ml, this message translates to:
  /// **'എണ്ണാൻ തൊടുക'**
  String get tapToCount;

  /// No description provided for @target.
  ///
  /// In ml, this message translates to:
  /// **'ലക്ഷ്യം'**
  String get target;

  /// No description provided for @noTarget.
  ///
  /// In ml, this message translates to:
  /// **'ഇല്ല'**
  String get noTarget;

  /// No description provided for @rounds.
  ///
  /// In ml, this message translates to:
  /// **'റൗണ്ട്: {count}'**
  String rounds(int count);

  /// No description provided for @reset.
  ///
  /// In ml, this message translates to:
  /// **'വീണ്ടും തുടങ്ങുക'**
  String get reset;

  /// No description provided for @undo.
  ///
  /// In ml, this message translates to:
  /// **'തിരികെ'**
  String get undo;

  /// No description provided for @counterReset.
  ///
  /// In ml, this message translates to:
  /// **'കൗണ്ടർ പൂജ്യമാക്കി'**
  String get counterReset;

  /// No description provided for @todayProgress.
  ///
  /// In ml, this message translates to:
  /// **'ഇന്ന്: {done}/{total}'**
  String todayProgress(int done, int total);

  /// No description provided for @done.
  ///
  /// In ml, this message translates to:
  /// **'പൂർത്തിയായി'**
  String get done;

  /// No description provided for @source.
  ///
  /// In ml, this message translates to:
  /// **'അവലംബം: {source}'**
  String source(String source);

  /// No description provided for @unverified.
  ///
  /// In ml, this message translates to:
  /// **'പരിശോധിക്കാത്ത ഉള്ളടക്കം. റിലീസ് പതിപ്പിൽ കാണില്ല.'**
  String get unverified;

  /// No description provided for @dhikrSoon.
  ///
  /// In ml, this message translates to:
  /// **'പരിശോധിച്ചുറപ്പിച്ച ദിക്റുകൾ ഉടൻ ചേർക്കും.'**
  String get dhikrSoon;

  /// No description provided for @fridayChecklist.
  ///
  /// In ml, this message translates to:
  /// **'വെള്ളിയാഴ്ചയിലെ കാര്യങ്ങൾ'**
  String get fridayChecklist;

  /// No description provided for @taskGhusl.
  ///
  /// In ml, this message translates to:
  /// **'കുളിക്കുക (ഗുസ്ൽ)'**
  String get taskGhusl;

  /// No description provided for @taskClothes.
  ///
  /// In ml, this message translates to:
  /// **'വൃത്തിയുള്ള വസ്ത്രം ധരിക്കുക'**
  String get taskClothes;

  /// No description provided for @taskEarly.
  ///
  /// In ml, this message translates to:
  /// **'മസ്ജിദിലേക്ക് നേരത്തെ പോകുക'**
  String get taskEarly;

  /// No description provided for @taskKahf.
  ///
  /// In ml, this message translates to:
  /// **'സൂറത്തുൽ കഹ്ഫ് ഓതുക'**
  String get taskKahf;

  /// No description provided for @taskSalawat.
  ///
  /// In ml, this message translates to:
  /// **'സ്വലാത്ത് ചൊല്ലുക'**
  String get taskSalawat;

  /// No description provided for @taskDua.
  ///
  /// In ml, this message translates to:
  /// **'ഉത്തരം ലഭിക്കുന്ന സമയത്ത് ദുആ ചെയ്യുക'**
  String get taskDua;

  /// No description provided for @fridayReminder.
  ///
  /// In ml, this message translates to:
  /// **'വെള്ളിയാഴ്ച രാവിലെ ഓർമ്മപ്പെടുത്തൽ'**
  String get fridayReminder;

  /// No description provided for @fridayAlertBody.
  ///
  /// In ml, this message translates to:
  /// **'ഇന്നത്തെ കാര്യങ്ങൾ കാണാൻ തൊടുക.'**
  String get fridayAlertBody;

  /// No description provided for @hadithsSoon.
  ///
  /// In ml, this message translates to:
  /// **'പരിശോധിച്ചുറപ്പിച്ച ഹദീസുകൾ ഉടൻ ചേർക്കും.'**
  String get hadithsSoon;

  /// No description provided for @shareImage.
  ///
  /// In ml, this message translates to:
  /// **'ചിത്രമായി പങ്കിടുക'**
  String get shareImage;

  /// No description provided for @share.
  ///
  /// In ml, this message translates to:
  /// **'പങ്കിടുക'**
  String get share;

  /// No description provided for @shareFailed.
  ///
  /// In ml, this message translates to:
  /// **'പങ്കിടാൻ കഴിഞ്ഞില്ല.'**
  String get shareFailed;

  /// No description provided for @alertsOnlyOnPhone.
  ///
  /// In ml, this message translates to:
  /// **'അറിയിപ്പുകൾ ഫോണിലെ ആപ്പിൽ മാത്രമേ ലഭിക്കൂ, വെബ്സൈറ്റിൽ ലഭിക്കില്ല.'**
  String get alertsOnlyOnPhone;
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
      <String>['en', 'ml'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ml':
      return AppLocalizationsMl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
