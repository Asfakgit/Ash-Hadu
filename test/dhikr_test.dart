import 'dart:convert';
import 'dart:io';

import 'package:ashhadu/app.dart';
import 'package:ashhadu/core/app_settings.dart';
import 'package:ashhadu/domain/dhikr.dart';
import 'package:ashhadu/domain/sourced_text.dart';
import 'package:ashhadu/features/dhikr/dhikr_providers.dart';
import 'package:ashhadu/features/prayer/prayer_providers.dart';
import 'package:ashhadu/services/vibration.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Neutral test words, not religious text.
Map<String, Object?> entry([Map<String, Object?> changes = const {}]) => {
  'id': 'a',
  'category': 'morning',
  'title_ml': 'തലക്കെട്ട്',
  'title_en': 'Title',
  'arabic': 'نص',
  'transliteration_ml': 'ഉച്ചാരണം',
  'meaning_ml': 'അർത്ഥം',
  'repeat': 3,
  'source': 'Book',
  'number': '12',
  'grading': 'Grade',
  'verified': true,
  ...changes,
};

void main() {
  final asset =
      jsonDecode(File('assets/data/dhikr.json').readAsStringSync()) as List;

  group('content rules', () {
    test('every bundled item has the required fields and a unique id', () {
      const fields = {
        'id',
        'category',
        'title_ml',
        'title_en',
        'arabic',
        'transliteration_ml',
        'meaning_ml',
        'repeat',
        'source',
        'number',
        'grading',
        'verified',
      };
      for (final item in asset.cast<Map<String, dynamic>>()) {
        expect(item.keys.toSet(), fields);
        expect(item['repeat'], greaterThan(0));
        expect(item['title_ml'], isNotEmpty);
        expect(item['title_en'], isNotEmpty);
      }
      final all = parseDhikr(asset, includeUnverified: true);
      expect(all, hasLength(asset.length));
      expect(all.map((d) => d.id).toSet(), hasLength(all.length));
      expect(all.map((d) => d.category).toSet(), DhikrCategory.values.toSet());
    });

    test('a bundled item marked verified really is complete', () {
      final marked = asset.where((i) => i['verified'] == true).length;
      expect(parseDhikr(asset, includeUnverified: false), hasLength(marked));
    });

    test('unverified items are hidden unless asked for', () {
      final json = [
        entry(),
        entry({'id': 'b', 'verified': false}),
      ];
      expect(parseDhikr(json, includeUnverified: false).map((d) => d.id), [
        'a',
      ]);
      expect(parseDhikr(json, includeUnverified: true), hasLength(2));
    });

    test('incomplete or placeholder text never counts as verified', () {
      for (final bad in [
        {'source': ''},
        {'arabic': ' '},
        {'meaning_ml': '$placeholderMark x'},
        {'number': placeholderMark},
        {'grading': placeholderMark},
        {'verified': 'true'},
      ]) {
        expect(
          parseDhikr([entry(bad)], includeUnverified: false),
          isEmpty,
          reason: '$bad',
        );
      }
    });

    test('a reference may lack a number and grading', () {
      Dhikr one(Map<String, Object?> c) =>
          parseDhikr([entry(c)], includeUnverified: false).single;
      expect(one({}).text.reference, 'Book 12 (Grade)');
      expect(one({'number': '', 'grading': ''}).text.reference, 'Book');
    });
  });

  group('screens', () {
    late DateTime now;
    late List<bool> vibrations;

    Future<SharedPreferences> open(
      WidgetTester tester, {
      Map<String, Object> saved = const {},
      List<Map<String, Object?>>? items,
      bool showUnverified = true,
      Size size = const Size(360, 800),
    }) async {
      now = DateTime(2026, 12, 23, 23, 59, 30);
      vibrations = [];
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'locale': 'en', ...saved});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            clockProvider.overrideWithValue(() => now),
            vibrateProvider.overrideWithValue(
              ({long = false}) async => vibrations.add(long),
            ),
            dhikrProvider.overrideWith(
              (ref) =>
                  parseDhikr(items ?? asset, includeUnverified: showUnverified),
            ),
          ],
          child: const AshhaduApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.touch_app_outlined));
      await tester.pumpAndSettle();
      return prefs;
    }

    testWidgets('counting stops at the repeat count and shows progress', (
      tester,
    ) async {
      await open(tester, items: [entry()]);
      expect(find.text('Today: 0/1'), findsOneWidget);
      await tester.tap(find.text('Morning'));
      await tester.pumpAndSettle();
      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Source: Book 12 (Grade)'), findsOneWidget);
      // Faster than the screen updates.
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('0 / 3'));
      }
      await tester.pump();
      expect(find.text('Done'), findsOneWidget);
      await tester.tap(find.text('Done'), warnIfMissed: false);
      expect(vibrations, [false, false, true]);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Today: 1/1'), findsOneWidget);
    });

    testWidgets('progress starts again at midnight', (tester) async {
      final prefs = await open(
        tester,
        items: [entry()],
        saved: {'dhikrToday': '{"day":"2026-12-23","counts":{"a":3}}'},
      );
      expect(find.text('Today: 1/1'), findsOneWidget);
      now = DateTime(2026, 12, 24, 0, 0, 1);
      await tester.pump(const Duration(seconds: 31));
      await tester.pump();
      expect(find.text('Today: 0/1'), findsOneWidget);
      await tester.tap(find.text('Morning'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('0 / 3'));
      expect(
        prefs.getString('dhikrToday'),
        '{"day":"2026-12-24","counts":{"a":1}}',
      );
    });

    testWidgets('favourites are saved and listed', (tester) async {
      final prefs = await open(tester, items: [entry()]);
      await tester.tap(find.text('Favourites'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tap the star'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Morning'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add to favourites'));
      await tester.pump();
      expect(prefs.getStringList('dhikrFavourites'), ['a']);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Favourites'));
      await tester.pumpAndSettle();
      expect(find.text('0 / 3'), findsOneWidget);
    });

    testWidgets('unverified items are marked while developing', (tester) async {
      await open(tester);
      await tester.tap(find.text('Morning'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Unverified content'), findsWidgets);
    });

    testWidgets('release with nothing verified shows only the counter', (
      tester,
    ) async {
      await open(
        tester,
        items: [
          entry({'verified': false}),
        ],
        showUnverified: false,
        saved: {
          'dhikrFavourites': ['a'],
        },
      );
      expect(find.text('Tasbih counter'), findsOneWidget);
      expect(find.text('Verified dhikr will be added soon.'), findsOneWidget);
      expect(find.text('Morning'), findsNothing);
      expect(find.text('Favourites'), findsNothing);
    });

    testWidgets('tasbih counts rounds, is saved, and reset can be undone', (
      tester,
    ) async {
      final prefs = await open(tester, saved: {'tasbihCount': 31});
      await tester.tap(find.text('Tasbih counter'));
      await tester.pumpAndSettle();
      final area = find.byKey(const Key('tasbih'));
      await tester.tap(area);
      await tester.tap(area);
      await tester.pumpAndSettle();
      expect(vibrations, [false, true]);
      expect(find.text('Rounds: 1'), findsOneWidget);
      await tester.tap(area);
      await tester.pumpAndSettle();
      expect(prefs.getInt('tasbihCount'), 34);
      expect(find.text('1'), findsOneWidget);
      await tester.tap(find.byTooltip('Start again'));
      await tester.pumpAndSettle();
      expect(prefs.getInt('tasbihCount'), 0);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(prefs.getInt('tasbihCount'), 34);
      await tester.tap(find.text('None'));
      await tester.pumpAndSettle();
      expect(find.text('34'), findsOneWidget);
      expect(find.textContaining('Rounds'), findsNothing);
    });

    for (final locale in ['ml', 'en']) {
      testWidgets('all pages fit at the largest text ($locale)', (
        tester,
      ) async {
        await open(
          tester,
          size: const Size(320, 568),
          saved: {'locale': locale, 'textScale': 1.6, 'arabicScale': 1.6},
        );
        for (final icon in [
          Icons.star_outline,
          Icons.wb_sunny_outlined,
          Icons.bedtime_outlined,
          Icons.menu_book_outlined,
        ]) {
          await tester.scrollUntilVisible(find.byIcon(icon), 100);
          await tester.ensureVisible(find.byIcon(icon));
          await tester.pumpAndSettle();
          await tester.tap(find.byIcon(icon));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byIcon(Icons.touch_app));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byIcon(Icons.touch_app_outlined),
          -100,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.touch_app_outlined));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('tasbih')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
