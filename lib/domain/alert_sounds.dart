/// The recordings, named after the person heard or the place. Their sources,
/// licences and cuts are in docs/SOUNDS.md.
///
/// Each has the files `res/raw/<id>.ogg` and `web/sounds/<id>.mp3`, and the same id names its notification
/// channel. Android never changes the sound of an existing channel, so a
/// different recording needs a new id.
abstract interface class AlertSound {
  String get id;
  String get title;
}

/// The opening "Allahu akbar, Allahu akbar" of the adhan.
enum AdhanSound implements AlertSound {
  azeez('Aaqib Azeez'),
  javed('Asim Javed'),
  mirza('Moazzam Mirza'),
  synagda('Adam-synagda'),
  klcc('KLCC, Kuala Lumpur');

  const AdhanSound(this.title);

  @override
  final String title;

  @override
  String get id => 'adhan_$name';
}

/// "Hayya 'alas-salah, hayya 'alal-falah". Only [zacker] is from an iqamah; the
/// others are the same words from an adhan.
enum IqamahSound implements AlertSound {
  zacker('Joseph Lloyd Zacker'),
  azeez('Aaqib Azeez'),
  javed('Asim Javed'),
  synagda('Adam-synagda'),
  klcc('KLCC, Kuala Lumpur');

  const IqamahSound(this.title);

  @override
  final String title;

  @override
  String get id => 'iqamah_$name';
}
