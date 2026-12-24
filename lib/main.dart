import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/app_settings.dart';
import 'services/alert_service.dart';
import 'services/sound_player.dart';
import 'services/vibration.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerDataLicences();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        alertServiceProvider.overrideWithValue(createAlertService()),
        soundPlayerProvider.overrideWithValue(createSoundPlayer()),
        vibrateProvider.overrideWithValue(vibratePhone),
      ],
      child: const AshhaduApp(),
    ),
  );
}

/// The licences of the bundled fonts and town list require these notices.
void _registerDataLicences() {
  LicenseRegistry.addLicense(() async* {
    for (final (name, file) in [
      ('Amiri', 'OFL-Amiri.txt'),
      ('Noto Sans Malayalam', 'OFL-NotoSansMalayalam.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        name,
      ], await rootBundle.loadString('assets/fonts/$file'));
    }
    yield LicenseEntryWithLineBreaks([
      'Adhan and iqamah recordings',
    ], await rootBundle.loadString('docs/SOUNDS.md'));
    yield const LicenseEntryWithLineBreaks(
      ['OpenStreetMap'],
      'Town locations and names © OpenStreetMap contributors, available under '
      'the Open Database License 1.0. https://www.openstreetmap.org/copyright',
    );
  });
}
