import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = [
      (Icons.home_outlined, Icons.home, l10n.tabHome),
      (Icons.mosque_outlined, Icons.mosque, l10n.tabPrayer),
      (Icons.touch_app_outlined, Icons.touch_app, l10n.tabDhikr),
      (Icons.event_outlined, Icons.event, l10n.tabFriday),
      (Icons.settings_outlined, Icons.settings, l10n.tabSettings),
    ];
    final labelSize = _labelSize(context, [for (final t in tabs) t.$3]);
    return Scaffold(
      body: shell,
      // labelSize already includes the text scale.
      bottomNavigationBar: MediaQuery.withNoTextScaling(
        child: NavigationBar(
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => _labelStyle(
              context,
              labelSize,
              selected: states.contains(WidgetState.selected),
            ),
          ),
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (index) => shell.goBranch(
            index,
            // Tapping the current tab returns to its first page.
            initialLocation: index == shell.currentIndex,
          ),
          destinations: [
            for (final (icon, selected, label) in tabs)
              NavigationDestination(
                icon: Icon(icon),
                selectedIcon: Icon(selected),
                label: label,
              ),
          ],
        ),
      ),
    );
  }

  static TextStyle _labelStyle(
    BuildContext context,
    double size, {
    required bool selected,
  }) => Theme.of(context).textTheme.labelMedium!.copyWith(
    fontSize: size,
    letterSpacing: 0,
    color: Theme.of(context).colorScheme.onSurface,
    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
  );

  /// The user's text size, reduced if needed so that the longest Malayalam
  /// label stays on one line.
  static double _labelSize(BuildContext context, List<String> labels) {
    final media = MediaQuery.of(context);
    final wanted = math.min(media.textScaler.scale(12), 16.0);
    final available =
        (media.size.width - media.padding.horizontal) / labels.length - 4;
    var widest = 0.0;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(
          text: label,
          style: _labelStyle(context, wanted, selected: true),
        ),
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    return widest <= available ? wanted : wanted * available / widest;
  }
}
