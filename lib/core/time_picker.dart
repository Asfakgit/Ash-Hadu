import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Asks for a clock time, as minutes after midnight; null if cancelled.
Future<int?> pickMinuteOfDay(BuildContext context, int initial) async {
  final l10n = AppLocalizations.of(context);
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    helpText: l10n.chooseTime,
    cancelText: l10n.cancel,
    confirmText: l10n.ok,
    hourLabelText: l10n.hour,
    minuteLabelText: l10n.minute,
    errorInvalidText: l10n.invalidTime,
    // Flutter's Malayalam picker always uses 24 hours. The English one
    // follows the phone's setting, and its texts are replaced above.
    builder: (context, child) => Localizations.override(
      context: context,
      locale: const Locale('en'),
      child: child,
    ),
  );
  return picked == null ? null : picked.hour * 60 + picked.minute;
}
