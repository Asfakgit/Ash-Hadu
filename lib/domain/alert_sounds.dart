/// The recordings, named after the person heard or the place. Their sources,
/// licences and cuts are in docs/SOUNDS.md.
///
/// Each has the files `res/raw/<id>.ogg` and `web/sounds/<id>.mp3`, and the
/// same id names its notification channel. Android never changes the sound of
/// an existing channel, so a different recording needs a new id.
abstract interface class AlertSound {
  String get id;
  String get title;
  SoundWords get words;
}

/// What is said in a recording.
enum SoundWords { takbir, hayya, qadQamat }

/// The opening "Allahu akbar, Allahu akbar" of the adhan, 2 to 5 seconds.
enum AdhanSound implements AlertSound {
  azeez('Aaqib Azeez'),
  javed2('Asim Javed'),
  klcc2('KLCC, Kuala Lumpur'),
  zacker('Joseph Lloyd Zacker'),
  jarih('Jarih');

  const AdhanSound(this.title);

  @override
  final String title;

  @override
  SoundWords get words => SoundWords.takbir;

  @override
  String get id => 'adhan_$name';
}

/// Short parts of the iqamah, 3 to 6 seconds. [jarih] is the same words from
/// an adhan.
enum IqamahSound implements AlertSound {
  zacker2('Joseph Lloyd Zacker', SoundWords.hayya),
  ramadan('Mosque, Ramadan 2026', SoundWords.hayya),
  jarih('Jarih', SoundWords.hayya),
  qadzacker('Joseph Lloyd Zacker', SoundWords.qadQamat),
  qadramadan('Mosque, Ramadan 2026', SoundWords.qadQamat);

  const IqamahSound(this.title, this.words);

  @override
  final String title;

  @override
  final SoundWords words;

  @override
  String get id => 'iqamah_$name';
}

/// Channels of recordings that earlier versions had.
const retiredSoundIds = {
  'adhan',
  'adhan_javed',
  'adhan_mirza',
  'adhan_synagda',
  'adhan_klcc',
  'iqamah_zacker',
  'iqamah_azeez',
  'iqamah_javed',
  'iqamah_synagda',
  'iqamah_klcc',
};
