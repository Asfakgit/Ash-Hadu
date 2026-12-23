import 'package:hijri/hijri_calendar.dart';

const maxHijriAdjustment = 2;
const ramadan = 9;

/// A date in the Umm al-Qura calendar.
class HijriDate {
  const HijriDate(this.year, this.month, this.day);

  final int year;

  /// 1 (Muharram) to 12 (Dhul-Hijjah).
  final int month;
  final int day;
}

/// The Hijri date for a Gregorian calendar date, moved by [adjustment] days
/// to match the local moon sighting. The date changes at midnight.
///
/// Null outside the years the calendar tables cover, which only happens if
/// the phone's clock is badly wrong.
HijriDate? hijriDate(DateTime date, {int adjustment = 0}) {
  if (date.year < 1938 || date.year > 2076) return null;
  final hijri = HijriCalendar.fromDate(
    DateTime.utc(date.year, date.month, date.day + adjustment),
  );
  return HijriDate(hijri.hYear, hijri.hMonth, hijri.hDay);
}
