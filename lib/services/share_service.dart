import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Opens the phone's share sheet with a PNG. [origin] is the button's place on
/// the screen, which iPads need. Replaced in tests.
final shareImageProvider =
    Provider<Future<void> Function(Uint8List png, Rect origin)>(
      (ref) =>
          (png, origin) => SharePlus.instance.share(
            ShareParams(
              files: [XFile.fromData(png, mimeType: 'image/png')],
              fileNameOverrides: const ['ash-hadu-friday.png'],
              sharePositionOrigin: origin,
            ),
          ),
    );
