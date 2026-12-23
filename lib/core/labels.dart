import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/place.dart';
import '../domain/prayer_calculator.dart';
import '../l10n/app_localizations.dart';

extension DayTimeLabel on DayTime {
  String label(AppLocalizations l10n) => switch (this) {
    DayTime.fajr => l10n.fajr,
    DayTime.sunrise => l10n.sunrise,
    DayTime.dhuhr => l10n.dhuhr,
    DayTime.asr => l10n.asr,
    DayTime.maghrib => l10n.maghrib,
    DayTime.isha => l10n.isha,
  };
}

extension MethodLabel on PrayerMethod {
  String label(AppLocalizations l10n) => switch (this) {
    PrayerMethod.karachi => l10n.methodKarachi,
    PrayerMethod.mwl => l10n.methodMwl,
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
}

/// A clock time given as minutes after midnight, in the phone's style.
String formatMinuteOfDay(BuildContext context, int minute) =>
    _formatClock(context, DateTime.utc(2000, 1, 1, minute ~/ 60, minute % 60));

/// Flutter's own formatter always uses 24 hours in Malayalam.
String _formatClock(BuildContext context, DateTime clock) => DateFormat(
  MediaQuery.alwaysUse24HourFormatOf(context) ? 'HH:mm' : 'h:mm a',
  AppLocalizations.of(context).localeName,
).format(clock);
