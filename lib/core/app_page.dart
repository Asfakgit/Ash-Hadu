import 'package:material_ui/material_ui.dart';

import 'geometric_pattern.dart';

/// Scaffold used by every tab: green app bar with the star pattern.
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
      flexibleSpace: const GeometricPattern(child: SizedBox.expand()),
    ),
    body: body,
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
