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

void main() {
  Future<void> open(
    WidgetTester tester, {
    DateTime? now,
    Map<String, Object> saved = const {},
    String button = 'Monthly timetable',
  }) async {
    tester.view.physicalSize = const Size(360, 640);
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
          clockProvider.overrideWithValue(
            () => now ?? DateTime.utc(2026, 12, 23, 7),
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
    await tester.scrollUntilVisible(
      find.text(button),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text(button));
    await tester.pumpAndSettle();
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
  }

  /// The texts in the row that starts with [date], left to right.
  List<String?> row(WidgetTester tester, String date) => tester
      .widgetList<Text>(
        find.descendant(
          of: find
              .ancestor(of: find.text(date), matching: find.byType(Row))
              .first,
          matching: find.byType(Text),
        ),
      )
      .map((t) => t.data)
      .toList();

  testWidgets('opens at today with the same times as the day view', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Jumada al-Akhirah – Rajab 1448'), findsOne);
    expect(row(tester, '23 Wed'), [
      '23 Wed',
      '14',
      '5:26',
      '6:42',
      '12:27',
      '3:43',
      '6:10',
      '7:26',
    ]);
  });

  testWidgets('moves between months and back, across a year', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('January 2027'), findsOneWidget);
    expect(find.text('1 Fri'), findsOneWidget);
    await tester.tap(find.byTooltip('This month'));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('23 Wed'), findsOneWidget);
  });

  testWidgets('on the 31st, the next month is not skipped; leap day shows', (
    tester,
  ) async {
    await open(tester, now: DateTime.utc(2028, 1, 31, 7));
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('February 2028'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(find.text('29 Tue'), findsOneWidget);
  });

  testWidgets('includes the user\'s adjustments', (tester) async {
    await open(
      tester,
      saved: {
        'prayerSettings':
            '{"method":"karachi","adjustments":{"fajr":-3},'
            '"hijriAdjustment":1}',
      },
    );
    expect(row(tester, '23 Wed').take(3), ['23 Wed', '15', '5:23']);
  });

  testWidgets('Malayalam at the largest size keeps times readable', (
    tester,
  ) async {
    final font = FontLoader('NotoSansMalayalam')
      ..addFont(rootBundle.load('assets/fonts/NotoSansMalayalam-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/NotoSansMalayalam-Bold.ttf'));
    await tester.runAsync(font.load);
    await open(
      tester,
      saved: {'locale': 'ml', 'textScale': 1.6},
      button: 'മാസത്തെ സമയപ്പട്ടിക',
    );
    expect(tester.takeException(), isNull);
    // Not shrunk: painted at the height its font size asks for.
    final time = find.text('5:26').last;
    expect(tester.getRect(time).height, greaterThanOrEqualTo(13 * 1.6));
    // The last column can be reached by scrolling sideways.
    await tester.drag(find.byType(ListView).last, const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('7:26').last).right,
      lessThanOrEqualTo(360),
    );
  });
}
