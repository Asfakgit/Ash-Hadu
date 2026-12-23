import 'package:material_ui/material_ui.dart';

import 'geometric_pattern.dart';

/// Scaffold used by every tab: green app bar with the star pattern.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.body,
    this.actions,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      // Long Malayalam titles shrink rather than being cut off.
      title: FittedBox(fit: BoxFit.scaleDown, child: Text(title)),
      actions: actions,
      flexibleSpace: const GeometricPattern(child: SizedBox.expand()),
    ),
    body: body,
  );
}
