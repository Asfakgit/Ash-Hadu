import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

enum LocationProblem { serviceOff, denied, deniedForever, notFound }

class LocationException implements Exception {
  const LocationException(this.problem);

  final LocationProblem problem;
}

final locationServiceProvider = Provider((ref) => LocationService());

/// Reads the position once, on request. Nothing leaves the phone.
class LocationService {
  /// Satellites alone can need a while when the phone is offline.
  static const _timeLimit = Duration(seconds: 45);

  static bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<({double latitude, double longitude})> locate() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(LocationProblem.serviceOff);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(LocationProblem.deniedForever);
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException(LocationProblem.denied);
    }
    Position? position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: _android
            // Android's own location system. The default, Google Play
            // Services, asks the user to share location data with Google.
            // Lower accuracies never use satellites, so they fail offline.
            ? AndroidSettings(
                accuracy: LocationAccuracy.high,
                forceLocationManager: true,
                timeLimit: _timeLimit,
              )
            : const LocationSettings(
                accuracy: LocationAccuracy.medium,
                timeLimit: _timeLimit,
              ),
      );
    } on Exception {
      // Browsers do not offer the last known position.
      if (kIsWeb) throw const LocationException(LocationProblem.notFound);
      // Indoors or offline: a recent fix is accurate enough for prayer times.
      position = await Geolocator.getLastKnownPosition(
        forceAndroidLocationManager: _android,
      );
    }
    if (position == null) {
      throw const LocationException(LocationProblem.notFound);
    }
    return (latitude: position.latitude, longitude: position.longitude);
  }

  Future<void> openSettings(LocationProblem problem) async {
    if (kIsWeb) return; // a page cannot open the browser's settings
    await (problem == LocationProblem.serviceOff
        ? Geolocator.openLocationSettings()
        : Geolocator.openAppSettings());
  }
}
