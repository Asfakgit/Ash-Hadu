import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'geometric_pattern.dart';
import 'theme.dart';

/// Scaffold used by every page but Home: a green bar with the star pattern and
/// rounded lower corners.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.showLogo = false,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;

  /// Puts the logo before the title, for the home screen.
  final bool showLogo;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      clipBehavior: Clip.antiAlias,
      // Long Malayalam titles shrink rather than being cut off.
      title: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          children: [
            if (showLogo) ...[
              const AppLogo(size: 40),
              const SizedBox(width: 12),
            ],
            Text(title),
          ],
        ),
      ),
      actions: actions,
      actionsPadding: const EdgeInsetsDirectional.only(end: 8),
      flexibleSpace: const GreenPattern(child: SizedBox.expand()),
    ),
    body: body,
  );
}

/// The brand background: deep green with a faint gold star lattice.
class GreenPattern extends StatelessWidget {
  const GreenPattern({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.deepGreen, AppColors.green],
      ),
    ),
    child: GeometricPattern(opacity: 0.13, child: child),
  );
}

/// The scrolling content of a page, in a readable column on wide screens. The
/// margins belong to the list, so that it scrolls from there too.
class PageList extends StatelessWidget {
  const PageList({super.key, required this.children});

  final List<Widget> children;

  static EdgeInsets padding(double width, {double maxWidth = 680}) {
    final side = math.max(16.0, (width - maxWidth) / 2);
    return EdgeInsets.fromLTRB(side, 20, side, 24);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) =>
        ListView(padding: padding(box.maxWidth), children: children),
  );
}

/// The gold logo on transparency. The app's name is always written beside it,
/// so screen readers skip the picture.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/logo.png',
    width: size,
    height: size,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );
}
