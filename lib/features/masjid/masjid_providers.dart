import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_settings.dart';
import '../../domain/masjid.dart';

final masjidsProvider = NotifierProvider<MasjidsNotifier, MasjidList>(
  MasjidsNotifier.new,
);

class MasjidsNotifier extends Notifier<MasjidList> {
  static const _key = 'masjids';

  @override
  MasjidList build() =>
      loadJson(ref, _key, MasjidList.fromJson) ?? const MasjidList();

  void save(Masjid masjid) => _set(state.save(masjid));

  void select(String id) => _set(state.select(id));

  void remove(String id) => _set(state.remove(id));

  void _set(MasjidList value) {
    state = value;
    ref
        .read(sharedPreferencesProvider)
        .setString(_key, jsonEncode(value.toJson()));
  }
}
