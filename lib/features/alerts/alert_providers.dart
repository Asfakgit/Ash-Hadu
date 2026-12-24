import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_settings.dart';
import '../../domain/alert_sounds.dart';
import '../../domain/alerts.dart';
import '../../domain/prayer_calculator.dart';
import '../../services/alert_service.dart';

final alertSettingsProvider =
    NotifierProvider<AlertSettingsNotifier, AlertSettings>(
      AlertSettingsNotifier.new,
    );

class AlertSettingsNotifier extends Notifier<AlertSettings> {
  static const _key = 'alerts';

  @override
  AlertSettings build() =>
      loadJson(ref, _key, AlertSettings.fromJson) ?? const AlertSettings();

  void setAdhan(DayTime prayer, AlertMode mode) =>
      _save(state.copyWith(adhan: {...state.adhan, prayer: mode}));

  void setIqamah(DayTime prayer, AlertMode mode) =>
      _save(state.copyWith(iqamah: {...state.iqamah, prayer: mode}));

  void setFriday(AlertMode mode) => _save(state.copyWith(friday: mode));

  void setFridayMinute(int minute) =>
      _save(state.copyWith(fridayMinute: minute));

  void setAdhanSound(AdhanSound sound) =>
      _save(state.copyWith(adhanSound: sound));

  void setIqamahSound(IqamahSound sound) =>
      _save(state.copyWith(iqamahSound: sound));

  void changeReminder(int minutes) => _save(
    state.copyWith(
      reminderMinutes: (state.reminderMinutes + minutes).clamp(
        5,
        maxReminderMinutes,
      ),
    ),
  );

  void _save(AlertSettings value) {
    state = value;
    ref
        .read(sharedPreferencesProvider)
        .setString(_key, jsonEncode(value.toJson()));
  }
}

/// What the phone currently allows; checked again whenever the app returns to
/// the front, since the user may have been in the phone's settings.
final alertPermissionsProvider = FutureProvider.autoDispose<AlertPermissions>((
  ref,
) async {
  final service = ref.watch(alertServiceProvider);
  if (service == null) return (notifications: true, exactTime: true);
  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(lifecycle.dispose);
  return service.permissions();
});

/// Whether the user closed the "alerts are off" card on the home screen.
final alertCardHiddenProvider = NotifierProvider<AlertCardHidden, bool>(
  AlertCardHidden.new,
);

class AlertCardHidden extends Notifier<bool> {
  static const _key = 'alertCardHidden';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? false;

  void hide() {
    state = true;
    ref.read(sharedPreferencesProvider).setBool(_key, true);
  }
}
