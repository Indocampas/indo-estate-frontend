import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_provider.dart';
import '../../authentication/data/auth_repository.dart';

class FavouritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final loggedIn = ref.watch(authProvider.select((a) => a.isLoggedIn));
    if (loggedIn) Future.microtask(load);
    return <String>{};
  }

  Future<void> load() async {
    try {
      final rows = await ref.read(apiClientProvider).getListJson('/api/v1/favourites');
      state = rows.map((r) => r['propertyId'].toString()).toSet();
    } catch (_) {}
  }

  Future<void> toggle(String id) async {
    final had = state.contains(id);
    final next = {...state};
    had ? next.remove(id) : next.add(id);
    state = next;
    final api = ref.read(apiClientProvider);
    final path = '/api/v1/favourites/${Uri.encodeComponent(id)}';
    try {
      if (had) {
        await api.delete(path);
      } else {
        await api.putJson(path, const {});
      }
    } catch (_) {
      final back = {...state};
      had ? back.add(id) : back.remove(id);
      state = back;
    }
  }
}

final favouritesProvider =
NotifierProvider<FavouritesNotifier, Set<String>>(FavouritesNotifier.new);
