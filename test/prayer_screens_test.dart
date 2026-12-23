import 'dart:convert';
import 'dart:io';

import 'package:ashhadu/app.dart';
import 'package:ashhadu/core/app_settings.dart';
import 'package:ashhadu/domain/place.dart';
import 'package:ashhadu/features/prayer/prayer_providers.dart';
import 'package:ashhadu/services/location_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeLocation extends LocationService {
  FakeLocation([this.problem]);

  final LocationProblem? problem;

  @override
  Future<({double latitude, double longitude})> locate() async {
    if (problem case final p?) throw LocationException(p);
    return (latitude: 11.25, longitude: 75.78);
  }
}

const kozhikode =
    '{"lat":11.2451,"lng":75.7755,"ml":"കോഴിക്കോട്","en":"Kozhikode",'
    '"gps":false,"offset":330}';

void main() {
  final districts = parseDistricts(
    jsonDecode(File('assets/data/kerala_towns.json').readAsStringSync())
        as Map<String, dynamic>,
  );

  Future<SharedPreferences> open(
    WidgetTester tester, {
    Map<String, Object> saved = const {},
    LocationProblem? problem,
  }) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'locale': 'en', ...saved});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          locationServiceProvider.overrideWithValue(FakeLocation(problem)),
          districtsProvider.overrideWith((ref) => districts),
          // 1:00 pm in India: Asr is next.
          clockProvider.overrideWithValue(
            () => DateTime.utc(2026, 12, 23, 7, 30),
          ),
        ],
        child: const AshhaduApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.mosque_outlined),
      ),
    );
    await tester.pumpAndSettle();
    return prefs;
  }

  testWidgets('asks for a place, then shows times for the chosen town', (
    tester,
  ) async {
    final prefs = await open(tester);
    expect(find.text('Fajr'), findsNothing);
    await tester.tap(find.text('Choose a location'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'tirur');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tirur'));
    await tester.pumpAndSettle();
    expect(find.text('Tirur'), findsOneWidget);
    expect(find.text('Fajr'), findsOneWidget);
    expect((jsonDecode(prefs.getString('place')!) as Map)['en'], 'Tirur');
  });

  testWidgets('GPS picks the nearest town', (tester) async {
    await open(tester);
    await tester.tap(find.text('Choose a location'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Find my location (GPS)'));
    await tester.pumpAndSettle();
    expect(find.text('Near Kozhikode'), findsOneWidget);
  });

  testWidgets('a refused permission explains the alternative', (tester) async {
    await open(tester, problem: LocationProblem.deniedForever);
    await tester.tap(find.text('Choose a location'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Find my location (GPS)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('permission was not given'), findsOneWidget);
    expect(find.text('Phone settings'), findsOneWidget);
  });

  testWidgets('marks the next prayer and reacts to settings', (tester) async {
    final prefs = await open(tester, saved: {'place': kozhikode});
    expect(
      find.ancestor(of: find.text('Next'), matching: find.byType(Row)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.ancestor(of: find.text('Next'), matching: find.byType(Row)),
        matching: find.text('Asr'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hanafi'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byTooltip('Fajr: later'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.byTooltip('Fajr: later'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Fajr: later'));
    await tester.pumpAndSettle();
    expect(find.text('+1 min'), findsOneWidget);
    final saved = jsonDecode(prefs.getString('prayerSettings')!) as Map;
    expect(saved['hanafiAsr'], true);
    expect((saved['adjustments'] as Map)['fajr'], 1);
  });

  for (final locale in ['ml', 'en']) {
    for (final (is24, asr) in [(false, '3:43 PM'), (true, '15:43')]) {
      testWidgets('$locale shows $asr when 24 hour is $is24', (tester) async {
        tester.platformDispatcher.alwaysUse24HourFormatTestValue = is24;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await open(tester, saved: {'place': kozhikode, 'locale': locale});
        expect(find.text(asr), findsOneWidget);
      });
    }
  }

  testWidgets('screens fit at the largest Malayalam text', (tester) async {
    await open(
      tester,
      saved: {'place': kozhikode, 'locale': 'ml', 'textScale': 1.6},
    );
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
