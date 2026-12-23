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
    required this.id,
    required this.category,
    required this.arabic,
    required this.transliteration,
    required this.meaning,
    required this.repeat,
    required this.source,
    required this.number,
    required this.grading,
    required this.verified,
  });

  final String id;
  final DhikrCategory category;
  final String arabic;
  final String transliteration;
  final String meaning;
  final int repeat;
  final String source;

  /// Empty where they do not apply, such as the grading of a Quran verse.
  final String number;
  final String grading;
  final bool verified;

  /// The book with its number and grading, where given.
  String get reference => [
    source,
    number,
    if (grading.isNotEmpty) '($grading)',
  ].where((s) => s.isNotEmpty).join(' ');
}

/// Marks text that still has to be supplied; see the README.
const placeholderMark = '[PLACEHOLDER]';

/// Reads `dhikr.json`. Unless [includeUnverified], only checked items are
/// returned; an item that is incomplete never counts as checked.
List<Dhikr> parseDhikr(List<dynamic> json, {required bool includeUnverified}) {
  final categories = {for (final c in DhikrCategory.values) c.key: c};
  final items = <Dhikr>[];
  for (final entry in json.cast<Map<String, dynamic>>()) {
    String text(String key) => (entry[key] as String).trim();
    final texts = [
      for (final key in [
        'arabic',
        'transliteration_ml',
        'meaning_ml',
        'source',
      ])
        text(key),
    ];
    final verified =
        entry['verified'] == true &&
        texts.every((t) => t.isNotEmpty) &&
        ![
          ...texts,
          text('number'),
          text('grading'),
        ].any((t) => t.contains(placeholderMark));
    if (!verified && !includeUnverified) continue;
    items.add(
      Dhikr(
        id: text('id'),
        category: categories[entry['category']]!,
        arabic: texts[0],
        transliteration: texts[1],
        meaning: texts[2],
        repeat: entry['repeat'] as int,
        source: texts[3],
        number: text('number'),
        grading: text('grading'),
        verified: verified,
      ),
    );
  }
  return items;
}
