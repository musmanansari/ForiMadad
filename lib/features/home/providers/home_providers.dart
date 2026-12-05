import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/service_provider.dart';
import '../../../core/providers/firebase_providers.dart';

/// Top-rated providers for the Home screen strip (best 6 by rating).
final topProvidersProvider = StreamProvider<List<ServiceProvider>>((ref) {
  return ref.watch(providerRepositoryProvider).watchAll().map((list) {
    final List<ServiceProvider> sorted = List<ServiceProvider>.of(list)
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return sorted.take(6).toList();
  });
});
