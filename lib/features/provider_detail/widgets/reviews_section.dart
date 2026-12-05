import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/review.dart';
import '../../../core/models/service_provider.dart';
import '../../../core/providers/firebase_providers.dart';
import '../../../core/providers/user_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/review_providers.dart';

class ReviewsSection extends ConsumerWidget {
  final ServiceProvider provider;

  const ReviewsSection({super.key, required this.provider});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ServiceProvider live =
        ref.watch(liveProviderProvider(provider.id)).value ?? provider;
    final AsyncValue<List<Review>> reviewsAsync =
    ref.watch(reviewsProvider(provider.id));
    final String? uid = ref.watch(authUidProvider).value;

    final List<Review> reviews = reviewsAsync.value ?? const <Review>[];
    Review? mine;
    for (final Review r in reviews) {
      if (r.userId == uid) mine = r;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ratings & reviews',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(
              live.rating.toStringAsFixed(1),
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RatingBarIndicator(
                    rating: live.rating,
                    itemCount: 5,
                    itemSize: 20,
                    itemBuilder: (_, __) =>
                    const Icon(Icons.star, color: Colors.amber),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    live.ratingCount == 0
                        ? 'No customer reviews yet'
                        : '${live.ratingCount} '
                        '${live.ratingCount == 1 ? 'review' : 'reviews'}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _openSheet(context, ref, mine),
            icon: const Icon(Icons.rate_review_outlined, size: 18),
            label: Text(mine == null ? 'Write a review' : 'Edit your review'),
          ),
        ),
        const SizedBox(height: 14),
        reviewsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, __) => const Text(
            'Could not load reviews.',
            style: TextStyle(color: AppColors.muted),
          ),
          data: (list) {
            if (list.isEmpty) {
              return const Text(
                'Be the first to review this provider.',
                style: TextStyle(color: AppColors.muted, fontSize: 13),
              );
            }
            return Column(
              children: [for (final Review r in list) _ReviewTile(review: r)],
            );
          },
        ),
      ],
    );
  }

  Future<void> _openSheet(
      BuildContext context,
      WidgetRef ref,
      Review? existing,
      ) async {
    final String userName =
        ref.read(currentUserProvider).value?.name ?? 'Customer';
    final bool? done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ReviewSheet(
        provider: provider,
        userName: userName,
        existing: existing,
      ),
    );
    if (done == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thanks! Your review was saved.')),
      );
    }
  }
}

class _ReviewTile extends StatelessWidget {
  final Review review;

  const _ReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    final DateTime? d = review.createdAt;
    final String date = d == null ? '' : '${d.day}/${d.month}/${d.year}';
    final String initial =
    review.userName.isNotEmpty ? review.userName[0].toUpperCase() : '?';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primaryTintStrong,
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  review.userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              RatingBarIndicator(
                rating: review.stars.toDouble(),
                itemCount: 5,
                itemSize: 14,
                itemBuilder: (_, __) =>
                const Icon(Icons.star, color: Colors.amber),
              ),
              const SizedBox(width: 8),
              Text(
                date,
                style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
              ),
            ],
          ),
          if (review.comment.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              review.comment,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: AppColors.ink,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewSheet extends ConsumerStatefulWidget {
  final ServiceProvider provider;
  final String userName;
  final Review? existing;

  const _ReviewSheet({
    required this.provider,
    required this.userName,
    required this.existing,
  });

  @override
  ConsumerState<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends ConsumerState<_ReviewSheet> {
  late final TextEditingController _controller =
  TextEditingController(text: widget.existing?.comment ?? '');
  late int _stars = widget.existing?.stars ?? 0;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_stars < 1) {
      setState(() => _error = 'Please select a star rating.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(reviewRepositoryProvider).submitReview(
        providerId: widget.provider.id,
        stars: _stars,
        comment: _controller.text.trim(),
        userName: widget.userName,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Could not save your review. Try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.provider.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: RatingBar.builder(
              initialRating: _stars.toDouble(),
              minRating: 1,
              itemCount: 5,
              itemSize: 38,
              glow: false,
              itemBuilder: (_, __) =>
              const Icon(Icons.star, color: Colors.amber),
              onRatingUpdate: (v) => setState(() => _stars = v.round()),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            maxLines: 4,
            maxLength: 500,
            decoration: const InputDecoration(
              hintText: 'Share your experience (optional)',
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.red, fontSize: 13),
              ),
            ),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.white,
                ),
              )
                  : const Text('Submit review'),
            ),
          ),
        ],
      ),
    );
  }
}