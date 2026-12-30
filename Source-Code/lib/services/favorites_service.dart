import 'package:shared_preferences/shared_preferences.dart';

/// Offline-first persistence for user-saved favorite plant IDs.
class FavoritesService {
  const FavoritesService();

  static const String favoritesKey = 'favorite_plant_ids';

  Future<Set<String>> loadFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(favoritesKey) ?? const [];
    return list.toSet();
  }

  Future<Set<String>> toggleFavorite(String plantId) async {
    final current = await loadFavoriteIds();
    if (current.contains(plantId)) {
      current.remove(plantId);
    } else {
      current.add(plantId);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(favoritesKey, current.toList(growable: false));
    return current;
  }
}
