import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/service_provider.dart';
import '../../../core/providers/navigation_providers.dart';
import '../../../core/providers/user_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../../shared/widgets/provider_card.dart';
import '../providers/favorites_provider.dart';

/// Bookmarked providers — persisted per-user in Firestore.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ServiceProvider>> favoritesAsync =
        ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () {
              ref.invalidate(favoritesProvider);
              ref.invalidate(favoriteIdsProvider);
            },
            icon: const Icon(Icons.refresh, color: AppColors.primary),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: favoritesAsync.when(
        loading: () => const LoadingView(message: 'Loading your favorites…'),
        error: (_, __) => ErrorView(
          message: 'Could not load your favorites.',
          onRetry: () => ref.invalidate(favoritesProvider),
        ),
        data: (favorites) {
          if (favorites.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_border,
              title: 'No favorites yet',
              subtitle: 'Tap the heart on any provider to save them here. '
                  'Your favorites sync to your account.',
              actionLabel: 'Browse services',
              onAction: () =>
                  ref.read(bottomNavIndexProvider.notifier).state = 0,
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(favoritesProvider);
              await ref.read(favoritesProvider.future);
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    '${favorites.length} saved provider'
                    '${favorites.length == 1 ? '' : 's'}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: favorites.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, int index) =>
                        ProviderCard(provider: favorites[index]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
