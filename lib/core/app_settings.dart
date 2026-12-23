import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main` once the preferences have loaded.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override sharedPreferencesProvider'),
);

/// Reads a saved JSON object; null if it is absent or unreadable.
T? loadJson<T>(Ref ref, String key, T? Function(Map<String, dynamic>) parse) {
  final saved = ref.watch(sharedPreferencesProvider).getString(key);
  if (saved == null) return null;
  try {
    return parse(jsonDecode(saved) as Map<String, dynamic>);
  } catch (_) {
    return null;
  }
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);

const minTextScale = 0.8;
const maxTextScale = 1.6;

@immutable
class AppSettings {
  const AppSettings({
    this.locale = const Locale('ml'),
    this.themeMode = ThemeMode.system,
    this.arabicScale = 1,
    this.textScale = 1,
  });

  final Locale locale;
  final ThemeMode themeMode;

  /// Multiplies the size of Arabic text only.
  final double arabicScale;

  /// Multiplies the size of all other text, on top of the phone's own setting.
  final double textScale;

  AppSettings copyWith({
    Locale? locale,
    ThemeMode? themeMode,
    double? arabicScale,
    double? textScale,
  }) => AppSettings(
    locale: locale ?? this.locale,
    themeMode: themeMode ?? this.themeMode,
    arabicScale: arabicScale ?? this.arabicScale,
    textScale: textScale ?? this.textScale,
  );
}

class AppSettingsNotifier extends Notifier<AppSettings> {
  static const _locale = 'locale';
  static const _theme = 'themeMode';
  static const _arabic = 'arabicScale';
  static const _text = 'textScale';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    double scale(String key) =>
        (prefs.getDouble(key) ?? 1).clamp(minTextScale, maxTextScale);
    return AppSettings(
      locale: Locale(prefs.getString(_locale) == 'en' ? 'en' : 'ml'),
      themeMode:
          ThemeMode.values.asNameMap()[prefs.getString(_theme)] ??
          ThemeMode.system,
      arabicScale: scale(_arabic),
      textScale: scale(_text),
    );
  }

  void setLocale(Locale value) {
    state = state.copyWith(locale: value);
    _prefs.setString(_locale, value.languageCode);
  }

  void setThemeMode(ThemeMode value) {
    state = state.copyWith(themeMode: value);
    _prefs.setString(_theme, value.name);
  }

  void setArabicScale(double value) {
    state = state.copyWith(arabicScale: value);
    _prefs.setDouble(_arabic, value);
  }

  void setTextScale(double value) {
    state = state.copyWith(textScale: value);
    _prefs.setDouble(_text, value);
  }
}
