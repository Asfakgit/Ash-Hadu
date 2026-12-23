import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_settings.dart';
import '../../domain/hijri_date.dart';
import '../../domain/place.dart';
import '../../domain/prayer_calculator.dart';

final districtsProvider = FutureProvider<List<District>>((ref) async {
  final json = await rootBundle.loadString('assets/data/kerala_towns.json');
  return parseDistricts(jsonDecode(json) as Map<String, dynamic>);
});

/// The chosen place, or null until the user picks one.
final placeProvider = NotifierProvider<PlaceNotifier, Place?>(
  PlaceNotifier.new,
);

class PlaceNotifier extends Notifier<Place?> {
  static const _key = 'place';

  @override
  Place? build() => loadJson(ref, _key, Place.fromJson);

  void set(Place place) {
    state = place;
    ref
        .read(sharedPreferencesProvider)
        .setString(_key, jsonEncode(place.toJson()));
  }
}

final prayerSettingsProvider =
    NotifierProvider<PrayerSettingsNotifier, PrayerSettings>(
      PrayerSettingsNotifier.new,
    );

class PrayerSettingsNotifier extends Notifier<PrayerSettings> {
  static const _key = 'prayerSettings';

  @override
  PrayerSettings build() =>
      loadJson(ref, _key, PrayerSettings.fromJson) ?? const PrayerSettings();

  void setMethod(PrayerMethod method) => _save(state.copyWith(method: method));

  void setHanafiAsr(bool value) => _save(state.copyWith(hanafiAsr: value));

  void adjustHijri(int change) => _save(
    state.copyWith(
      hijriAdjustment: (state.hijriAdjustment + change).clamp(
        -maxHijriAdjustment,
        maxHijriAdjustment,
      ),
    ),
  );

  void adjust(DayTime time, int change) => _save(
    state.copyWith(
      adjustments: {
        ...state.adjustments,
        time: (state.adjustment(time) + change).clamp(
          -maxAdjustment,
          maxAdjustment,
        ),
      },
    ),
  );

  void _save(PrayerSettings value) {
    state = value;
    ref
        .read(sharedPreferencesProvider)
        .setString(_key, jsonEncode(value.toJson()));
  }
}

/// Source of the current time; replaced in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The current time, updated at the start of every minute.
final minuteProvider = NotifierProvider.autoDispose<MinuteNotifier, DateTime>(
  MinuteNotifier.new,
);

class MinuteNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = ref.watch(clockProvider)();
    final timer = Timer(
      Duration(milliseconds: 60000 - now.millisecondsSinceEpoch % 60000),
      ref.invalidateSelf,
    );
    // Timers stand still while the phone sleeps.
    final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
    ref.onDispose(() {
      timer.cancel();
      lifecycle.dispose();
    });
    return now;
  }
}
