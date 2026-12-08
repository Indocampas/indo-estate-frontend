import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indo_estate/features/authentication/data/auth_repository.dart';

import '../models/purchase_tracking.dart';

final purchaseTrackingProvider =
FutureProvider.autoDispose<List<PurchaseTracking>>((ref) async {
  final api = ref.watch(apiClientProvider);

  final records = await api.getListJson('/api/v1/purchases/mine');

  return records
      .map((record) => PurchaseTracking.fromJson(record))
      .toList();
});
