import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/firebase_providers.dart';
import '../../core/providers/user_providers.dart';
import '../../core/theme/app_theme.dart';

/// Heart toggle. State comes from the signed-in user's Firestore document
/// (`favoriteProviderIds`), so it is shared across every screen and persists
/// across sign-ins/devices.
class FavoritesButton extends ConsumerWidget {
  final String providerId;
  final double size;
  final bool showBackground;

  const FavoritesButton({
    super.key,
    required this.providerId,
    this.size = 20,
    this.showBackground = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<String> ids =
        ref.watch(favoriteIdsProvider).value ?? const <String>[];
    final bool isFavorite = ids.contains(providerId);

    return IconButton(
      tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        try {
          await ref.read(userRepositoryProvider).toggleFavorite(providerId);
        } catch (_) {
          messenger.showSnackBar(
            const SnackBar(
              content: Text('Could not update favorites. Please try again.'),
            ),
          );
        }
      },
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        size: size,
        color: isFavorite ? AppColors.pink : AppColors.muted,
      ),
      style: IconButton.styleFrom(
        backgroundColor: showBackground
            ? (isFavorite ? AppColors.pinkTint : const Color(0xFFF2F4F8))
            : Colors.transparent,
        padding: const EdgeInsets.all(8),
      ),
    );
  }
}
