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

String masjids(List<Map<String, Object?>> items) =>
    jsonEncode({'items': items, 'selected': items.first['id']});

const town = {
  'id': '1',
  'name': 'Town Masjid',
  'khutbah': 760,
  'jumuah': 780,
  'rules': {
    'asr': {'at': 960},
  },
};

void main() {
  Future<SharedPreferences> open(
    WidgetTester tester, {
    Map<String, Object> saved = const {},
    int day = 23,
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
            () => DateTime.utc(2026, 12, day, 6, 30), // noon in India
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

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('add a masjid, change a rule, see it on the Prayer tab', (
    tester,
  ) async {
    final prefs = await open(tester);
    expect(find.text('Iqamah'), findsNothing);
    await tester.tap(find.text('Add masjid'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add masjid').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Town Masjid');
    await scrollTo(tester, find.byTooltip('Fajr: one minute more'));
    await tester.tap(find.byTooltip('Fajr: one minute more'));
    await tester.pumpAndSettle();
    // Fajr is 5:26, so 21 minutes later is 5:47.
    expect(find.text('Today 5:47 AM'), findsOneWidget);
    await scrollTo(tester, find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Town Masjid'), findsOneWidget);
    expect(find.text('Iqamah'), findsOneWidget);
    expect(find.text('5:47 AM'), findsOneWidget);
    expect(prefs.getString('masjids'), contains('Town Masjid'));
  });

  testWidgets('a name is required', (tester) async {
    await open(tester);
    await tester.tap(find.text('Add masjid'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add masjid').last);
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, 3000));
    await tester.pumpAndSettle();
    expect(find.text("Enter the masjid's name"), findsOneWidget);
  });

  testWidgets('Friday shows Jumu\'ah and khutbah, other days Dhuhr', (
    tester,
  ) async {
    await open(
      tester,
      saved: {
        'masjids': masjids([town]),
      },
      day: 25,
    );
    expect(find.text("Jumu'ah"), findsOneWidget);
    expect(find.text('Dhuhr'), findsNothing);
    expect(find.text('Khutbah 12:40 PM'), findsOneWidget);
    expect(find.text('1:00 PM'), findsOneWidget);
  });

  testWidgets('Wednesday shows Dhuhr and the fixed Asr', (tester) async {
    await open(
      tester,
      saved: {
        'masjids': masjids([town]),
      },
    );
    expect(find.text('Dhuhr'), findsOneWidget);
    expect(find.textContaining('Khutbah'), findsNothing);
    expect(find.text('4:00 PM'), findsOneWidget);
  });

  testWidgets('switching masjid changes the times', (tester) async {
    await open(
      tester,
      saved: {
        'masjids': masjids([
          town,
          {
            'id': '2',
            'name': 'Second',
            'rules': {
              'asr': {'at': 990},
            },
          },
        ]),
      },
    );
    await tester.tap(find.text('Town Masjid'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
    expect(find.text('4:30 PM'), findsOneWidget);
  });

  testWidgets('warns when a fixed iqamah is before the adhan', (tester) async {
    await open(
      tester,
      saved: {
        'masjids': masjids([
          {
            ...town,
            'rules': {
              'asr': {'at': 900},
            },
          },
        ]),
      },
    );
    Color? colorOf(String text) =>
        tester.widget<Text>(find.text(text)).style?.color;
    final error = Theme.of(tester.element(find.byType(ListView)))
        .colorScheme
        .error;
    await scrollTo(tester, find.text('3:00 PM'));
    expect(colorOf('3:00 PM'), error);
    expect(colorOf('3:43 PM'), isNot(error));
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.textContaining('before the adhan'), findsOneWidget);
  });

  testWidgets('leaving with unsaved changes asks first', (tester) async {
    await open(
      tester,
      saved: {
        'masjids': masjids([town]),
      },
    );
    await tester.tap(find.text('Town Masjid'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Changed');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Discard your changes?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Town Masjid'), findsOneWidget);
    expect(find.text('Changed'), findsNothing);
  });

  testWidgets('delete asks first', (tester) async {
    await open(
      tester,
      saved: {
        'masjids': masjids([town]),
      },
    );
    await tester.tap(find.text('Town Masjid'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Delete'));
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Town Masjid?'), findsOneWidget);
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.text('Town Masjid'), findsNothing);
  });

  testWidgets('Malayalam: large text fits and the picker is 12 hour', (
    tester,
  ) async {
    final font = FontLoader('NotoSansMalayalam')
      ..addFont(rootBundle.load('assets/fonts/NotoSansMalayalam-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/NotoSansMalayalam-Bold.ttf'));
    await tester.runAsync(font.load);
    await open(
      tester,
      saved: {
        'locale': 'ml',
        'textScale': 1.6,
        'masjids': masjids([town]),
      },
      day: 25,
    );
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Town Masjid'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('4:00 PM'));
    await tester.tap(find.text('4:00 PM'));
    await tester.pumpAndSettle();
    expect(find.text('PM'), findsOneWidget);
    expect(find.text('സമയം തിരഞ്ഞെടുക്കുക'), findsOneWidget);
    await tester.tap(find.text('ശരി'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
