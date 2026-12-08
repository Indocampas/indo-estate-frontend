import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_provider.dart';
import '../../authentication/data/auth_repository.dart';

class HistoryEntry {
  const HistoryEntry({
    required this.propertyId,
    required this.viewedAt,
    required this.viewCount,
  });

  final String propertyId;
  final DateTime viewedAt;
  final int viewCount;

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
        propertyId: (json['propertyId'] ?? '').toString(),
        viewedAt:
            DateTime.tryParse((json['viewedAt'] ?? '').toString())?.toLocal() ??
                DateTime.now(),
        viewCount: (json['viewCount'] as num?)?.toInt() ?? 1,
      );
}

final viewHistoryProvider =
    FutureProvider.autoDispose<List<HistoryEntry>>((ref) async {
  final loggedIn = ref.watch(authProvider.select((a) => a.isLoggedIn));
  if (!loggedIn) return const <HistoryEntry>[];
  final rows = await ref.read(apiClientProvider).getListJson('/api/v1/history');
  return rows.map(HistoryEntry.fromJson).toList();
});

final recordPropertyViewProvider =
    FutureProvider.autoDispose.family<void, String>((ref, propertyId) async {
  final loggedIn = ref.read(authProvider).isLoggedIn;
  if (!loggedIn || propertyId.isEmpty) return;
  try {
    await ref.read(apiClientProvider).postJson(
        '/api/v1/history/${Uri.encodeComponent(propertyId)}', const {});
  } catch (_) {}
});

Future<void> removeHistoryEntry(WidgetRef ref, String propertyId) async {
  try {
    await ref
        .read(apiClientProvider)
        .delete('/api/v1/history/${Uri.encodeComponent(propertyId)}');
  } catch (_) {}
  ref.invalidate(viewHistoryProvider);
}

Future<void> clearHistory(WidgetRef ref) async {
  try {
    await ref.read(apiClientProvider).delete('/api/v1/history');
  } catch (_) {}
  ref.invalidate(viewHistoryProvider);
}
