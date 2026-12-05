import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/reviews_section.dart';
import '../../../core/constants/categories.dart';
import '../../../core/models/service_provider.dart';
import '../../../core/providers/location_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/contact_utils.dart';
import '../../../shared/widgets/availability_badge.dart';
import '../../../shared/widgets/distance_label.dart';
import '../../../shared/widgets/favorites_button.dart';
import '../../../shared/widgets/section_header.dart';
import '../widgets/gallery_section.dart';

/// Full provider profile: image header, static rating, skills chips, bio,
/// embedded Google Map with the provider pin + distance, Call / WhatsApp /
/// Favorite actions.
class ProviderDetailScreen extends ConsumerWidget {
  final ServiceProvider provider;

  const ProviderDetailScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Position? myPosition = ref.watch(currentPositionProvider).value;

    final LatLng providerLatLng = LatLng(provider.latitude, provider.longitude);

    final Set<Marker> markers = <Marker>{
      Marker(
        markerId: const MarkerId('provider'),
        position: providerLatLng,
        infoWindow: InfoWindow(title: provider.name, snippet: provider.address),
      ),
      if (myPosition != null)
        Marker(
          markerId: const MarkerId('me'),
          position: LatLng(myPosition.latitude, myPosition.longitude),
          infoWindow: const InfoWindow(title: 'You'),
        ),
    };

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: _HeaderImage(provider: provider),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          provider.name,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      FavoritesButton(
                        providerId: provider.id,
                        size: 24,
                        showBackground: true,
                      ),
                    ],
                  ),

                  if (provider.ownerName.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline,
                          size: 16,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Owner: ${provider.ownerName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.place_outlined,
                        size: 16,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          provider.address,
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.4,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      AvailabilityBadge(status: provider.availabilityStatus),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RatingBarIndicator(
                            rating: provider.rating,
                            itemCount: 5,
                            itemSize: 17,
                            itemBuilder: (_, __) =>
                                const Icon(Icons.star, color: Colors.amber),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            provider.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                      DistanceLabel(
                        latitude: provider.latitude,
                        longitude: provider.longitude,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    provider.skillLabels,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const SectionHeader(title: 'About'),
                  const SizedBox(height: 10),
                  Text(
                    provider.bio.isEmpty
                        ? 'This provider has not added a bio yet.'
                        : provider.bio,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const SectionHeader(title: 'Skills'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final String skillId in provider.skills)
                        _SkillChip(skillId: skillId),
                    ],
                  ),

                  if (provider.gallery.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    const SectionHeader(title: 'Gallery'),
                    const SizedBox(height: 12),
                    GalleryStrip(images: provider.gallery),
                  ],

                  const SizedBox(height: 22),
                  const SectionHeader(title: 'Location'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.near_me,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            provider.address,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      height: 230,
                      child: Stack(
                        children: [
                          GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: providerLatLng,
                              zoom: 14,
                            ),
                            markers: markers,
                            zoomControlsEnabled: true,
                            myLocationButtonEnabled: false,
                            mapType: MapType.normal,
                            padding: const EdgeInsets.all(8),
                          ),
                          Positioned(
                            right: 12,
                            bottom: 12,
                            child: FilledButton.tonalIcon(
                              onPressed: () => _openInMaps(context, provider),
                              icon: const Icon(Icons.open_in_new, size: 16),
                              label: const Text('Open in Maps'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 13,
                        color: AppColors.muted,
                      ),
                      SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          'Distances are calculated from your current GPS '
                          'location and update automatically.',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),
                  ReviewsSection(provider: provider),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _ActionBar(provider: provider),
    );
  }

  Future<void> _openInMaps(
    BuildContext context,
    ServiceProvider provider,
  ) async {
    final bool opened = await launchUrl(
      openMapsUri(provider.latitude, provider.longitude),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps.')),
      );
    }
  }
}

class _HeaderImage extends StatelessWidget {
  final ServiceProvider provider;

  const _HeaderImage({required this.provider});

  @override
  Widget build(BuildContext context) {
    final Widget fallback = Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.handyman_rounded,
        size: 64,
        color: Colors.white54,
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        if (provider.profileImageUrl.isEmpty)
          fallback
        else
          CachedNetworkImage(
            imageUrl: provider.profileImageUrl,
            fit: BoxFit.cover,
            placeholder: (_, __) => fallback,
            errorWidget: (_, __, ___) => fallback,
          ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black38],
            ),
          ),
        ),
      ],
    );
  }
}

class _SkillChip extends StatelessWidget {
  final String skillId;

  const _SkillChip({required this.skillId});

  @override
  Widget build(BuildContext context) {
    final ServiceCategory? category = categoryById(skillId);
    final Color color = category?.color ?? AppColors.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Color(0x14E5E9F0),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(category?.icon ?? Icons.work_outline, size: 15, color: color),
          const SizedBox(width: 6),
          Text(
            category?.name ?? skillId,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Sticky bottom bar with Call / WhatsApp / Favorite actions.
class _ActionBar extends StatelessWidget {
  final ServiceProvider provider;

  const _ActionBar({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Row(
          children: [
            FavoritesButton(
              providerId: provider.id,
              size: 26,
              showBackground: true,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onPressed: () => _call(context),
                icon: const Icon(Icons.call, size: 18),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Call', maxLines: 1, softWrap: false),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.whatsapp,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onPressed: () => _whatsApp(context),
                icon: const Icon(Icons.chat, size: 18),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('WhatsApp', maxLines: 1, softWrap: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _call(BuildContext context) async {
    final bool opened = await launchUrl(
      telUri(provider.phone),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the dialer.')),
      );
    }
  }

  Future<void> _whatsApp(BuildContext context) async {
    final bool opened = await launchUrl(
      whatsAppUri(name: provider.name, phone: provider.phone),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open WhatsApp.')));
    }
  }
}
