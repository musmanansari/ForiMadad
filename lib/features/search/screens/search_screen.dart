import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/categories.dart';
import '../../../core/models/service_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../../shared/widgets/provider_card.dart';
import '../providers/search_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    ref.read(searchProvider.notifier).updateQuery('');
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<ServiceProvider>> searchAsync =
        ref.watch(searchProvider);
    final SearchNotifier notifier = ref.read(searchProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search by name or skill…',
              prefixIcon: const Icon(
                Icons.search,
                color: AppColors.muted,
              ),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close, color: AppColors.muted),
                      onPressed: _clear,
                    ),
            ),
            onChanged: notifier.updateQuery,
            onSubmitted: notifier.updateQuery,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quick category filters (skill search)
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: serviceCategories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, int index) {
                final ServiceCategory category = serviceCategories[index];
                return ActionChip(
                  avatar: Icon(category.icon, size: 15, color: category.color),
                  label: Text(category.name),
                  labelStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                  backgroundColor: const Color(0xFFF2F4F8),
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                  onPressed: () {
                    _controller.text = category.name;
                    notifier.updateQuery(category.name);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: searchAsync.when(
              loading: () => const LoadingView(message: 'Searching providers…'),
              error: (_, __) => ErrorView(
                message: 'Search failed.',
                onRetry: () => ref.invalidate(searchProvider),
              ),
              data: (results) {
                final String query = notifier.query;
                if (query.isEmpty) {
                  return const EmptyState(
                    icon: Icons.manage_search,
                    title: 'Search ForiMadad',
                    subtitle: 'Find any provider by name, skill or category.\n'
                        'Try "Electrician", "AC Technician" or "Tutor".',
                  );
                }
                if (results.isEmpty) {
                  return EmptyState(
                    icon: Icons.search_off,
                    title: 'No results for "$query"',
                    subtitle:
                        'Check the spelling or try a different name or skill.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, int index) =>
                      ProviderCard(provider: results[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
