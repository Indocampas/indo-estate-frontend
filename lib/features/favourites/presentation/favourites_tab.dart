import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/router/app_router.dart';
import '../../properties/data/property_api_repository.dart';
import '../../properties/presentation/listing_card.dart';
import '../data/favourites_provider.dart';

class FavouritesTab extends ConsumerWidget {
  const FavouritesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(favouritesProvider);
    final listingsAsync = ref.watch(publicListingsProvider);
    final saved = (listingsAsync.asData?.value ?? const [])
        .where((l) => ids.contains(l.id)).toList();

    Widget message(IconData icon, String text, {Widget? action}) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 56, color: AppColors.royalBlue),
                const SizedBox(height: 12),
                Text(text,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall),
                if (action != null) ...[const SizedBox(height: 16), action],
              ],
            ),
          ),
        );

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text('Favourites',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontSize: 22)),
          ),
          if (listingsAsync.isLoading) const LinearProgressIndicator(minHeight: 2),
          if (listingsAsync.hasError) Padding(padding: const EdgeInsets.all(12), child: Text('Could not load favourites: ${listingsAsync.error}')),
          Expanded(
            child: saved.isEmpty
                ? message(Icons.favorite_border_rounded,
                    'No favourites yet. Tap the heart on a property to save it.')
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    itemCount: saved.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) => ListingCard(
                      listing: saved[i],
                      onTap: () => context
                          .push(AppRoutes.propertyDetailsPath(saved[i].id)),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
