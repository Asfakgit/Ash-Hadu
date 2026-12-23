import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_settings.dart';
import '../../domain/friday.dart';
import '../../domain/place.dart';
import '../../domain/sourced_text.dart';
import '../dhikr/dhikr_providers.dart';
import '../prayer/prayer_providers.dart';

final hadithsProvider = FutureProvider<List<SourcedText>>((ref) async {
  final json = await rootBundle.loadString('assets/data/friday_hadiths.json');
  return parseHadiths(
    jsonDecode(json) as List,
    includeUnverified: ref.watch(showUnverifiedProvider),
  );
});

/// Today if it is a Friday, otherwise the next one.
final upcomingFridayProvider = Provider.autoDispose<DateTime>((ref) {
  final place = ref.watch(placeProvider);
  return ref.watch(minuteProvider.select((now) => _fridayFor(now, place)));
});

DateTime _fridayFor(DateTime now, Place? place) =>
    upcomingFriday(place?.clock(now) ?? now);

/// What the user has ticked for the upcoming Friday; empty again each week.
final fridayTasksProvider =
    NotifierProvider.autoDispose<FridayTasks, Set<FridayTask>>(FridayTasks.new);

class FridayTasks extends Notifier<Set<FridayTask>> {
  static const _key = 'fridayTasks';

  @override
  Set<FridayTask> build() {
    final friday = ref.watch(upcomingFridayProvider).toIso8601String();
    return loadJson(
          ref,
          _key,
          (json) => json['friday'] == friday
              ? {
                  for (final name in json['done'] as List)
                    ?FridayTask.values.asNameMap()[name],
                }
              : null,
        ) ??
        const {};
  }

  void toggle(FridayTask task) {
    state = state.contains(task)
        ? ({...state}..remove(task))
        : {...state, task};
    ref
        .read(sharedPreferencesProvider)
        .setString(
          _key,
          jsonEncode({
            'friday': ref.read(upcomingFridayProvider).toIso8601String(),
            'done': [for (final task in state) task.name],
          }),
        );
  }
}
