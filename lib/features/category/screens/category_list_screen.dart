import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/categories.dart';
import '../../../core/models/service_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../../shared/widgets/provider_card.dart';
import '../providers/providers_by_category_provider.dart';

/// Providers whose `skills` array contains the selected category
/// (Firestore `array-contains` query).
class CategoryListScreen extends ConsumerWidget {
  final ServiceCategory category;

  const CategoryListScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ServiceProvider>> providersAsync =
        ref.watch(providersByCategoryProvider(category.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(category.name),
        actions: [
          if (providersAsync.hasValue && providersAsync.value!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${providersAsync.value!.length} found',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: providersAsync.when(
        loading: () =>
            const LoadingView(message: 'Finding available providers…'),
        error: (_, __) => ErrorView(
          message: 'Could not load ${category.name.toLowerCase()} providers.',
          onRetry: () =>
              ref.invalidate(providersByCategoryProvider(category.id)),
        ),
        data: (providers) {
          if (providers.isEmpty) {
            return EmptyState(
              icon: Icons.search_off,
              title: 'No ${category.name.toLowerCase()}s available yet',
              subtitle:
                  'We are adding new providers every day.\nCheck back soon!',
              actionLabel: 'Back to home',
              onAction: () => Navigator.of(context).pop(),
            );
          }
          return RefreshIndicator(
            onRefresh: () =>
                ref.refresh(providersByCategoryProvider(category.id).future),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: providers.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, int index) =>
                  ProviderCard(provider: providers[index]),
            ),
          );
        },
      ),
    );
  }
}
