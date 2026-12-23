import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_settings.dart';
import '../../domain/dhikr.dart';
import '../../domain/place.dart';
import '../prayer/prayer_providers.dart';

/// Unchecked religious text is only ever shown while developing.
final showUnverifiedProvider = Provider<bool>((ref) => !kReleaseMode);

final dhikrProvider = FutureProvider<List<Dhikr>>((ref) async {
  final json = await rootBundle.loadString('assets/data/dhikr.json');
  return parseDhikr(
    jsonDecode(json) as List,
    includeUnverified: ref.watch(showUnverifiedProvider),
  );
});

/// How often each item was counted today; starts again every day.
final dhikrCountsProvider =
    NotifierProvider.autoDispose<DhikrCounts, Map<String, int>>(
      DhikrCounts.new,
    );

class DhikrCounts extends Notifier<Map<String, int>> {
  static const _key = 'dhikrToday';

  static String _dayOf(DateTime now, Place? place) {
    final clock = place?.clock(now) ?? now;
    return '${clock.year}-${clock.month}-${clock.day}';
  }

  @override
  Map<String, int> build() {
    final place = ref.watch(placeProvider);
    final day = ref.watch(minuteProvider.select((now) => _dayOf(now, place)));
    return loadJson(
          ref,
          _key,
          (json) => json['day'] == day
              ? (json['counts'] as Map).cast<String, int>()
              : null,
        ) ??
        const {};
  }

  /// Adds one, up to the item's repeat count, and returns the new count.
  ///
  /// Works from the current state, not from what is on screen, so that very
  /// fast taps all count.
  int countOne(Dhikr dhikr) {
    final count = state[dhikr.id] ?? 0;
    if (count >= dhikr.repeat) return count;
    set(dhikr.id, count + 1);
    return count + 1;
  }

  void set(String id, int count) {
    state = {...state, id: count};
    ref
        .read(sharedPreferencesProvider)
        .setString(
          _key,
          jsonEncode({
            'day': _dayOf(ref.read(clockProvider)(), ref.read(placeProvider)),
            'counts': state,
          }),
        );
  }
}

final favouritesProvider = NotifierProvider<Favourites, List<String>>(
  Favourites.new,
);

class Favourites extends Notifier<List<String>> {
  static const _key = 'dhikrFavourites';

  @override
  List<String> build() =>
      ref.watch(sharedPreferencesProvider).getStringList(_key) ?? const [];

  void toggle(String id) {
    state = state.contains(id)
        ? [
            for (final other in state)
              if (other != id) other,
          ]
        : [...state, id];
    ref.read(sharedPreferencesProvider).setStringList(_key, state);
  }
}

/// The free counter. [target] 0 means no target.
typedef Tasbih = ({int count, int target});

const tasbihTargets = [33, 99, 100, 0];

final tasbihProvider = NotifierProvider<TasbihNotifier, Tasbih>(
  TasbihNotifier.new,
);

class TasbihNotifier extends Notifier<Tasbih> {
  static const _count = 'tasbihCount';
  static const _target = 'tasbihTarget';

  @override
  Tasbih build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final target = prefs.getInt(_target);
    return (
      count: prefs.getInt(_count) ?? 0,
      target: tasbihTargets.contains(target) ? target! : tasbihTargets.first,
    );
  }

  /// Adds one to the current count, however fast the taps come.
  int countOne() {
    setCount(state.count + 1);
    return state.count;
  }

  void setCount(int value) {
    state = (count: value, target: state.target);
    ref.read(sharedPreferencesProvider).setInt(_count, value);
  }

  void setTarget(int value) {
    state = (count: state.count, target: value);
    ref.read(sharedPreferencesProvider).setInt(_target, value);
  }
}
