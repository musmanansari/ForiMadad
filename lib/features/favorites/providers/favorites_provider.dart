import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/service_provider.dart';
import '../../../core/providers/firebase_providers.dart';
import '../../../core/providers/user_providers.dart';

/// The user's bookmarked providers.
///
/// Watches the Firestore `users/{uid}.favoriteProviderIds` stream, so the
/// list refreshes automatically whenever the user taps a ❤ anywhere in the
/// app (the toggle itself is persisted in Firestore).
class FavoritesNotifier extends AsyncNotifier<List<ServiceProvider>> {
  @override
  Future<List<ServiceProvider>> build() async {
    final List<String> ids =
        ref.watch(favoriteIdsProvider).value ?? const <String>[];
    if (ids.isEmpty) return const <ServiceProvider>[];
    return ref.watch(providerRepositoryProvider).fetchByIds(ids);
  }
}

final favoritesProvider =
    AsyncNotifierProvider<FavoritesNotifier, List<ServiceProvider>>(
  FavoritesNotifier.new,
);
