import 'place.dart';
import 'prayer_calculator.dart';

const maxIqamahDelay = 90;
const _minutesInDay = 24 * 60;

/// How a masjid sets the iqamah of one prayer.
sealed class IqamahRule {
  const IqamahRule();

  Map<String, Object?> toJson() => switch (this) {
    AfterAdhan(:final minutes) => {'after': minutes},
    FixedTime(:final minuteOfDay) => {'at': minuteOfDay},
  };

  /// Null if [json] is not a valid rule.
  static IqamahRule? fromJson(Object? json) => switch (json) {
    {'after': final int m} when m >= 0 && m <= maxIqamahDelay => AfterAdhan(m),
    {'at': final int m} when _isMinuteOfDay(m) => FixedTime(m),
    _ => null,
  };
}

class AfterAdhan extends IqamahRule {
  const AfterAdhan(this.minutes);

  final int minutes;

  @override
  bool operator ==(Object other) =>
      other is AfterAdhan && other.minutes == minutes;

  @override
  int get hashCode => Object.hash(AfterAdhan, minutes);
}

/// The same clock time every day, as minutes after midnight.
class FixedTime extends IqamahRule {
  const FixedTime(this.minuteOfDay);

  final int minuteOfDay;

  @override
  bool operator ==(Object other) =>
      other is FixedTime && other.minuteOfDay == minuteOfDay;

  @override
  int get hashCode => Object.hash(FixedTime, minuteOfDay);
}

bool _isMinuteOfDay(int m) => m >= 0 && m < _minutesInDay;

/// Starting values for a new masjid; the user sets the real ones.
const defaultIqamahRules = <DayTime, IqamahRule>{
  DayTime.fajr: AfterAdhan(20),
  DayTime.dhuhr: AfterAdhan(15),
  DayTime.asr: AfterAdhan(15),
  DayTime.maghrib: AfterAdhan(5),
  DayTime.isha: AfterAdhan(15),
};

class Masjid {
  const Masjid({
    required this.id,
    required this.name,
    this.rules = defaultIqamahRules,
    this.khutbah,
    this.jumuah,
  });

  final String id;
  final String name;

  /// One rule for each of the five prayers.
  final Map<DayTime, IqamahRule> rules;

  /// Friday clock times as minutes after midnight; null until the user sets
  /// them.
  final int? khutbah;
  final int? jumuah;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'rules': {for (final e in rules.entries) e.key.name: e.value.toJson()},
    'khutbah': khutbah,
    'jumuah': jumuah,
  };

  static Masjid fromJson(Map<String, dynamic> json) {
    final saved = json['rules'];
    int? minute(String key) => switch (json[key]) {
      final int m when _isMinuteOfDay(m) => m,
      _ => null,
    };
    return Masjid(
      id: json['id'] as String,
      name: json['name'] as String,
      rules: {
        for (final MapEntry(:key, :value) in defaultIqamahRules.entries)
          key:
              (saved is Map ? IqamahRule.fromJson(saved[key.name]) : null) ??
              value,
      },
      khutbah: minute('khutbah'),
      jumuah: minute('jumuah'),
    );
  }
}

/// The UTC instant of a clock time on [date] at [place].
DateTime instantAt(DateTime date, int minuteOfDay, Place place) {
  final (h, m) = (minuteOfDay ~/ 60, minuteOfDay % 60);
  final offset = place.utcOffset;
  return offset == null
      ? DateTime(date.year, date.month, date.day, h, m).toUtc()
      : DateTime.utc(date.year, date.month, date.day, h, m).subtract(offset);
}

/// When the congregation starts, as a UTC instant.
///
/// On Fridays the Dhuhr entry is the Jumu'ah prayer, which is null if the user
/// has not set it. [ignoreFriday] gives the ordinary Dhuhr iqamah instead.
DateTime? iqamahTime(
  Masjid masjid,
  DayTime prayer,
  PrayerDay day,
  Place place, {
  bool ignoreFriday = false,
}) {
  if (prayer == DayTime.dhuhr && day.isFriday && !ignoreFriday) {
    final minute = masjid.jumuah;
    return minute == null ? null : instantAt(day.date, minute, place);
  }
  return switch (masjid.rules[prayer]) {
    AfterAdhan(:final minutes) => day[prayer].add(Duration(minutes: minutes)),
    FixedTime(:final minuteOfDay) => instantAt(day.date, minuteOfDay, place),
    null => null,
  };
}

/// The khutbah time if [day] is a Friday and the user has set it.
DateTime? khutbahTime(Masjid masjid, PrayerDay day, Place place) =>
    switch (masjid.khutbah) {
      final minute? when day.isFriday => instantAt(day.date, minute, place),
      _ => null,
    };

/// The saved masjids and which of them is in use.
class MasjidList {
  const MasjidList({this.items = const [], this.selectedId});

  final List<Masjid> items;
  final String? selectedId;

  Masjid? get selected =>
      items.where((m) => m.id == selectedId).firstOrNull ?? items.firstOrNull;

  /// Adds [masjid], or replaces the one with its id. A new one is selected.
  MasjidList save(Masjid masjid) {
    final exists = items.any((m) => m.id == masjid.id);
    return MasjidList(
      items: exists
          ? [for (final m in items) m.id == masjid.id ? masjid : m]
          : [...items, masjid],
      selectedId: exists ? selectedId : masjid.id,
    );
  }

  MasjidList select(String id) => MasjidList(items: items, selectedId: id);

  MasjidList remove(String id) => MasjidList(
    items: [
      for (final m in items)
        if (m.id != id) m,
    ],
    selectedId: selectedId == id ? null : selectedId,
  );

  Map<String, Object?> toJson() => {
    'items': [for (final m in items) m.toJson()],
    'selected': selectedId,
  };

  static MasjidList fromJson(Map<String, dynamic> json) => MasjidList(
    items: [
      for (final m in json['items'] as List)
        Masjid.fromJson(m as Map<String, dynamic>),
    ],
    selectedId: json['selected'] as String?,
  );
}
