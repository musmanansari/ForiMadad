import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/review.dart';
import '../../../core/models/service_provider.dart';
import '../../../core/providers/firebase_providers.dart';
import '../../../core/repositories/review_repository.dart';

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepository(
    ref.watch(firebaseFirestoreProvider),
    ref.watch(firebaseAuthProvider),
  );
});

final reviewsProvider =
StreamProvider.family.autoDispose<List<Review>, String>((ref, id) {
  return ref.watch(reviewRepositoryProvider).watchReviews(id);
});

/// Live provider doc, so rating and count update right after a review.
final liveProviderProvider =
StreamProvider.family.autoDispose<ServiceProvider?, String>((ref, id) {
  return ref.watch(providerRepositoryProvider).watchById(id);
});