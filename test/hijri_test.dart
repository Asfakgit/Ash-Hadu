import 'dart:convert';
import 'dart:io';

import 'package:ashhadu/domain/hijri_date.dart';
import 'package:ashhadu/domain/place.dart';
import 'package:ashhadu/domain/prayer_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

(int, int, int) parts(HijriDate? d) => (d!.year, d.month, d.day);

void main() {
  test('every month from 2026 to 2030 starts on the reference date', () {
    final months =
        (jsonDecode(File('test/fixtures/hijri_months.json').readAsStringSync())
                as Map)['months']
            as List;
    expect(months, hasLength(62));
    for (final entry in months) {
      final [hijri, gregorian] = (entry as String).split(' ');
      final [y, m, d] = hijri.split('-').map(int.parse).toList();
      final date = DateTime.parse(gregorian);
      expect(parts(hijriDate(date)), (y, m, d), reason: entry);
      // The day before is the last day of the previous month.
      expect(hijriDate(date, adjustment: -1)!.day, isIn([29, 30]));
    }
  });

  test('adjustment moves the date by whole days, across months', () {
    final date = DateTime.utc(2026, 12, 23);
    expect(parts(hijriDate(date)), (1448, 7, 14));
    expect(parts(hijriDate(date, adjustment: -2)), (1448, 7, 12));
    expect(parts(hijriDate(date, adjustment: 2)), (1448, 7, 16));
    // 1 Ramadan 1447 is 18 February 2026.
    expect(hijriDate(DateTime.utc(2026, 2, 17), adjustment: 1)!.month, ramadan);
  });

  test('a badly wrong phone clock gives no date instead of a crash', () {
    expect(hijriDate(DateTime.utc(1930)), isNull);
    expect(hijriDate(DateTime.utc(2100)), isNull);
    for (final edge in [DateTime.utc(1938), DateTime.utc(2076, 12, 31)]) {
      for (final days in [-2, 2]) {
        expect(hijriDate(edge, adjustment: days), isNotNull);
      }
    }
  });

  group('Umm al-Qura Isha', () {
    const place = Place(
      latitude: 11.2451,
      longitude: 75.7755,
      utcOffset: indianTime,
    );
    int gap(DateTime date, {int hijri = 0, PrayerMethod? method}) {
      final day = calculatePrayerDay(
        date,
        place,
        PrayerSettings(
          method: method ?? PrayerMethod.ummAlQura,
          hijriAdjustment: hijri,
        ),
      );
      return day[DayTime.isha].difference(day[DayTime.maghrib]).inMinutes;
    }

    test('is 90 minutes after Maghrib, and 120 in Ramadan', () {
      expect(gap(DateTime.utc(2026, 2, 17)), 90);
      expect(gap(DateTime.utc(2026, 2, 18)), 120);
      expect(gap(DateTime.utc(2026, 3, 19)), 120);
      expect(gap(DateTime.utc(2026, 3, 20)), 90);
    });

    test('follows the user\'s Hijri adjustment', () {
      expect(gap(DateTime.utc(2026, 2, 18), hijri: -1), 90);
      expect(gap(DateTime.utc(2026, 2, 17), hijri: 1), 120);
    });

    test('does not affect the default method', () {
      final before = gap(
        DateTime.utc(2026, 2, 17),
        method: PrayerMethod.karachi,
      );
      final during = gap(
        DateTime.utc(2026, 2, 18),
        method: PrayerMethod.karachi,
      );
      expect((during - before).abs(), lessThanOrEqualTo(1));
    });
  });
}
