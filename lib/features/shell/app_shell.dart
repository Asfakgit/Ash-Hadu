import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/theme.dart';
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
    void open(int index) => shell.goBranch(
      index,
      // Tapping the current tab returns to its first page.
      initialLocation: index == shell.currentIndex,
    );
    if (MediaQuery.sizeOf(context).width >= _railFrom) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: true,
              minExtendedWidth: 224,
              leading: const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: _LogoTile(),
              ),
              selectedIndex: shell.currentIndex,
              onDestinationSelected: open,
              destinations: [
                for (final (icon, selected, label) in tabs)
                  NavigationRailDestination(
                    icon: Icon(icon),
                    selectedIcon: Icon(selected),
                    label: Text(label),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: shell),
          ],
        ),
      );
    }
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
          onDestinationSelected: open,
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

  /// Wide windows, as on a computer, have the tabs at the side.
  static const _railFrom = 960.0;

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

/// On its own black, since gold is hard to see on a light page.
class _LogoTile extends StatelessWidget {
  const _LogoTile();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: AppColors.logoBlack,
      borderRadius: BorderRadius.circular(20),
    ),
    child: const AppLogo(size: 56),
  );
}
