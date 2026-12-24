import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/geometric_pattern.dart';
import '../../core/theme.dart';
import '../../core/unverified_banner.dart';
import '../../domain/sourced_text.dart';
import '../../l10n/app_localizations.dart';
import '../../services/share_service.dart';

/// Shows the picture of [text] and lets the user share it.
Future<void> showSharePreview(BuildContext context, SourcedText text) =>
    showDialog<void>(
      context: context,
      builder: (context) => _SharePreview(text: text),
    );

class _SharePreview extends ConsumerStatefulWidget {
  const _SharePreview({required this.text});

  final SourcedText text;

  @override
  ConsumerState<_SharePreview> createState() => _SharePreviewState();
}

class _SharePreviewState extends ConsumerState<_SharePreview> {
  final _picture = GlobalKey();
  bool _busy = false;

  Future<void> _share(BuildContext button) async {
    final box = button.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    final share = ref.read(shareImageProvider);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final failed = AppLocalizations.of(context).shareFailed;
    setState(() => _busy = true);
    try {
      final boundary =
          _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await share(data!.buffer.asUint8List(), origin);
      if (mounted) navigator.pop();
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
      messenger.showSnackBar(SnackBar(content: Text(failed)));
      if (mounted) navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      contentPadding: const EdgeInsets.all(16),
      content: SingleChildScrollView(
        child: FittedBox(
          child: RepaintBoundary(
            key: _picture,
            child: ShareCard(text: widget.text),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        Builder(
          builder: (button) => FilledButton(
            onPressed: _busy ? null : () => _share(button),
            child: Text(l10n.share),
          ),
        ),
      ],
    );
  }
}

/// The picture itself: always the same size and colours, whatever the user's
/// own text size and theme. Always carries the source.
class ShareCard extends StatelessWidget {
  const ShareCard({super.key, required this.text});

  final SourcedText text;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MediaQuery.withNoTextScaling(
      child: Theme(
        data: buildTheme(Brightness.light),
        child: Container(
          width: 400,
          color: AppColors.green,
          child: GeometricPattern(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: DefaultTextStyle(
                style: const TextStyle(
                  fontFamily: 'NotoSansMalayalam',
                  color: AppColors.cream,
                  fontSize: 17,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!text.verified) const UnverifiedBanner(),
                    Text(
                      text.arabic,
                      textDirection: TextDirection.rtl,
                      locale: const Locale('ar'),
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 28,
                        height: 1.9,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(height: 1, color: AppColors.gold),
                    const SizedBox(height: 16),
                    Text(text.meaning),
                    const SizedBox(height: 16),
                    Text(
                      text.reference,
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Center(child: AppLogo(size: 44)),
                    Text(l10n.appName, style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
