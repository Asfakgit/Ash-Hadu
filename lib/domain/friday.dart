import 'sourced_text.dart';

/// Reads `friday_hadiths.json`. Unless [includeUnverified], only checked
/// hadiths are returned. A hadith must have its number and grading.
List<SourcedText> parseHadiths(
  List<dynamic> json, {
  required bool includeUnverified,
}) => [
  for (final entry in json.cast<Map<String, dynamic>>())
    if (SourcedText.fromJson(
          entry,
          required: const {
            'arabic',
            'meaning_ml',
            'source',
            'number',
            'grading',
          },
        )
        case final text when text.verified || includeUnverified)
      text,
];

enum FridayTask { ghusl, cleanClothes, goEarly, kahf, salawat, dua }

/// [today] if it is a Friday, otherwise the next one.
DateTime upcomingFriday(DateTime today) => DateTime.utc(
  today.year,
  today.month,
  today.day + (DateTime.friday - today.weekday) % 7,
);
