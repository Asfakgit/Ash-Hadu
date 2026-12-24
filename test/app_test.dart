import 'package:ashhadu/app.dart';
import 'package:ashhadu/core/app_settings.dart';
import 'package:ashhadu/core/arabic_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> pumpApp(
  WidgetTester tester, [
  Map<String, Object> saved = const {},
  double width = 360,
]) async {
  // A small phone, so overflows fail the test.
  tester.view.physicalSize = Size(width, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const AshhaduApp(),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

double renderedSize(WidgetTester tester, Finder finder) {
  final text = tester.widget<RichText>(
    find.descendant(of: finder, matching: find.byType(RichText)).first,
  );
  return text.textScaler.scale(text.text.style!.fontSize!);
}

void main() {
  testWidgets('starts in Malayalam with the five tabs in order', (
    tester,
  ) async {
    await pumpApp(tester);
    final labels = tester
        .widgetList<NavigationDestination>(find.byType(NavigationDestination))
        .map((d) => d.label);
    expect(labels, ['ഹോം', 'നമസ്കാരം', 'ദിക്ർ', 'വെള്ളിയാഴ്ച', 'ക്രമീകരണം']);
  });

  testWidgets('every tab opens at the largest text size', (tester) async {
    await pumpApp(tester, {'textScale': maxTextScale, 'arabicScale': 1.6});
    for (final icon in [
      Icons.mosque_outlined,
      Icons.touch_app_outlined,
      Icons.event_outlined,
      Icons.settings_outlined,
      Icons.home_outlined,
    ]) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(icon),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  for (final width in [320.0, 360.0, 411.0]) {
    for (final scale in [minTextScale, 1.0, maxTextScale]) {
      testWidgets('tab labels stay on one line at $width dp, scale $scale', (
        tester,
      ) async {
        // The default test font has different widths from the real one.
        final font = FontLoader('NotoSansMalayalam')
          ..addFont(
            rootBundle.load('assets/fonts/NotoSansMalayalam-Regular.ttf'),
          )
          ..addFont(rootBundle.load('assets/fonts/NotoSansMalayalam-Bold.ttf'));
        await tester.runAsync(font.load);
        await pumpApp(tester, {'textScale': scale}, width);
        await tester.tap(find.byIcon(Icons.settings_outlined));
        await tester.pumpAndSettle();
        final labels = find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byWidgetPredicate(
            (w) => w is RichText && w.text.style?.fontFamily != 'MaterialIcons',
          ),
        );
        final paragraphs = tester
            .renderObjectList<RenderParagraph>(labels)
            .where(
              (p) =>
                  p.text.toPlainText().runes.any((r) => r > 0xd00 && r < 0xd80),
            )
            .toList();
        expect(paragraphs, hasLength(greaterThanOrEqualTo(5)));
        for (final p in paragraphs) {
          final length = p.text.toPlainText().length;
          final tops = p
              .getBoxesForSelection(
                TextSelection(baseOffset: 0, extentOffset: length),
              )
              .map((b) => b.top.round())
              .toSet();
          expect(tops, hasLength(1), reason: p.text.toPlainText());
        }
      });
    }
  }

  testWidgets('theme buttons fit on one line at the largest size', (
    tester,
  ) async {
    await pumpApp(tester, {'textScale': maxTextScale}, 320);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byType(SegmentedButton<ThemeMode>),
      200,
    );
    await tester.pumpAndSettle();
    final button = tester.getRect(find.byType(SegmentedButton<ThemeMode>));
    for (final label in ['ഫോൺ', 'ലൈറ്റ്', 'ഡാർക്ക്']) {
      final text = tester.widget<Text>(find.text(label));
      expect(text.softWrap, isFalse);
      final rect = tester.getRect(find.text(label));
      expect(rect.left, greaterThanOrEqualTo(button.left));
      expect(rect.right, lessThanOrEqualTo(button.right));
    }
  });

  testWidgets('switching to English updates the UI and is saved', (
    tester,
  ) async {
    final prefs = await pumpApp(tester);
    await tester.tap(find.text('ക്രമീകരണം'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsNWidgets(2));
    expect(prefs.getString('locale'), 'en');
  });

  testWidgets('saved language and theme are restored', (tester) async {
    await pumpApp(tester, {'locale': 'en', 'themeMode': 'dark'});
    expect(find.text('Home'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(NavigationBar))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('Arabic and app text sizes are independent', (tester) async {
    await pumpApp(tester, {'textScale': 0.8, 'arabicScale': 1.5});
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byType(ArabicText), 100);
    final arabic = find.byType(ArabicText);
    expect(renderedSize(tester, arabic), closeTo(28 * 1.5, 0.01));
    expect(
      tester
          .widget<RichText>(
            find.descendant(of: arabic, matching: find.byType(RichText)),
          )
          .textDirection,
      TextDirection.rtl,
    );
  });
}
