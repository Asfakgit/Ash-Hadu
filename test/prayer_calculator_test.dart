import 'dart:convert';
import 'dart:io';

import 'package:ashhadu/domain/place.dart';
import 'package:ashhadu/domain/prayer_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

const kozhikode = Place(
  latitude: 11.2451,
  longitude: 75.7755,
  utcOffset: indianTime,
);

int minuteOfDay(DateTime clock) => clock.hour * 60 + clock.minute;

void main() {
  group('matches independent reference times', () {
    final rows = jsonDecode(
      File('test/fixtures/aladhan_karachi.json').readAsStringSync(),
    ) as List;

    test('fixture is complete', () => expect(rows, hasLength(36)));

    for (final row in rows) {
      test('${row['town']} ${row['date']} hanafi=${row['hanafi']}', () {
        final place = Place(
          latitude: row['lat'] as double,
          longitude: row['lng'] as double,
          utcOffset: indianTime,
        );
        final date = DateTime.parse(row['date'] as String);
        final day = calculatePrayerDay(
          date,
          place,
          PrayerSettings(hanafiAsr: row['hanafi'] as bool),
        );
        for (final time in DayTime.values) {
          final clock = place.clock(day[time]);
          expect(clock.day, date.day, reason: '${time.name} is on this date');
          final [h, m] = (row[time.name] as String).split(':');
          // Our library adds 1 minute to Dhuhr for this method, so that it is
          // never shown before the sun has passed its highest point.
          final expected =
              int.parse(h) * 60 +
              int.parse(m) +
              (time == DayTime.dhuhr ? 1 : 0);
          expect(
            (minuteOfDay(clock) - expected).abs(),
            // Aladhan's Asr drifts by up to 2 minutes near the equinoxes, so
            // Asr is checked more strictly below.
            lessThanOrEqualTo(time == DayTime.asr ? 2 : 1),
            reason: '${time.name}: got $clock, expected ${row[time.name]}',
          );
        }
        // Worked out separately from the NOAA solar position formulas.
        final [h, m, sec] = (row['asr_solar'] as String).split(':');
        final solar = int.parse(h) * 3600 + int.parse(m) * 60 + int.parse(sec);
        expect(
          (minuteOfDay(place.clock(day[DayTime.asr])) * 60 - solar).abs(),
          lessThanOrEqualTo(60),
          reason: 'Asr against ${row['asr_solar']}',
        );
      });
    }
  });

  test('times are in order on every day of 2026 and 2027', () {
    for (var i = 0; i < 730; i++) {
      final date = DateTime.utc(2026, 1, 1 + i);
      for (final hanafi in [false, true]) {
        final day = calculatePrayerDay(
          date,
          kozhikode,
          PrayerSettings(hanafiAsr: hanafi),
        );
        for (var t = 1; t < DayTime.values.length; t++) {
          expect(
            day[DayTime.values[t]].isAfter(day[DayTime.values[t - 1]]),
            isTrue,
            reason: '$date ${DayTime.values[t]}',
          );
        }
      }
    }
  });

  test('defaults are Karachi and Shafi Asr', () {
    const settings = PrayerSettings();
    expect(settings.method, PrayerMethod.karachi);
    expect(settings.hanafiAsr, isFalse);
  });

  test('adjustments move only their own time, by exact minutes', () {
    final date = DateTime.utc(2026, 12, 23);
    final plain = calculatePrayerDay(date, kozhikode, const PrayerSettings());
    final moved = calculatePrayerDay(
      date,
      kozhikode,
      const PrayerSettings(adjustments: {DayTime.fajr: -3, DayTime.isha: 5}),
    );
    final differences = {
      for (final t in DayTime.values)
        t: moved[t].difference(plain[t]).inMinutes,
    };
    expect(differences, {
      DayTime.fajr: -3,
      DayTime.sunrise: 0,
      DayTime.dhuhr: 0,
      DayTime.asr: 0,
      DayTime.maghrib: 0,
      DayTime.isha: 5,
    });
  });

  test('every method gives ordered times', () {
    for (final method in PrayerMethod.values) {
      final day = calculatePrayerDay(
        DateTime.utc(2026, 6, 21),
        kozhikode,
        PrayerSettings(method: method),
      );
      expect(day[DayTime.fajr].isBefore(day[DayTime.sunrise]), isTrue);
      expect(day[DayTime.isha].isAfter(day[DayTime.maghrib]), isTrue);
    }
  });

  group('next prayer', () {
    const settings = PrayerSettings();
    final date = DateTime.utc(2026, 12, 23);
    final day = calculatePrayerDay(date, kozhikode, settings);
    const second = Duration(seconds: 1);

    test('skips sunrise', () {
      expect(
        nextPrayer(day[DayTime.fajr].add(second), kozhikode, settings).prayer,
        DayTime.dhuhr,
      );
    });

    test('at the exact time, the following prayer is next', () {
      expect(
        nextPrayer(
          day[DayTime.asr].subtract(second),
          kozhikode,
          settings,
        ).prayer,
        DayTime.asr,
      );
      expect(
        nextPrayer(day[DayTime.asr], kozhikode, settings).prayer,
        DayTime.maghrib,
      );
    });

    test('after Isha it is tomorrow\'s Fajr, before and after midnight', () {
      final tomorrow = calculatePrayerDay(
        DateTime.utc(2026, 12, 24),
        kozhikode,
        settings,
      )[DayTime.fajr];
      for (final now in [
        day[DayTime.isha].add(second),
        // 00:30 on the 24th in India, which is still the 23rd in UTC.
        DateTime.utc(2026, 12, 23, 19),
      ]) {
        final next = nextPrayer(now, kozhikode, settings);
        expect(next.prayer, DayTime.fajr);
        expect(next.at, tomorrow);
      }
    });

    test('crosses the end of a year', () {
      final next = nextPrayer(
        DateTime.utc(2026, 12, 31, 18),
        kozhikode,
        settings,
      );
      expect(next.prayer, DayTime.fajr);
      expect(kozhikode.clock(next.at).year, 2027);
    });
  });

  test('settings survive saving; damaged values fall back safely', () {
    const settings = PrayerSettings(
      method: PrayerMethod.mwl,
      hanafiAsr: true,
      adjustments: {DayTime.asr: 2},
    );
    final restored = PrayerSettings.fromJson(
      jsonDecode(jsonEncode(settings.toJson())) as Map<String, dynamic>,
    );
    expect(restored.toJson(), settings.toJson());

    final damaged = PrayerSettings.fromJson({
      'method': 'gone',
      'adjustments': {'asr': 999, 'fajr': 'x'},
    });
    expect(damaged.method, PrayerMethod.karachi);
    expect(damaged.adjustments, {DayTime.asr: maxAdjustment});
  });
}
