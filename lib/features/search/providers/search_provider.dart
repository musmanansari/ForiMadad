import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/service_provider.dart';
import '../../../core/providers/firebase_providers.dart';

/// Search across all providers by name OR skill (case-insensitive).
///
/// The provider list is fetched once (small dataset; Firestore has no native
/// case-insensitive `contains`), then filtered locally on every keystroke.
/// For very large datasets, swap in Algolia / Typesense or a query-ext
/// search index.
class SearchNotifier extends AutoDisposeAsyncNotifier<List<ServiceProvider>> {
  List<ServiceProvider> _all = const <ServiceProvider>[];
  String query = '';

  @override
  Future<List<ServiceProvider>> build() async {
    _all = await ref.watch(providerRepositoryProvider).fetchAll();
    return _all;
  }

  void updateQuery(String value) {
    query = value.trim().toLowerCase();
    if (_all.isEmpty) return; // still loading — body shows a spinner

    if (query.isEmpty) {
      state = AsyncData<List<ServiceProvider>>(List<ServiceProvider>.of(_all));
      return;
    }

    state = AsyncData<List<ServiceProvider>>(
      _all
          .where(
            (ServiceProvider p) =>
                p.name.toLowerCase().contains(query) ||
                p.skillLabels.toLowerCase().contains(query) ||
                p.ownerName.toLowerCase().contains(query) ||
                p.skills.join(' ').toLowerCase().contains(query),
          )
          .toList(),
    );
  }
}

final searchProvider =
    AsyncNotifierProvider.autoDispose<SearchNotifier, List<ServiceProvider>>(
      SearchNotifier.new,
    );
