# Ash-Hadu

Ashhadu is an offline prayer times app for Malayalam-speaking Muslims, built with Flutter. No login, no ads, no tracking.

**In progress.** Working so far: home screen with countdown and Hijri date, prayer times for 139 Kerala towns or GPS, monthly timetable, iqamah and Jumu'ah times for several masjids, adhan alerts and iqamah reminders, dhikr counters and tasbih, Malayalam and English, light and dark mode. Still to come: the Friday section.

## Run

```
flutter pub get
flutter run
```

## Religious content

Dhikr and duas are in `assets/data/dhikr.json`. Every item there is still a placeholder. To add a text, copy it exactly from a trusted source, fill in every field, and set `verified` to `true` only after a knowledgeable person has checked it:

| Field | Meaning |
|---|---|
| `id` | Unique, and never changed later (favourites use it) |
| `category` | `morning`, `evening`, `after_prayer`, `before_sleep` or `daily` |
| `arabic`, `transliteration_ml`, `meaning_ml` | The text, its Malayalam transliteration and its meaning |
| `repeat` | How many times it is said |
| `source`, `number`, `grading` | Book, hadith or verse number, and grading. The last two may be `""` where they do not apply |
| `verified` | `true` or `false` |

Unverified, incomplete or placeholder items appear in debug builds with a warning, and are hidden in release builds.

## Test

```
flutter test
```

Town locations and names © OpenStreetMap contributors, ODbL 1.0.
