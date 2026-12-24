import 'dart:convert';

import 'package:ashhadu/app.dart';
import 'package:ashhadu/core/app_settings.dart';
import 'package:ashhadu/domain/alert_sounds.dart';
import 'package:ashhadu/domain/alerts.dart';
import 'package:ashhadu/features/prayer/prayer_providers.dart';
import 'package:ashhadu/services/alert_service.dart';
import 'package:ashhadu/services/sound_player.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kozhikode =
    '{"lat":11.2451,"lng":75.7755,"ml":"കോഴിക്കോട്","en":"Kozhikode",'
    '"gps":false,"offset":330}';
final masjid = jsonEncode({
  'items': [
    {'id': '1', 'name': 'Town Masjid', 'khutbah': 760, 'jumuah': 780},
  ],
  'selected': '1',
});

class FakeAlerts implements AlertService, SoundPlayer {
  AlertPermissions allowed = (notifications: true, exactTime: true);
  final plans = <List<AlertMessage>>[];
  final calls = <String>[];

  @override
  int? get limit => null;
  @override
  Future<AlertPermissions> permissions() async => allowed;
  @override
  Future<void> requestNotifications() async {
    calls.add('notifications');
    allowed = (notifications: true, exactTime: allowed.exactTime);
  }

  @override
  Future<void> requestExactTime() async {
    calls.add('exact');
    allowed = (notifications: allowed.notifications, exactTime: true);
  }

  @override
  Future<void> openNotificationSettings() async => calls.add('sounds');
  bool openFriday = false;
  @override
  Future<bool> takeOpenFriday() async {
    final open = openFriday;
    openFriday = false;
    return open;
  }

  @override
  Future<void> openAppSettings() async => calls.add('app');
  @override
  Future<void> schedule(
    List<AlertMessage> messages,
    Map<AlertMode, String> channelNames,
    AlertSettings settings,
  ) async {
    plans.add(messages);
    used = settings;
  }

  AlertSettings? used;
  @override
  Future<void> play(AlertSound sound) async => calls.add('play ${sound.id}');
  @override
  Future<void> stop() async => calls.add('stop');
}

void main() {
  late FakeAlerts alerts;
  setUp(() => alerts = FakeAlerts());

  Future<SharedPreferences> open(
    WidgetTester tester, {
    Map<String, Object> saved = const {},
    double width = 360,
  }) async {
    tester.view.physicalSize = Size(width, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'locale': 'en',
      'place': kozhikode,
      ...saved,
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          alertServiceProvider.overrideWithValue(alerts),
          soundPlayerProvider.overrideWithValue(alerts),
          // Wednesday 1:00 pm in India: Asr is next, at 3:43 pm.
          clockProvider.overrideWithValue(
            () => DateTime.utc(2026, 12, 23, 7, 30),
          ),
        ],
        child: const AshhaduApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    return prefs;
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> openAlerts(WidgetTester tester) async {
    await tester.tap(find.text('Settings'));
    await settle(tester);
    await tester.tap(find.text('Alerts'));
    await settle(tester);
  }

  testWidgets('plans alerts at start, with text in the app language', (
    tester,
  ) async {
    await open(tester);
    final first = alerts.plans.single.first;
    expect(first.title, 'Asr adhan: 3:43 PM');
    expect(first.body, 'Kozhikode');
    final friday = alerts.plans.single.firstWhere(
      (m) => m.alert.friday && m.alert.kind == AlertKind.adhan,
    );
    expect(friday.title, startsWith("Jumu'ah adhan: "));
  });

  testWidgets('tapping the Friday reminder opens the Friday page once', (
    tester,
  ) async {
    alerts.openFriday = true;
    await open(tester);
    await settle(tester);
    expect(find.text('Friday checklist'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await settle(tester);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
    expect(find.text('Friday checklist'), findsNothing);
  });

  testWidgets('the Friday reminder can be turned off', (tester) async {
    final prefs = await open(tester);
    expect(
      alerts.plans.last.where((m) => m.alert.kind == AlertKind.friday).first,
      isA<AlertMessage>()
          .having((m) => m.title, 'title', 'Today is Friday')
          .having((m) => m.alert.at, 'at', DateTime.utc(2026, 12, 25, 1, 30)),
    );
    await openAlerts(tester);
    await tester.tap(find.text('Friday morning reminder').last);
    await settle(tester);
    await tester.tap(find.text('Off').last);
    await settle(tester);
    expect(prefs.getString('alerts'), contains('"friday":"off"'));
    expect(
      alerts.plans.last.any((m) => m.alert.kind == AlertKind.friday),
      isFalse,
    );
  });

  testWidgets('no place, no alerts', (tester) async {
    await open(tester, saved: {'place': ''});
    expect(alerts.plans.last, isEmpty);
  });

  testWidgets('changing a prayer saves it and plans again', (tester) async {
    final prefs = await open(tester);
    await openAlerts(tester);
    alerts.plans.clear();
    await tester.tap(find.text('Asr').last);
    await settle(tester);
    await tester.tap(find.text('Off').last);
    await settle(tester);
    expect(alerts.plans.last.first.title, startsWith('Maghrib'));
    expect(prefs.getString('alerts'), contains('"asr":"off"'));
  });

  testWidgets('a voice can be heard, then chosen, without a masjid', (
    tester,
  ) async {
    final prefs = await open(tester);
    await openAlerts(tester);
    await tester.tap(find.text('Adhan voice'));
    await settle(tester);
    // A button of its own for screen readers.
    const play = 'Play Asim Javed, Allahu akbar, Allahu akbar';
    expect(
      tester.getSemantics(find.byTooltip(play)),
      isSemantics(tooltip: play, isButton: true),
    );
    await tester.tap(find.byTooltip(play));
    expect(alerts.calls, ['play adhan_javed2']);
    await tester.tap(find.text('Asim Javed'));
    await settle(tester);
    expect(alerts.calls.last, 'stop');
    expect(alerts.used?.adhanSound, AdhanSound.javed2);
    await tester.tap(find.text('Iqamah voice'));
    await settle(tester);
    await tester.tap(find.text('Mosque, Ramadan 2026').last);
    await settle(tester);
    expect(alerts.used?.iqamahSound, IqamahSound.qadramadan);
    expect(prefs.getString('alerts'), contains('"adhanSound":"javed2"'));
  });

  testWidgets('the voices are on the home screen, even without a place', (
    tester,
  ) async {
    await open(tester, saved: {'place': ''});
    await tester.tap(find.text('Iqamah voice'));
    await settle(tester);
    await tester.tap(find.byTooltip(RegExp('^Play Jarih')));
    expect(alerts.calls, ['play iqamah_jarih']);
    await tester.tap(find.text('Jarih'));
    await settle(tester);
    expect(alerts.used?.iqamahSound, IqamahSound.jarih);
  });

  testWidgets('a change made just before leaving is not lost', (tester) async {
    await open(tester);
    await openAlerts(tester);
    alerts.plans.clear();
    await tester.tap(find.text('Asr').last);
    await settle(tester);
    alerts.plans.clear();
    await tester.tap(find.text('Vibrate').last);
    await tester.pump();
    await tester.pump();
    expect(alerts.plans, isEmpty);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    expect(alerts.plans.single.first.alert.mode, AlertMode.vibrate);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
  });

  testWidgets('iqamah reminder names the masjid', (tester) async {
    await open(
      tester,
      saved: {
        'masjids': masjid,
        'alerts': '{"iqamah":{"asr":"tone"},"reminderMinutes":10}',
      },
    );
    final reminder = alerts.plans.single.firstWhere(
      (m) => m.alert.kind == AlertKind.iqamah,
    );
    expect(reminder.title, 'Asr iqamah: 3:58 PM');
    expect(reminder.body, 'Town Masjid');
  });

  testWidgets('home card leads to the permissions, then disappears', (
    tester,
  ) async {
    alerts.allowed = (notifications: false, exactTime: false);
    await open(tester);
    await tester.tap(find.text('Prayer alerts are off'));
    await settle(tester);
    await tester.tap(find.text('Allow notifications'));
    await settle(tester);
    expect(find.text('Allow notifications'), findsNothing);
    await tester.tap(find.text('Allow exact time'));
    await settle(tester);
    expect(alerts.calls, ['notifications', 'exact']);
    expect(find.text('Allow exact time'), findsNothing);
    await tester.pageBack();
    await settle(tester);
    expect(find.text('Prayer alerts are off'), findsNothing);
    expect(find.text('Alerts may come late'), findsNothing);
  });

  testWidgets('the home card can be closed for good', (tester) async {
    alerts.allowed = (notifications: false, exactTime: true);
    final prefs = await open(tester);
    await tester.tap(find.byTooltip('Hide'));
    await settle(tester);
    expect(find.text('Prayer alerts are off'), findsNothing);
    expect(prefs.getBool('alertCardHidden'), isTrue);
  });

  for (final locale in ['ml', 'en']) {
    testWidgets('fits a small phone with the largest text ($locale)', (
      tester,
    ) async {
      alerts.allowed = (notifications: false, exactTime: false);
      await open(
        tester,
        width: 320,
        saved: {'locale': locale, 'textScale': 1.6, 'masjids': masjid},
      );
      await tester.tap(find.byIcon(Icons.notifications_off_outlined).first);
      await settle(tester);
      expect(find.byIcon(Icons.volume_up_outlined), findsNWidgets(5));
      expect(tester.takeException(), isNull);
    });
  }
}
