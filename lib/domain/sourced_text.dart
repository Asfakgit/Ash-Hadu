/// Marks text that still has to be supplied; see the README.
const placeholderMark = '[PLACEHOLDER]';

/// Religious text with where it comes from. It is only ever shown exactly as
/// supplied in the JSON files.
class SourcedText {
  const SourcedText({
    required this.id,
    required this.arabic,
    required this.transliteration,
    required this.meaning,
    required this.source,
    required this.number,
    required this.grading,
    required this.verified,
  });

  /// Reads one entry. It counts as verified only if it is marked so, none of
  /// the [required] fields is empty, and nothing is still a placeholder.
  factory SourcedText.fromJson(
    Map<String, dynamic> json, {
    required Set<String> required,
  }) {
    final texts = {
      for (final key in _fields) key: (json[key] as String).trim(),
    };
    return SourcedText(
      id: json['id'] as String,
      arabic: texts['arabic']!,
      transliteration: texts['transliteration_ml']!,
      meaning: texts['meaning_ml']!,
      source: texts['source']!,
      number: texts['number']!,
      grading: texts['grading']!,
      verified:
          json['verified'] == true &&
          required.every((key) => texts[key]!.isNotEmpty) &&
          !texts.values.any((text) => text.contains(placeholderMark)),
    );
  }

  static const _fields = [
    'arabic',
    'transliteration_ml',
    'meaning_ml',
    'source',
    'number',
    'grading',
  ];

  final String id;
  final String arabic;
  final String transliteration;
  final String meaning;
  final String source;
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
