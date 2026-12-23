import 'dart:convert';
import 'dart:io';

import 'package:ashhadu/domain/place.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final districts = parseDistricts(
    jsonDecode(File('assets/data/kerala_towns.json').readAsStringSync())
        as Map<String, dynamic>,
  );

  test('all 14 districts have several towns', () {
    expect(districts, hasLength(14));
    for (final d in districts) {
      expect(d.towns.length, greaterThanOrEqualTo(5), reason: d.en);
    }
  });

  test('every town is in Kerala with a Malayalam and an English name', () {
    final malayalam = RegExp(r'^[\u0D00-\u0D7F\u200C ]+$');
    for (final t in districts.expand((d) => d.towns)) {
      expect(t.latitude, inInclusiveRange(8.2, 12.8), reason: t.townEn);
      expect(t.longitude, inInclusiveRange(74.8, 77.4), reason: t.townEn);
      expect(t.townMl, matches(malayalam));
      expect(t.townEn, matches(RegExp(r'^[A-Za-z ]+$')));
    }
  });

  test('towns lie near the others in their district', () {
    for (final d in districts) {
      for (final t in d.towns) {
        final nearest = d.towns
            .where((o) => o != t)
            .map(
              (o) =>
                  distanceKm(t.latitude, t.longitude, o.latitude, o.longitude),
            )
            .reduce((a, b) => a < b ? a : b);
        expect(nearest, lessThan(40), reason: '${t.townEn} in ${d.en}');
      }
    }
  });

  test('GPS is rounded and named after the nearest town', () {
    final place = gpsPlace(11.25678, 75.78123, districts);
    expect(place.townEn, 'Kozhikode');
    expect((place.latitude, place.longitude), (11.26, 75.78));
    expect(place.isGps, isTrue);
    expect(place.utcOffset, isNull);
  });

  test('GPS far from Kerala has no town name', () {
    expect(gpsPlace(25.2, 55.3, districts).townEn, isNull);
  });

  test('a place survives saving', () {
    final town = districts.first.towns.first;
    final restored = Place.fromJson(
      jsonDecode(jsonEncode(town.toJson())) as Map<String, dynamic>,
    );
    expect(restored.toJson(), town.toJson());
  });
}
