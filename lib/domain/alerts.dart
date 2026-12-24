import 'alert_sounds.dart';
import 'masjid.dart';
import 'place.dart';
import 'prayer_calculator.dart';

enum AlertMode { adhan, iqamah, tone, vibrate, silent, off }

const defaultReminderMinutes = 10;
const maxReminderMinutes = 60;
const defaultFridayMinute = 7 * 60;

/// Without the exact alarm permission Android may be an hour late, and a late
/// alert is better than none.
const lateLimit = Duration(minutes: 75);

/// What the user wants to be told about.
class AlertSettings {
  const AlertSettings({
    this.adhan = const {},
    this.iqamah = const {},
    this.reminderMinutes = defaultReminderMinutes,
    this.friday = AlertMode.tone,
    this.fridayMinute = defaultFridayMinute,
    this.adhanSound = AdhanSound.azeez,
    this.iqamahSound = IqamahSound.zacker2,
  });

  /// Only the prayers the user has changed; see [adhanMode].
  final Map<DayTime, AlertMode> adhan;
  final Map<DayTime, AlertMode> iqamah;

  /// How long before the iqamah its reminder comes.
  final int reminderMinutes;

  /// The Friday morning reminder and its clock time.
  final AlertMode friday;
  final int fridayMinute;

  /// What [AlertMode.adhan] and [AlertMode.iqamah] play.
  final AdhanSound adhanSound;
  final IqamahSound iqamahSound;

  AlertMode adhanMode(DayTime prayer) => adhan[prayer] ?? AlertMode.adhan;

  AlertMode iqamahMode(DayTime prayer) => iqamah[prayer] ?? AlertMode.off;

  bool get anyOn =>
      friday != AlertMode.off ||
      DayTime.values.any(
        (t) =>
            t.isPrayer &&
            (adhanMode(t) != AlertMode.off || iqamahMode(t) != AlertMode.off),
      );

  AlertSettings copyWith({
    Map<DayTime, AlertMode>? adhan,
    Map<DayTime, AlertMode>? iqamah,
    int? reminderMinutes,
    AlertMode? friday,
    int? fridayMinute,
    AdhanSound? adhanSound,
    IqamahSound? iqamahSound,
  }) => AlertSettings(
    adhan: adhan ?? this.adhan,
    iqamah: iqamah ?? this.iqamah,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    friday: friday ?? this.friday,
    fridayMinute: fridayMinute ?? this.fridayMinute,
    adhanSound: adhanSound ?? this.adhanSound,
    iqamahSound: iqamahSound ?? this.iqamahSound,
  );

  Map<String, Object?> toJson() => {
    'adhan': {for (final e in adhan.entries) e.key.name: e.value.name},
    'iqamah': {for (final e in iqamah.entries) e.key.name: e.value.name},
    'reminderMinutes': reminderMinutes,
    'friday': friday.name,
    'fridayMinute': fridayMinute,
    'adhanSound': adhanSound.name,
    'iqamahSound': iqamahSound.name,
  };

  static AlertSettings fromJson(Map<String, dynamic> json) {
    Map<DayTime, AlertMode> modes(Object? saved) => {
      if (saved is Map)
        for (final time in DayTime.values)
          time: ?AlertMode.values.asNameMap()[saved[time.name]],
    };
    return AlertSettings(
      adhan: modes(json['adhan']),
      iqamah: modes(json['iqamah']),
      reminderMinutes: switch (json['reminderMinutes']) {
        final int m when m > 0 && m <= maxReminderMinutes => m,
        _ => defaultReminderMinutes,
      },
      friday: AlertMode.values.asNameMap()[json['friday']] ?? AlertMode.tone,
      fridayMinute: switch (json['fridayMinute']) {
        final int m when m >= 0 && m < 24 * 60 => m,
        _ => defaultFridayMinute,
      },
      adhanSound:
          AdhanSound.values.asNameMap()[json['adhanSound']] ?? AdhanSound.azeez,
      iqamahSound:
          IqamahSound.values.asNameMap()[json['iqamahSound']] ??
          IqamahSound.zacker2,
    );
  }
}

/// [renew] asks the user to open the app so that more alerts can be planned.
enum AlertKind { adhan, iqamah, khutbah, friday, renew }

class PlannedAlert {
  const PlannedAlert({
    required this.kind,
    required this.mode,
    required this.at,
    required this.until,
    required this.about,
    this.prayer,
    this.friday = false,
  });

  final AlertKind kind;
  final AlertMode mode;

  /// When to show it, and when it is too late to be useful.
  final DateTime at;
  final DateTime until;

  /// The time of the adhan, iqamah or khutbah itself; otherwise the same as
  /// [at].
  final DateTime about;
  final DayTime? prayer;
  final bool friday;
}

/// The alerts for the coming [days], in order.
///
/// At most [limit] are returned (phones may restrict how many can wait).
List<PlannedAlert> planAlerts({
  required DateTime now,
  required Place place,
  required PrayerSettings settings,
  required AlertSettings alerts,
  Masjid? masjid,
  int days = 60,
  int? limit,
}) {
  // An alert of this very minute may not have been shown yet.
  final from = now.subtract(const Duration(minutes: 1));
  final today = place.clock(now);
  final plan = <PlannedAlert>[];
  void add(PlannedAlert alert) {
    if (alert.mode != AlertMode.off && alert.at.isAfter(from)) plan.add(alert);
  }

  // Yesterday is included because Isha can fall after midnight in far places.
  for (var offset = -1; offset < days; offset++) {
    final day = calculatePrayerDay(
      DateTime.utc(today.year, today.month, today.day + offset),
      place,
      settings,
    );
    if (day.isFriday) {
      final at = instantAt(day.date, alerts.fridayMinute, place);
      add(
        PlannedAlert(
          kind: AlertKind.friday,
          mode: alerts.friday,
          at: at,
          until: at.add(lateLimit),
          about: at,
          friday: true,
        ),
      );
    }
    for (final prayer in DayTime.values.where((t) => t.isPrayer)) {
      final friday = day.isFriday && prayer == DayTime.dhuhr;
      add(
        PlannedAlert(
          kind: AlertKind.adhan,
          mode: alerts.adhanMode(prayer),
          prayer: prayer,
          friday: friday,
          at: day[prayer],
          until: day[prayer].add(lateLimit),
          about: day[prayer],
        ),
      );
      if (masjid == null) continue;
      // A reminder before the Jumu'ah prayer would ring during the khutbah.
      final khutbah = friday ? khutbahTime(masjid, day, place) : null;
      final start = khutbah ?? iqamahTime(masjid, prayer, day, place);
      if (start == null) continue;
      add(
        PlannedAlert(
          kind: khutbah == null ? AlertKind.iqamah : AlertKind.khutbah,
          mode: alerts.iqamahMode(prayer),
          prayer: prayer,
          friday: friday,
          at: start.subtract(Duration(minutes: alerts.reminderMinutes)),
          until: start,
          about: start,
        ),
      );
    }
  }
  plan.sort((a, b) => a.at.compareTo(b.at));
  if (plan.isEmpty) return plan;

  // Two "please open the app" alerts: a day before the plan ends, and at its
  // end.
  const renewals = 2;
  if (limit != null && plan.length > limit - renewals) {
    plan.length = limit - renewals;
  }
  final end = plan.last.at.add(const Duration(minutes: 10));
  for (final at in [end.subtract(const Duration(days: 1)), end]) {
    add(
      PlannedAlert(
        kind: AlertKind.renew,
        mode: AlertMode.tone,
        at: at,
        until: at.add(const Duration(days: 7)),
        about: at,
      ),
    );
  }
  return plan..sort((a, b) => a.at.compareTo(b.at));
}
