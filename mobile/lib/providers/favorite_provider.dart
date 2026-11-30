import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/supabase_service.dart';

final favoriteIdsProvider = StateNotifierProvider<FavoriteIdsNotifier, List<String>>((ref) {
  final service = ref.watch(supabaseServiceProvider);
  return FavoriteIdsNotifier(service);
});

class FavoriteIdsNotifier extends StateNotifier<List<String>> {
  final SupabaseService _service;

  FavoriteIdsNotifier(this._service) : super([]) {
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    final ids = await _service.fetchFavoriteBusinessIds();
    state = ids;
  }

  Future<void> toggleFavorite(String businessId) async {
    final isFav = state.contains(businessId);
    state = isFav ? state.where((id) => id != businessId).toList() : [...state, businessId];

    try {
      await _service.toggleFavorite(
        businessId: businessId,
        isCurrentlyFavorite: isFav,
      );
    } catch (_) {
      // Revert on error
      state = isFav ? [...state, businessId] : state.where((id) => id != businessId).toList();
    }
  }
}
