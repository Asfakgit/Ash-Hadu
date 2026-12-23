import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_settings.dart';

/// Right-to-left Arabic in Amiri, sized by the user's Arabic setting.
class ArabicText extends ConsumerWidget {
  const ArabicText(this.text, {super.key, this.size = 28, this.textAlign});

  final String text;
  final double size;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    return Text(
      text,
      textDirection: TextDirection.rtl,
      textAlign: textAlign,
      locale: const Locale('ar'),
      style: TextStyle(
        fontFamily: 'Amiri',
        // The app-wide scaler already includes textScale, so cancel it here:
        // the two size settings must not affect each other.
        fontSize: size * settings.arabicScale / settings.textScale,
        height: 1.9,
      ),
    );
  }
}
