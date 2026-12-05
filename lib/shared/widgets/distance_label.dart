import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/providers/location_providers.dart';
import '../../core/services/location_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

/// Distance from the user's current GPS position to a provider.
///
/// [compact] hides the word "away" for tight spaces (e.g. small cards).
/// Text always ellipsizes instead of overflowing.
class DistanceLabel extends ConsumerWidget {
  final double latitude;
  final double longitude;
  final bool compact;

  const DistanceLabel({
    super.key,
    required this.latitude,
    required this.longitude,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const TextStyle mutedStyle = TextStyle(
      fontSize: 12,
      color: AppColors.muted,
      fontWeight: FontWeight.w600,
    );

    return ref.watch(currentPositionProvider).when(
      loading: () => const Text(
        'Locating…',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: mutedStyle,
      ),
      error: (_, __) => _buildDisabled(ref, mutedStyle),
      data: (Position? position) {
        if (position == null) return _buildDisabled(ref, mutedStyle);

        final double km = LocationService.distanceKm(
          position.latitude,
          position.longitude,
          latitude,
          longitude,
        );
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.near_me, size: 13, color: AppColors.primary),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                compact ? formatDistance(km) : '${formatDistance(km)} away',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDisabled(WidgetRef ref, TextStyle style) {
    return GestureDetector(
      onTap: () async {
        final LocationPermission permission =
        await Geolocator.checkPermission();
        if (permission == LocationPermission.deniedForever) {
          await Geolocator.openAppSettings();
        } else {
          await Geolocator.requestPermission();
        }
        ref.invalidate(currentPositionProvider);
        ref.invalidate(locationStatusProvider);
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.location_off_outlined,
            size: 13,
            color: AppColors.muted,
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              'Location off',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}