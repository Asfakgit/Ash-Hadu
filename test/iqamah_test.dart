import 'dart:convert';

import 'package:ashhadu/domain/masjid.dart';
import 'package:ashhadu/domain/place.dart';
import 'package:ashhadu/domain/prayer_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

const place = Place(
  latitude: 11.2451,
  longitude: 75.7755,
  utcOffset: indianTime,
);

Masjid masjid({
  Map<DayTime, IqamahRule> rules = const {},
  int? khutbah,
  int? jumuah,
}) => Masjid(
  id: '1',
  name: 'Test',
  rules: {...defaultIqamahRules, ...rules},
  khutbah: khutbah,
  jumuah: jumuah,
);

PrayerDay dayOf(int year, int month, int day) => calculatePrayerDay(
  DateTime.utc(year, month, day),
  place,
  const PrayerSettings(),
);

void main() {
  final wednesday = dayOf(2026, 12, 23);
  final friday = dayOf(2026, 12, 25);

  test('minutes after adhan follow the adhan through the year', () {
    final m = masjid(rules: {DayTime.fajr: const AfterAdhan(25)});
    for (var i = 0; i < 365; i++) {
      final day = dayOf(2027, 1, 1 + i);
      expect(
        iqamahTime(m, DayTime.fajr, day, place)!.difference(day[DayTime.fajr]),
        const Duration(minutes: 25),
      );
    }
  });

  test('minutes after an adjusted adhan include the adjustment', () {
    final adjusted = calculatePrayerDay(
      wednesday.date,
      place,
      const PrayerSettings(adjustments: {DayTime.asr: 4}),
    );
    final plain = iqamahTime(masjid(), DayTime.asr, wednesday, place)!;
    final moved = iqamahTime(masjid(), DayTime.asr, adjusted, place)!;
    expect(moved.difference(plain).inMinutes, 4);
  });

  test('a fixed time is the same clock time every day', () {
    final m = masjid(rules: {DayTime.isha: const FixedTime(20 * 60 + 15)});
    for (var i = 0; i < 365; i++) {
      final day = dayOf(2027, 1, 1 + i);
      final clock = place.clock(iqamahTime(m, DayTime.isha, day, place)!);
      expect((clock.hour, clock.minute), (20, 15));
      expect(
        (clock.year, clock.month, clock.day),
        (day.date.year, day.date.month, day.date.day),
      );
    }
  });

  test('an early fixed Fajr stays on the right date despite UTC', () {
    final at = instantAt(DateTime.utc(2027, 1, 1), 5 * 60, place);
    expect(at, DateTime.utc(2026, 12, 31, 23, 30));
  });

  test('without a fixed offset the phone\'s time zone is used', () {
    const gps = Place(latitude: 11.25, longitude: 75.78, isGps: true);
    expect(
      instantAt(DateTime.utc(2026, 12, 23), 13 * 60 + 5, gps),
      DateTime(2026, 12, 23, 13, 5).toUtc(),
    );
  });

  test('a fixed time that the adhan has overtaken can be detected', () {
    final m = masjid(rules: {DayTime.maghrib: const FixedTime(18 * 60 + 20)});
    bool early(PrayerDay day) => iqamahTime(
      m,
      DayTime.maghrib,
      day,
      place,
    )!.isBefore(day[DayTime.maghrib]);
    // Maghrib is 6:10 pm in December but about 6:50 pm in June.
    expect(early(wednesday), isFalse);
    expect(early(dayOf(2027, 6, 21)), isTrue);
  });

  test('sunrise has no iqamah', () {
    expect(iqamahTime(masjid(), DayTime.sunrise, wednesday, place), isNull);
  });

  group('Friday', () {
    final m = masjid(khutbah: 12 * 60 + 40, jumuah: 13 * 60);

    test('is recognised from the date at the place', () {
      expect(friday.isFriday, isTrue);
      expect(wednesday.isFriday, isFalse);
      // 1:00 am on Friday in India is still Thursday in UTC.
      final early = place.clock(DateTime.utc(2026, 12, 24, 19, 30));
      expect(
        calculatePrayerDay(early, place, const PrayerSettings()).isFriday,
        isTrue,
      );
    });

    test('uses the Jumu\'ah time in place of the Dhuhr iqamah', () {
      expect(
        iqamahTime(m, DayTime.dhuhr, friday, place),
        DateTime.utc(2026, 12, 25, 7, 30),
      );
      expect(khutbahTime(m, friday, place), DateTime.utc(2026, 12, 25, 7, 10));
    });

    test('leaves other days and other prayers alone', () {
      expect(khutbahTime(m, wednesday, place), isNull);
      expect(
        iqamahTime(m, DayTime.dhuhr, wednesday, place),
        wednesday[DayTime.dhuhr].add(const Duration(minutes: 15)),
      );
      expect(
        iqamahTime(m, DayTime.asr, friday, place),
        friday[DayTime.asr].add(const Duration(minutes: 15)),
      );
    });

    test('shows nothing rather than guessing when Jumu\'ah is not set', () {
      expect(iqamahTime(masjid(), DayTime.dhuhr, friday, place), isNull);
      expect(khutbahTime(masjid(), friday, place), isNull);
      expect(
        iqamahTime(masjid(), DayTime.dhuhr, friday, place, ignoreFriday: true),
        friday[DayTime.dhuhr].add(const Duration(minutes: 15)),
      );
    });
  });

  group('saved masjids', () {
    const a = Masjid(id: 'a', name: 'A');
    const b = Masjid(id: 'b', name: 'B');
    final both = const MasjidList().save(a).save(b);

    test('a new one is selected; switching and editing keep the order', () {
      expect(both.selected!.id, 'b');
      final edited = both.select('a').save(const Masjid(id: 'b', name: 'B2'));
      expect(edited.selected!.id, 'a');
      expect(edited.items.map((m) => m.name), ['A', 'B2']);
    });

    test('deleting the selected one falls back to another', () {
      expect(both.remove('b').selected!.id, 'a');
      expect(both.remove('a').selected!.id, 'b');
      expect(both.remove('a').remove('b').selected, isNull);
    });

    test('survive saving; damaged rules fall back to defaults', () {
      final list = both.save(
        masjid(
          rules: {DayTime.isha: const FixedTime(1215)},
          khutbah: 760,
          jumuah: 780,
        ),
      );
      Map<String, dynamic> roundTrip(Object? o) =>
          jsonDecode(jsonEncode(o)) as Map<String, dynamic>;
      final restored = MasjidList.fromJson(roundTrip(list.toJson()));
      expect(restored.toJson(), list.toJson());
      expect(restored.selected!.rules[DayTime.isha], const FixedTime(1215));

      final damaged = Masjid.fromJson({
        'id': 'x',
        'name': 'X',
        'khutbah': 5000,
        'rules': {
          'fajr': {'after': -5},
          'isha': 'x',
        },
      });
      expect(damaged.rules, defaultIqamahRules);
      expect(damaged.khutbah, isNull);
    });
  });
}
