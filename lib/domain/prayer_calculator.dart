import 'package:adhan_dart/adhan_dart.dart' as adhan;

import 'place.dart';

/// The six daily times, in order. [sunrise] is shown but is not a prayer.
enum DayTime {
  fajr,
  sunrise,
  dhuhr,
  asr,
  maghrib,
  isha;

  bool get isPrayer => this != sunrise;
}

enum PrayerMethod {
  karachi,
  mwl,
  egyptian,
  gulf,
  dubai,
  kuwait,
  qatar,
  isna,
  moonsighting,
  singapore,
  turkiye;

  adhan.CalculationParameters get _parameters => switch (this) {
    karachi => adhan.CalculationMethodParameters.karachi(),
    mwl => adhan.CalculationMethodParameters.muslimWorldLeague(),
    egyptian => adhan.CalculationMethodParameters.egyptian(),
    gulf => adhan.CalculationMethodParameters.gulfRegion(),
    dubai => adhan.CalculationMethodParameters.dubai(),
    kuwait => adhan.CalculationMethodParameters.kuwait(),
    qatar => adhan.CalculationMethodParameters.qatar(),
    isna => adhan.CalculationMethodParameters.northAmerica(),
    moonsighting => adhan.CalculationMethodParameters.moonsightingCommittee(),
    singapore => adhan.CalculationMethodParameters.singapore(),
    turkiye => adhan.CalculationMethodParameters.turkiye(),
  };
}

const maxAdjustment = 30;

class PrayerSettings {
  const PrayerSettings({
    this.method = PrayerMethod.karachi,
    this.hanafiAsr = false,
    this.adjustments = const {},
  });

  final PrayerMethod method;
  final bool hanafiAsr;

  /// Minutes added to (or, if negative, taken from) each calculated time.
  final Map<DayTime, int> adjustments;

  int adjustment(DayTime time) => adjustments[time] ?? 0;

  PrayerSettings copyWith({
    PrayerMethod? method,
    bool? hanafiAsr,
    Map<DayTime, int>? adjustments,
  }) => PrayerSettings(
    method: method ?? this.method,
    hanafiAsr: hanafiAsr ?? this.hanafiAsr,
    adjustments: adjustments ?? this.adjustments,
  );

  Map<String, Object?> toJson() => {
    'method': method.name,
    'hanafiAsr': hanafiAsr,
    'adjustments': {for (final e in adjustments.entries) e.key.name: e.value},
  };

  static PrayerSettings fromJson(Map<String, dynamic> json) {
    final saved = json['adjustments'];
    return PrayerSettings(
      method:
          PrayerMethod.values.asNameMap()[json['method']] ??
          PrayerMethod.karachi,
      hanafiAsr: json['hanafiAsr'] == true,
      adjustments: {
        if (saved is Map)
          for (final time in DayTime.values)
            if (saved[time.name] case final int minutes)
              time: minutes.clamp(-maxAdjustment, maxAdjustment),
      },
    );
  }
}

/// The times of one calendar day at one place, as UTC instants.
class PrayerDay {
  const PrayerDay._(this.date, this._times);

  /// Calendar date at the place (midnight, UTC-flagged; only y/m/d matter).
  final DateTime date;
  final Map<DayTime, DateTime> _times;

  bool get isFriday => date.weekday == DateTime.friday;

  DateTime operator [](DayTime time) => _times[time]!;
}

/// Calculates the times for the calendar date in [date] (time is ignored).
PrayerDay calculatePrayerDay(
  DateTime date,
  Place place,
  PrayerSettings settings,
) {
  final day = DateTime.utc(date.year, date.month, date.day);
  final parameters = settings.method._parameters
    ..madhab = settings.hanafiAsr ? adhan.Madhab.hanafi : adhan.Madhab.shafi
    ..adjustments = {
      adhan.Prayer.fajr: settings.adjustment(DayTime.fajr),
      adhan.Prayer.sunrise: settings.adjustment(DayTime.sunrise),
      adhan.Prayer.dhuhr: settings.adjustment(DayTime.dhuhr),
      adhan.Prayer.asr: settings.adjustment(DayTime.asr),
      adhan.Prayer.maghrib: settings.adjustment(DayTime.maghrib),
      adhan.Prayer.isha: settings.adjustment(DayTime.isha),
    };
  final times = adhan.PrayerTimes(
    date: day,
    coordinates: adhan.Coordinates(place.latitude, place.longitude),
    calculationParameters: parameters,
  );
  return PrayerDay._(day, {
    DayTime.fajr: times.fajr,
    DayTime.sunrise: times.sunrise,
    DayTime.dhuhr: times.dhuhr,
    DayTime.asr: times.asr,
    DayTime.maghrib: times.maghrib,
    DayTime.isha: times.isha,
  });
}

/// The first prayer strictly after [now]; after Isha, tomorrow's Fajr.
({DayTime prayer, DateTime at}) nextPrayer(
  DateTime now,
  Place place,
  PrayerSettings settings,
) {
  final today = place.clock(now);
  // Yesterday is included because Isha can fall after midnight in far places.
  for (var offset = -1; ; offset++) {
    final day = calculatePrayerDay(
      DateTime.utc(today.year, today.month, today.day + offset),
      place,
      settings,
    );
    for (final prayer in DayTime.values.where((t) => t.isPrayer)) {
      if (day[prayer].isAfter(now)) return (prayer: prayer, at: day[prayer]);
    }
  }
}
