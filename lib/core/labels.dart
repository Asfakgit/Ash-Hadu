import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/alert_sounds.dart';
import '../domain/alerts.dart';
import '../domain/dhikr.dart';
import '../domain/friday.dart';
import '../domain/hijri_date.dart';
import '../domain/place.dart';
import '../domain/prayer_calculator.dart';
import '../l10n/app_localizations.dart';

extension HijriLabel on HijriDate {
  String label(AppLocalizations l10n) =>
      l10n.hijriFormat(day, l10n.hijriMonths.split('|')[month - 1], year);
}

extension DayTimeLabel on DayTime {
  /// The name to show on a given day: Dhuhr is Jumu'ah on Fridays.
  String labelOn(AppLocalizations l10n, {required bool friday}) =>
      friday && this == DayTime.dhuhr ? l10n.jumuah : label(l10n);

  String label(AppLocalizations l10n) => switch (this) {
    DayTime.fajr => l10n.fajr,
    DayTime.sunrise => l10n.sunrise,
    DayTime.dhuhr => l10n.dhuhr,
    DayTime.asr => l10n.asr,
    DayTime.maghrib => l10n.maghrib,
    DayTime.isha => l10n.isha,
  };

  IconData get icon => switch (this) {
    DayTime.fajr => Icons.wb_twilight,
    DayTime.sunrise => Icons.wb_sunny_outlined,
    DayTime.dhuhr => Icons.sunny,
    DayTime.asr => Icons.brightness_6_outlined,
    DayTime.maghrib => Icons.nights_stay_outlined,
    DayTime.isha => Icons.dark_mode_outlined,
  };
}

extension SoundWordsLabel on SoundWords {
  String label(AppLocalizations l10n) => switch (this) {
    SoundWords.takbir => l10n.wordsTakbir,
    SoundWords.hayya => l10n.wordsHayya,
    SoundWords.qadQamat => l10n.wordsQadQamat,
  };
}

extension AlertModeLabel on AlertMode {
  String label(AppLocalizations l10n) => switch (this) {
    AlertMode.adhan => l10n.modeAdhan,
    AlertMode.iqamah => l10n.modeIqamah,
    AlertMode.tone => l10n.modeTone,
    AlertMode.vibrate => l10n.modeVibrate,
    AlertMode.silent => l10n.modeSilent,
    AlertMode.off => l10n.modeOff,
  };

  IconData get icon => switch (this) {
    AlertMode.adhan || AlertMode.iqamah => Icons.volume_up_outlined,
    AlertMode.tone => Icons.notifications_outlined,
    AlertMode.vibrate => Icons.vibration,
    AlertMode.silent => Icons.notifications_paused_outlined,
    AlertMode.off => Icons.notifications_off_outlined,
  };
}

extension DhikrCategoryLabel on DhikrCategory {
  String label(AppLocalizations l10n) => switch (this) {
    DhikrCategory.morning => l10n.dhikrMorning,
    DhikrCategory.evening => l10n.dhikrEvening,
    DhikrCategory.afterPrayer => l10n.dhikrAfterPrayer,
    DhikrCategory.beforeSleep => l10n.dhikrBeforeSleep,
    DhikrCategory.daily => l10n.dhikrDaily,
  };

  IconData get icon => switch (this) {
    DhikrCategory.morning => Icons.wb_sunny_outlined,
    DhikrCategory.evening => Icons.wb_twilight,
    DhikrCategory.afterPrayer => Icons.mosque_outlined,
    DhikrCategory.beforeSleep => Icons.bedtime_outlined,
    DhikrCategory.daily => Icons.menu_book_outlined,
  };

  Color color(Brightness brightness) {
    final (light, dark) = switch (this) {
      DhikrCategory.morning => (0xFF9A6A00, 0xFFF0C766),
      DhikrCategory.evening => (0xFFA84B26, 0xFFF0A583),
      DhikrCategory.afterPrayer => (0xFF14523D, 0xFF8FCDB2),
      DhikrCategory.beforeSleep => (0xFF46509A, 0xFFB3BCF5),
      DhikrCategory.daily => (0xFF0F6470, 0xFF86CBD6),
    };
    return Color(brightness == Brightness.dark ? dark : light);
  }
}

extension FridayTaskLabel on FridayTask {
  String label(AppLocalizations l10n) => switch (this) {
    FridayTask.ghusl => l10n.taskGhusl,
    FridayTask.cleanClothes => l10n.taskClothes,
    FridayTask.goEarly => l10n.taskEarly,
    FridayTask.kahf => l10n.taskKahf,
    FridayTask.salawat => l10n.taskSalawat,
    FridayTask.dua => l10n.taskDua,
  };
}

extension MethodLabel on PrayerMethod {
  String label(AppLocalizations l10n) => switch (this) {
    PrayerMethod.karachi => l10n.methodKarachi,
    PrayerMethod.mwl => l10n.methodMwl,
    PrayerMethod.ummAlQura => l10n.methodUmmAlQura,
    PrayerMethod.egyptian => l10n.methodEgyptian,
    PrayerMethod.gulf => l10n.methodGulf,
    PrayerMethod.dubai => l10n.methodDubai,
    PrayerMethod.kuwait => l10n.methodKuwait,
    PrayerMethod.qatar => l10n.methodQatar,
    PrayerMethod.isna => l10n.methodIsna,
    PrayerMethod.moonsighting => l10n.methodMoonsighting,
    PrayerMethod.singapore => l10n.methodSingapore,
    PrayerMethod.turkiye => l10n.methodTurkiye,
  };
}

extension PlaceLabel on Place {
  String label(AppLocalizations l10n) {
    final town = l10n.localeName == 'en' ? townEn : townMl;
    if (town == null) return l10n.myLocation;
    return isGps ? l10n.nearTown(town) : town;
  }

  /// [instant] as clock time here, in the phone's 12 or 24 hour style.
  String formatTime(BuildContext context, DateTime instant) =>
      _formatClock(context, clock(instant));

  /// Like [formatTime] but without AM or PM, for tables.
  String formatShortTime(BuildContext context, DateTime instant) => DateFormat(
    MediaQuery.alwaysUse24HourFormatOf(context) ? 'HH:mm' : 'h:mm',
    AppLocalizations.of(context).localeName,
  ).format(clock(instant));
}

/// A clock time given as minutes after midnight, in the phone's style.
String formatMinuteOfDay(BuildContext context, int minute) =>
    _formatClock(context, DateTime.utc(2000, 1, 1, minute ~/ 60, minute % 60));

/// Flutter's own formatter always uses 24 hours in Malayalam.
String _formatClock(BuildContext context, DateTime clock) => DateFormat(
  MediaQuery.alwaysUse24HourFormatOf(context) ? 'HH:mm' : 'h:mm a',
  AppLocalizations.of(context).localeName,
).format(clock);
