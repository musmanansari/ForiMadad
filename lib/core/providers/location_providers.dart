import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../services/location_service.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

/// Resolves the current location-permission status.
/// Re-requesting permission is handled inside [LocationService.checkStatus].
final locationStatusProvider = FutureProvider<LocationStatus>((ref) {
  return ref.watch(locationServiceProvider).checkStatus();
});

/// The user's current GPS position, or null when permission was denied /
/// GPS is off. Invalidate this provider to re-fetch a fresh fix.
final currentPositionProvider = FutureProvider<Position?>((ref) async {
  final LocationService service = ref.watch(locationServiceProvider);
  final LocationStatus status = await service.checkStatus();
  if (status != LocationStatus.granted) return null;
  return service.getCurrentPosition();
});

/// Distance in km from the user's current position to a target coordinate.
/// Returns null when location is unavailable (UI shows a graceful fallback).
final distanceKmProvider =
    FutureProvider.family<double?, ({double latitude, double longitude})>(
  (ref, target) async {
    final Position? position = await ref.watch(currentPositionProvider.future);
    if (position == null) return null;
    return LocationService.distanceKm(
      position.latitude,
      position.longitude,
      target.latitude,
      target.longitude,
    );
  },
);
