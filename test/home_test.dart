import 'dart:convert';

import 'package:ashhadu/app.dart';
import 'package:ashhadu/core/app_settings.dart';
import 'package:ashhadu/features/prayer/prayer_providers.dart';
import 'package:flutter/services.dart';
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

void main() {
  late DateTime now;

  Future<SharedPreferences> open(
    WidgetTester tester,
    DateTime start, {
    Map<String, Object> saved = const {'place': kozhikode},
  }) async {
    now = start;
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'locale': 'en', ...saved});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => now),
        ],
        child: const AshhaduApp(),
      ),
    );
    await tester.pump();
    return prefs;
  }

  Future<void> advance(WidgetTester tester, Duration by) async {
    now = now.add(by);
    await tester.pump(by);
    await tester.pump();
  }

  testWidgets('asks for a place first', (tester) async {
    await open(tester, DateTime.utc(2026, 12, 23, 7), saved: {});
    expect(find.text('Choose a location'), findsOneWidget);
  });

  testWidgets('counts down and moves on at the prayer time', (tester) async {
    // Asr is 3:43 pm, 10:13 in UTC.
    await open(tester, DateTime.utc(2026, 12, 23, 10, 12, 57));
    expect(find.text('14 Rajab 1448'), findsOneWidget);
    expect(find.text('Wednesday, December 23, 2026'), findsOneWidget);
    expect(find.text('00:00:03'), findsOneWidget);
    await advance(tester, const Duration(seconds: 1));
    expect(find.text('00:00:02'), findsOneWidget);
    await advance(tester, const Duration(seconds: 2));
    // Maghrib is 6:10 pm.
    expect(find.text('02:27:00'), findsOneWidget);
    expect(find.text('Maghrib'), findsWidgets);
  });

  testWidgets('catches up after the phone has been asleep', (tester) async {
    await open(tester, DateTime.utc(2026, 12, 23, 7));
    final binding = tester.binding;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now = DateTime.utc(2026, 12, 24, 7); // timers did not run meanwhile
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(find.text('15 Rajab 1448'), findsOneWidget);
  });

  testWidgets('Friday shows Jumu\'ah and opens the Friday tab', (tester) async {
    await open(
      tester,
      DateTime.utc(2026, 12, 25, 4),
      saved: {'place': kozhikode, 'masjids': masjid},
    );
    expect(find.text("Jumu'ah"), findsWidgets);
    expect(find.text('Dhuhr'), findsNothing);
    expect(
      find.text("Khutbah 12:40 PM\nJumu'ah prayer 1:00 PM"),
      findsOneWidget,
    );
    // 9:30 am: Jumu'ah is next, and its times are not flagged as wrong.
    expect(find.text('02:58:00'), findsOneWidget);
    final error = Theme.of(tester.element(find.byType(ListView)))
        .colorScheme
        .error;
    await tester.scrollUntilVisible(find.text('1:00 PM'), 100);
    expect(
      tester.widget<Text>(find.text('1:00 PM')).style?.color,
      isNot(error),
    );
    expect(find.textContaining('before the adhan'), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, 900));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Today is Friday'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Today is Friday'));
    await tester.pumpAndSettle();
    expect(find.text('Friday'), findsNWidgets(2)); // title and tab
  });

  testWidgets('no Friday card on other days; Thursday night names Fajr', (
    tester,
  ) async {
    await open(tester, DateTime.utc(2026, 12, 24, 15));
    expect(find.text('Today is Friday'), findsNothing);
    expect(find.text('Fajr'), findsWidgets);
  });

  testWidgets('Hijri adjustment changes Home, is saved, and stops at 2', (
    tester,
  ) async {
    final prefs = await open(tester, DateTime.utc(2026, 12, 23, 7));
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byTooltip('One day later'), 200);
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('One day later'), warnIfMissed: false);
      await tester.pumpAndSettle();
    }
    expect(find.text('+2 days'), findsOneWidget);
    expect(
      (jsonDecode(prefs.getString('prayerSettings')!)
          as Map)['hijriAdjustment'],
      2,
    );
    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    expect(find.text('16 Rajab 1448'), findsOneWidget);
  });

  testWidgets('fits a small phone in Malayalam at the largest size', (
    tester,
  ) async {
    final font = FontLoader('NotoSansMalayalam')
      ..addFont(rootBundle.load('assets/fonts/NotoSansMalayalam-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/NotoSansMalayalam-Bold.ttf'));
    await tester.runAsync(font.load);
    await open(
      tester,
      DateTime.utc(2026, 12, 25, 4),
      saved: {
        'locale': 'ml',
        'textScale': 1.6,
        'place': kozhikode,
        'masjids': masjid,
      },
    );
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
