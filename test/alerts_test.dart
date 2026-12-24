import 'dart:io';

import 'package:ashhadu/domain/alert_sounds.dart';
import 'package:ashhadu/domain/alerts.dart';
import 'package:ashhadu/domain/masjid.dart';
import 'package:ashhadu/domain/place.dart';
import 'package:ashhadu/domain/prayer_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

const kozhikode = Place(
  latitude: 11.2451,
  longitude: 75.7755,
  utcOffset: indianTime,
);
const settings = PrayerSettings();
const allOff = {
  DayTime.fajr: AlertMode.off,
  DayTime.dhuhr: AlertMode.off,
  DayTime.asr: AlertMode.off,
  DayTime.maghrib: AlertMode.off,
  DayTime.isha: AlertMode.off,
};
const minute = Duration(minutes: 1);
const nothing = AlertSettings(adhan: allOff, friday: AlertMode.off);

void main() {
  // Wednesday 23 December 2026, 12:30 am in India: before Fajr.
  final now = DateTime.utc(2026, 12, 22, 19);

  List<PlannedAlert> plan({
    DateTime? at,
    AlertSettings alerts = const AlertSettings(),
    PrayerSettings prayer = settings,
    Masjid? masjid,
    int days = 7,
    int? limit,
  }) => planAlerts(
    now: at ?? now,
    place: kozhikode,
    settings: prayer,
    alerts: alerts,
    masjid: masjid,
    days: days,
    limit: limit,
  );

  Iterable<PlannedAlert> of(List<PlannedAlert> all, AlertKind kind) =>
      all.where((a) => a.kind == kind);

  test('five adhan alerts a day at exactly the calculated times', () {
    final adhan = of(plan(), AlertKind.adhan).toList();
    expect(adhan, hasLength(35));
    final expected = [
      for (var d = 23; d < 30; d++)
        for (final t in DayTime.values.where((t) => t.isPrayer))
          calculatePrayerDay(DateTime.utc(2026, 12, d), kozhikode, settings)[t],
    ];
    expect([for (final a in adhan) a.at], expected);
    expect([for (final a in adhan) a.about], expected);
  });

  test('an adhan alert is still shown when Android is an hour late', () {
    final fajr = plan().first;
    expect(
      fajr.until.isAfter(fajr.at.add(const Duration(minutes: 61))),
      isTrue,
    );
  });

  test('sunrise never has an alert', () {
    expect(plan().any((a) => a.prayer == DayTime.sunrise), isFalse);
  });

  test('uses the minute adjustments', () {
    final fajr = plan(
      prayer: const PrayerSettings(adjustments: {DayTime.fajr: 4}),
    ).first;
    expect(fajr.at, plan().first.at.add(const Duration(minutes: 4)));
  });

  test('past alerts are left out, but not one from this very minute', () {
    final asr = calculatePrayerDay(
      DateTime.utc(2026, 12, 23),
      kozhikode,
      settings,
    )[DayTime.asr];
    expect(plan(at: asr.add(minute ~/ 2)).first.prayer, DayTime.asr);
    expect(plan(at: asr.add(minute)).first.prayer, DayTime.maghrib);
  });

  test('a prayer that is off has no alert', () {
    final all = plan(
      alerts: const AlertSettings(adhan: {DayTime.asr: AlertMode.off}),
    );
    expect(of(all, AlertKind.adhan), hasLength(28));
    expect(all.any((a) => a.prayer == DayTime.asr), isFalse);
  });

  test('nothing at all when everything is off', () {
    expect(plan(alerts: nothing), isEmpty);
    expect(nothing.anyOn, isFalse);
    expect(const AlertSettings().anyOn, isTrue);
  });

  group('iqamah reminders', () {
    const on = AlertSettings(
      adhan: allOff,
      friday: AlertMode.off,
      iqamah: {DayTime.dhuhr: AlertMode.vibrate, DayTime.asr: AlertMode.tone},
    );
    const masjid = Masjid(
      id: '1',
      name: 'M',
      rules: {
        DayTime.dhuhr: AfterAdhan(15),
        DayTime.asr: FixedTime(16 * 60 + 15), // 4:15 pm
      },
    );

    test('need a masjid', () => expect(plan(alerts: on), isEmpty));

    test('come before the iqamah and stop being useful at it', () {
      final asr = plan(
        alerts: on,
        masjid: masjid,
      ).firstWhere((a) => a.prayer == DayTime.asr);
      expect(asr.about, DateTime.utc(2026, 12, 23, 10, 45));
      expect(asr.at, DateTime.utc(2026, 12, 23, 10, 35));
      expect(asr.until, asr.about);
      expect(asr.mode, AlertMode.tone);
    });

    test('Friday: none until its times are set', () {
      final dhuhr = plan(
        alerts: on,
        masjid: masjid,
      ).where((a) => a.prayer == DayTime.dhuhr);
      expect(dhuhr, hasLength(6));
      expect(dhuhr.any((a) => a.friday), isFalse);
    });

    test('Friday: before the khutbah, not during it', () {
      const friday = Masjid(id: '1', name: 'M', khutbah: 760, jumuah: 780);
      final alert = plan(
        alerts: on,
        masjid: friday,
      ).singleWhere((a) => a.friday);
      expect(alert.kind, AlertKind.khutbah);
      expect(alert.about, DateTime.utc(2026, 12, 25, 7, 10)); // 12:40 pm
      expect(alert.at, DateTime.utc(2026, 12, 25, 7));
    });

    test('Friday: before the prayer if no khutbah time is set', () {
      const friday = Masjid(id: '1', name: 'M', jumuah: 780);
      final alert = plan(
        alerts: on,
        masjid: friday,
      ).singleWhere((a) => a.friday);
      expect(alert.kind, AlertKind.iqamah);
      expect(alert.about, DateTime.utc(2026, 12, 25, 7, 30));
    });
  });

  test('one reminder on Friday morning, at the chosen time', () {
    final all = plan(
      days: 14,
      alerts: const AlertSettings(adhan: allOff, fridayMinute: 6 * 60 + 15),
    );
    expect(of(all, AlertKind.friday).map((a) => a.at), [
      DateTime.utc(2026, 12, 25, 0, 45), // 6:15 am in India
      DateTime.utc(2027, 1, 1, 0, 45),
    ]);
  });

  test('asks to open the app a day before and at the end of the plan', () {
    final all = plan();
    final renew = of(all, AlertKind.renew).toList();
    expect(renew, hasLength(2));
    expect(all.last, renew.last);
    expect(renew.last.at.difference(renew.first.at), const Duration(days: 1));
  });

  test('stays within the limit and in order', () {
    final all = plan(days: 60, limit: 60);
    expect(all, hasLength(60));
    expect(of(all, AlertKind.renew), hasLength(2));
    for (var i = 1; i < all.length; i++) {
      expect(all[i].at.isBefore(all[i - 1].at), isFalse);
    }
  });

  test('settings survive saving, and bad data falls back', () {
    const saved = AlertSettings(
      adhan: {DayTime.fajr: AlertMode.vibrate},
      iqamah: {DayTime.isha: AlertMode.silent},
      reminderMinutes: 15,
      friday: AlertMode.vibrate,
      fridayMinute: 400,
      adhanSound: AdhanSound.klcc2,
      iqamahSound: IqamahSound.ramadan,
    );
    final loaded = AlertSettings.fromJson(saved.toJson());
    expect(loaded.toJson(), saved.toJson());
    final bad = AlertSettings.fromJson({
      'adhan': {'fajr': 'loud', 'nonsense': 'tone'},
      'iqamah': 3,
      'reminderMinutes': 0,
      'friday': 'x',
      'fridayMinute': 1440,
      'adhanSound': 'x',
    });
    expect(bad.adhanMode(DayTime.fajr), AlertMode.adhan);
    expect(bad.iqamahMode(DayTime.fajr), AlertMode.off);
    expect(bad.reminderMinutes, defaultReminderMinutes);
    expect(bad.friday, AlertMode.tone);
    expect(bad.fridayMinute, defaultFridayMinute);
    expect(bad.adhanSound, AdhanSound.azeez);
    expect(bad.iqamahSound, IqamahSound.zacker2);
  });

  test('no recording reuses the id of a retired one', () {
    // Android would keep playing the old sound.
    expect(
      {
        for (final s in <AlertSound>[
          ...AdhanSound.values,
          ...IqamahSound.values,
        ])
          s.id,
      }.intersection(retiredSoundIds),
      isEmpty,
    );
  });

  test('every recording has its file', () {
    for (final sound in <AlertSound>[
      ...AdhanSound.values,
      ...IqamahSound.values,
    ]) {
      for (final path in [
        'android/app/src/main/res/raw/${sound.id}.ogg',
        'web/sounds/${sound.id}.mp3',
      ]) {
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    }
  });
}
