import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ashhadu/app.dart';
import 'package:ashhadu/core/app_settings.dart';
import 'package:ashhadu/domain/friday.dart';
import 'package:ashhadu/domain/sourced_text.dart';
import 'package:ashhadu/features/friday/friday_providers.dart';
import 'package:ashhadu/features/friday/share_card.dart';
import 'package:ashhadu/features/prayer/prayer_providers.dart';
import 'package:ashhadu/services/share_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Neutral test words, not religious text.
Map<String, Object?> entry([Map<String, Object?> changes = const {}]) => {
  'id': 'a',
  'arabic': 'نص',
  'transliteration_ml': '',
  'meaning_ml': 'അർത്ഥം',
  'source': 'Book',
  'number': '12',
  'grading': 'Grade',
  'verified': true,
  ...changes,
};

void main() {
  final asset = jsonDecode(
    File('assets/data/friday_hadiths.json').readAsStringSync(),
  ) as List;

  test('bundled hadiths have every field, and verified ones are complete', () {
    const fields = {
      'id',
      'arabic',
      'transliteration_ml',
      'meaning_ml',
      'source',
      'number',
      'grading',
      'verified',
    };
    for (final item in asset.cast<Map<String, dynamic>>()) {
      expect(item.keys.toSet(), fields);
    }
    expect(
      asset.map((i) => i['id'] as String).toSet(),
      hasLength(asset.length),
    );
    expect(
      parseHadiths(asset, includeUnverified: false),
      hasLength(asset.where((i) => i['verified'] == true).length),
    );
  });

  test('a hadith needs its book, number and grading to count', () {
    expect(parseHadiths([entry()], includeUnverified: false), hasLength(1));
    for (final bad in [
      {'verified': false},
      {'arabic': ''},
      {'meaning_ml': ''},
      {'source': ''},
      {'number': ''},
      {'grading': ''},
      {'transliteration_ml': placeholderMark},
    ]) {
      expect(
        parseHadiths([entry(bad)], includeUnverified: false),
        isEmpty,
        reason: '$bad',
      );
    }
  });

  test('upcoming Friday, across the year end', () {
    DateTime of(int y, int m, int d) => upcomingFriday(DateTime(y, m, d, 23));
    expect(of(2026, 12, 24), DateTime.utc(2026, 12, 25));
    expect(of(2026, 12, 25), DateTime.utc(2026, 12, 25));
    expect(of(2026, 12, 26), DateTime.utc(2027, 1, 1));
  });

  group('screen', () {
    late DateTime now;
    late List<Uint8List> shared;

    Future<SharedPreferences> open(
      WidgetTester tester, {
      Map<String, Object> saved = const {},
      List<Object?>? items,
      bool showUnverified = true,
      Size size = const Size(360, 2400),
    }) async {
      now = DateTime(2026, 12, 25, 23, 59, 30); // a Friday
      shared = [];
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
            shareImageProvider.overrideWithValue(
              (png, origin) async => shared.add(png),
            ),
            hadithsProvider.overrideWith(
              (ref) => parseHadiths(
                items ?? asset,
                includeUnverified: showUnverified,
              ),
            ),
          ],
          child: const AshhaduApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.event_outlined));
      await tester.pumpAndSettle();
      return prefs;
    }

    testWidgets('ticks are saved and clear for the next Friday', (
      tester,
    ) async {
      final prefs = await open(tester);
      expect(find.text('Friday, December 25, 2026'), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsNWidgets(6));
      await tester.tap(find.text('Ghusl'));
      await tester.tap(find.text('Recite Surah Al-Kahf'));
      await tester.pump();
      expect(prefs.getString('fridayTasks'), contains('["ghusl","kahf"]'));
      int ticked() => tester
          .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
          .where((c) => c.value!)
          .length;
      expect(ticked(), 2);
      await tester.tap(find.text('Ghusl'));
      await tester.pump();
      expect(ticked(), 1);
      now = DateTime(2026, 12, 26, 0, 0, 1);
      await tester.pump(const Duration(seconds: 31));
      await tester.pump();
      expect(find.text('Friday, January 1, 2027'), findsOneWidget);
      expect(ticked(), 0);
    });

    testWidgets('shares a PNG that carries the source', (tester) async {
      await open(tester, items: [entry()]);
      expect(find.text('Source: Book 12 (Grade)'), findsOneWidget);
      await tester.tap(find.text('Share as image'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(ShareCard),
          matching: find.text('Book 12 (Grade)'),
        ),
        findsOneWidget,
      );
      await tester.runAsync(() async {
        await tester.tap(find.text('Share'));
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await tester.pumpAndSettle();
      expect(shared.single.sublist(1, 4), 'PNG'.codeUnits);
      // Bytes 16 to 19 hold the width: 400 at three times the size.
      expect(ByteData.sublistView(shared.single).getUint32(16), 1200);
      expect(find.byType(ShareCard), findsNothing);
    });

    testWidgets('an unverified hadith is marked on the picture too', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text('Share as image').first);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(ShareCard),
          matching: find.textContaining('Unverified'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('release with nothing verified keeps the checklist', (
      tester,
    ) async {
      await open(tester, showUnverified: false);
      expect(find.text('Verified hadiths will be added soon.'), findsOneWidget);
      expect(find.text('Share as image'), findsNothing);
      expect(find.text('Friday checklist'), findsOneWidget);
    });

    for (final locale in ['ml', 'en']) {
      testWidgets('fits a small phone at the largest text ($locale)', (
        tester,
      ) async {
        await open(
          tester,
          size: const Size(320, 568),
          saved: {'locale': locale, 'textScale': 1.6, 'arabicScale': 1.6},
        );
        final share = find.byIcon(Icons.share_outlined);
        await tester.scrollUntilVisible(
          share,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(share.first);
        await tester.pumpAndSettle();
        await tester.tap(share.first);
        await tester.pumpAndSettle();
        expect(find.byType(ShareCard), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
