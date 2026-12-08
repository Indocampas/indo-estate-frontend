import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../properties/data/property_api_repository.dart';
import '../../properties/presentation/listing_card.dart';
import '../data/history_provider.dart';

String _ago(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'Just now';
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  if (d.inHours < 24) return '${d.inHours} h ago';
  if (d.inDays < 7) return '${d.inDays} d ago';
  return '${t.day}/${t.month}/${t.year}';
}

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(viewHistoryProvider);
    final listingsAsync = ref.watch(publicListingsProvider);
    final listings = {
      for (final l in listingsAsync.asData?.value ?? const []) l.id: l
    };
    final entries = (historyAsync.asData?.value ?? const <HistoryEntry>[])
        .where((e) => listings.containsKey(e.propertyId))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Viewing History'),
        actions: [
          if (entries.isNotEmpty)
            TextButton(
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Clear history?'),
                    content: const Text(
                        'All viewed properties will be removed from your history.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel')),
                      FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Clear')),
                    ],
                  ),
                );
                if (ok == true) await clearHistory(ref);
              },
              child: const Text('Clear all'),
            ),
        ],
      ),
      body: historyAsync.isLoading && entries.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : historyAsync.hasError
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('Could not load history.\n${historyAsync.error}',
                          textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      OutlinedButton(
                          onPressed: () => ref.invalidate(viewHistoryProvider),
                          child: const Text('Retry')),
                    ]),
                  ),
                )
              : entries.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.history_rounded,
                              size: 56, color: AppColors.royalBlue),
                          SizedBox(height: 12),
                          Text(
                            'No viewing history yet. Properties you open will appear here.',
                            textAlign: TextAlign.center,
                          ),
                        ]),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                      itemCount: entries.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, i) {
                        final e = entries[i];
                        return Dismissible(
                          key: ValueKey('h_${e.propertyId}'),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            color: AppColors.error,
                            child: const Icon(Icons.delete_outline,
                                color: Colors.white),
                          ),
                          onDismissed: (_) =>
                              removeHistoryEntry(ref, e.propertyId),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  'Viewed ${_ago(e.viewedAt)}'
                                  '${e.viewCount > 1 ? ' • ${e.viewCount} times' : ''}',
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.black54),
                                ),
                              ),
                              ListingCard(
                                listing: listings[e.propertyId]!,
                                onTap: () => context.push(
                                    AppRoutes.propertyDetailsPath(
                                        e.propertyId)),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
    );
  }
}
