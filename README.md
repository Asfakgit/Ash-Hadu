# Ash Hadu

Ash Hadu is an offline prayer times app for Malayalam-speaking Muslims, built with Flutter. No login, no ads, no tracking.

**In progress.** Working so far: home screen with countdown and Hijri date, prayer times for 139 Kerala towns or GPS, monthly timetable, iqamah and Jumu'ah times for several masjids, adhan alerts and iqamah reminders, dhikr counters and tasbih, Friday checklist, reminder and shareable hadith cards, Malayalam and English, light and dark mode. Still needed: verified religious texts and testing on real phones. The adhan and iqamah recordings are listed in [docs/SOUNDS.md](docs/SOUNDS.md).

## Run

```
flutter pub get
flutter run
```

`npm start` opens it in your browser at http://localhost:3456. It needs Flutter on your `PATH` or in `~/development/flutter`.

## Website

Vercel builds the web version from `vercel.json` on every push to `main`. It has everything except alerts, which need the phone app. When you update Flutter, change its version in `vercel.json` too.

## Publish

See [docs/PLAY_STORE.md](docs/PLAY_STORE.md). `python3 tool/make_icons.py` makes every icon and store graphic from `tool/logo.png`.

## Religious content

Dhikr and duas are in `assets/data/dhikr.json`, and hadiths about Friday in `assets/data/friday_hadiths.json`. They are copied from the hadith or verse named in each, but still wait for a knowledgeable person's check. To add a text, copy it exactly from a trusted source, fill in every field, and set `verified` to `true` only after a knowledgeable person has checked it:

| Field | Meaning |
|---|---|
| `id` | Unique, and never changed later (favourites use it) |
| `category` | Dhikr only: `morning`, `evening`, `after_prayer`, `before_sleep` or `daily` |
| `title_ml`, `title_en` | Dhikr only: a few words on when or why to say it |
| `arabic`, `transliteration_ml`, `meaning_ml` | The text, its Malayalam transliteration and its meaning |
| `repeat` | Dhikr only: how many times it is said |
| `source`, `number`, `grading` | Book, hadith or verse number, and grading. For dhikr the last two may be `""` where they do not apply; a hadith needs both |
| `verified` | `true` or `false` |

Unverified, incomplete or placeholder items appear in debug builds with a warning, and are hidden in release builds.

## Test

```
flutter test
```

Town locations and names © OpenStreetMap contributors, ODbL 1.0.
