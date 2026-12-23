import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Marks religious text that nobody has checked yet; only seen in debug builds.
class UnverifiedBanner extends StatelessWidget {
  const UnverifiedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        AppLocalizations.of(context).unverified,
        style: TextStyle(color: colors.onErrorContainer),
      ),
    );
  }
}
