import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_storage.dart';

class FavoritesController extends StateNotifier<List<String>> {
  FavoritesController() : super(localStorage.favoriteIds);

  bool isFavorite(String id) => state.contains(id);

  void toggle(String id) {
    localStorage.toggleFavorite(id);
    state = localStorage.favoriteIds;
  }
}

final favoritesProvider =
    StateNotifierProvider<FavoritesController, List<String>>((ref) {
  return FavoritesController();
});
