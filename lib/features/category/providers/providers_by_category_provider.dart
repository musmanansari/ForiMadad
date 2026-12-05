import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/service_provider.dart';
import '../../../core/providers/firebase_providers.dart';

/// Live list of providers whose `skills` array contains the category id
/// (Firestore `array-contains` query). Ordered by rating descending.
final providersByCategoryProvider =
    StreamProvider.family<List<ServiceProvider>, String>((ref, categoryId) {
  return ref.watch(providerRepositoryProvider).watchByCategory(categoryId);
});
