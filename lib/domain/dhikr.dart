import 'sourced_text.dart';

enum DhikrCategory {
  morning('morning'),
  evening('evening'),
  afterPrayer('after_prayer'),
  beforeSleep('before_sleep'),
  daily('daily');

  const DhikrCategory(this.key);

  /// Its name in `dhikr.json`.
  final String key;
}

class Dhikr {
  const Dhikr({
    required this.text,
    required this.category,
    required this.repeat,
  });

  final SourcedText text;
  final DhikrCategory category;
  final int repeat;

  String get id => text.id;
}

/// Reads `dhikr.json`. Unless [includeUnverified], only checked items are
/// returned.
List<Dhikr> parseDhikr(List<dynamic> json, {required bool includeUnverified}) {
  final categories = {for (final c in DhikrCategory.values) c.key: c};
  return [
    for (final entry in json.cast<Map<String, dynamic>>())
      // A Quran verse has no grading, so number and grading may be empty.
      if (SourcedText.fromJson(
            entry,
            required: const {
              'arabic',
              'transliteration_ml',
              'meaning_ml',
              'source',
            },
          )
          case final text when text.verified || includeUnverified)
        Dhikr(
          text: text,
          category: categories[entry['category']]!,
          repeat: entry['repeat'] as int,
        ),
  ];
}
