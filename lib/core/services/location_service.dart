import 'package:geolocator/geolocator.dart';

/// Possible outcomes of the location permission flow.
enum LocationStatus {
  granted,
  denied,
  permanentlyDenied,
  serviceDisabled,
  unableToDetermine,
}

/// Thin wrapper around geolocator that gracefully handles the whole
/// permission flow: request → granted / denied / permanently denied,
/// plus the "GPS is off" case.
class LocationService {
  static final LocationSettings _settings = LocationSettings(
    accuracy: LocationAccuracy.medium, // faster fix, enough for distances
    timeLimit: const Duration(seconds: 8),
  );

  /// Checks whether location services are enabled, then requests
  /// permission if it was never asked for (or was denied once).
  Future<LocationStatus> checkStatus() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationStatus.serviceDisabled;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return switch (permission) {
      LocationPermission.whileInUse ||
      LocationPermission.always =>
        LocationStatus.granted,
      LocationPermission.denied => LocationStatus.denied,
      LocationPermission.deniedForever => LocationStatus.permanentlyDenied,
      LocationPermission.unableToDetermine => LocationStatus.unableToDetermine,
    };
  }

  /// Returns the current position. If a fresh fix takes too long, falls back
  /// to the last known position, or null if none exists.
  Future<Position?> getCurrentPosition() async {
    try {
      return await Geolocator.getCurrentPosition(locationSettings: _settings);
    } catch (_) {
      try {
        return await Geolocator.getLastKnownPosition();
      } catch (_) {
        return null;
      }
    }
  }

  /// Distance in km between two coordinates (geolocator's distanceBetween).
  static double distanceKm(
    double fromLat,
    double fromLng,
    double toLat,
    double toLng,
  ) {
    return Geolocator.distanceBetween(fromLat, fromLng, toLat, toLng) / 1000;
  }
}
