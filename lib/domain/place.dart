import 'dart:math' as math;

/// Where prayer times are calculated for.
class Place {
  const Place({
    required this.latitude,
    required this.longitude,
    this.townMl,
    this.townEn,
    this.isGps = false,
    this.utcOffset,
  });

  final double latitude;
  final double longitude;

  /// The chosen town or, for a GPS place, the nearest listed one if any.
  final String? townMl;
  final String? townEn;
  final bool isGps;

  /// Fixed clock offset of the place; null means the phone's own time zone.
  /// Towns use Indian time even if the phone is set to another zone.
  final Duration? utcOffset;

  /// The clock reading at this place for [instant].
  DateTime clock(DateTime instant) =>
      utcOffset == null ? instant.toLocal() : instant.toUtc().add(utcOffset!);

  Map<String, Object?> toJson() => {
    'lat': latitude,
    'lng': longitude,
    'ml': townMl,
    'en': townEn,
    'gps': isGps,
    'offset': utcOffset?.inMinutes,
  };

  static Place fromJson(Map<String, dynamic> json) => Place(
    latitude: (json['lat'] as num).toDouble(),
    longitude: (json['lng'] as num).toDouble(),
    townMl: json['ml'] as String?,
    townEn: json['en'] as String?,
    isGps: json['gps'] == true,
    utcOffset: switch (json['offset']) {
      final int minutes => Duration(minutes: minutes),
      _ => null,
    },
  );
}

const indianTime = Duration(hours: 5, minutes: 30);

class District {
  const District({required this.ml, required this.en, required this.towns});

  final String ml;
  final String en;
  final List<Place> towns;
}

List<District> parseDistricts(Map<String, dynamic> json) => [
  for (final d in json['districts'] as List)
    District(
      ml: d['ml'] as String,
      en: d['en'] as String,
      towns: [
        for (final t in d['towns'] as List)
          Place(
            latitude: (t['lat'] as num).toDouble(),
            longitude: (t['lng'] as num).toDouble(),
            townMl: t['ml'] as String,
            townEn: t['en'] as String,
            utcOffset: indianTime,
          ),
      ],
    ),
];

/// A GPS place, labelled with the nearest listed town within [maxKm].
///
/// Coordinates are rounded to about 1 km: that changes prayer times by only a
/// few seconds, and avoids storing where exactly the user is.
Place gpsPlace(
  double latitude,
  double longitude,
  List<District> districts, {
  double maxKm = 25,
}) {
  Place? nearest;
  var best = maxKm;
  for (final town in districts.expand((d) => d.towns)) {
    final km = distanceKm(latitude, longitude, town.latitude, town.longitude);
    if (km <= best) {
      best = km;
      nearest = town;
    }
  }
  double round(double v) => (v * 100).round() / 100;
  return Place(
    latitude: round(latitude),
    longitude: round(longitude),
    townMl: nearest?.townMl,
    townEn: nearest?.townEn,
    isGps: true,
  );
}

double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const rad = math.pi / 180;
  final a =
      math.pow(math.sin((lat2 - lat1) * rad / 2), 2) +
      math.cos(lat1 * rad) *
          math.cos(lat2 * rad) *
          math.pow(math.sin((lng2 - lng1) * rad / 2), 2);
  return 2 * 6371 * math.asin(math.sqrt(a));
}
