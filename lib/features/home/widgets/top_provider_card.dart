import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import '../../../core/models/service_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../features/provider_detail/screens/provider_detail_screen.dart';
import '../../../shared/widgets/availability_badge.dart';
import '../../../shared/widgets/distance_label.dart';

/// Compact horizontal card for the Home 'Top rated' strip.
class TopProviderCard extends StatelessWidget {
  final ServiceProvider provider;

  const TopProviderCard({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final Widget fallback = Container(
      color: AppColors.primaryTintStrong,
      alignment: Alignment.center,
      child: const Icon(Icons.person, size: 34, color: AppColors.primary),
    );

    return SizedBox(
      width: 190,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ProviderDetailScreen(provider: provider),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 104,
                width: double.infinity,
                child: provider.profileImageUrl.isEmpty
                    ? fallback
                    : CachedNetworkImage(
                        imageUrl: provider.profileImageUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => fallback,
                        errorWidget: (_, __, ___) => fallback,
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        RatingBarIndicator(
                          rating: provider.rating,
                          itemCount: 5,
                          itemSize: 12,
                          itemBuilder: (_, __) => const Icon(
                            Icons.star,
                            color: Colors.amber,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          provider.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: DistanceLabel(
                              latitude: provider.latitude,
                              longitude: provider.longitude,
                              compact: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    AvailabilityBadge(status: provider.availabilityStatus),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
