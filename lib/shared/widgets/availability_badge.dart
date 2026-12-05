import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Colored pill showing a provider's availability status, e.g.
/// 'Available Today' (green), 'Available Tomorrow' (amber), 'Busy Today' (red).
class AvailabilityBadge extends StatelessWidget {
  final String status;

  const AvailabilityBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final String lower = status.toLowerCase();

    final Color color;
    if (lower.contains('busy') || lower.contains('not available')) {
      color = AppColors.red;
    } else if (lower.contains('tomorrow') ||
        lower.contains('weekend') ||
        lower.contains('soon')) {
      color = AppColors.amber;
    } else {
      color = AppColors.green;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: switch (color) {
          AppColors.red => AppColors.redTint,
          AppColors.amber => AppColors.amberTint,
          _ => AppColors.greenTint,
        },
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 7, color: color),
          const SizedBox(width: 6),
          Text(
            status,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
