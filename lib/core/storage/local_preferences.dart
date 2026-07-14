import 'package:shared_preferences/shared_preferences.dart';

class LocalPreferences {
  static const _favoritesKey = 'favorite_route_ids';
  static const _recentKey = 'recent_route_ids';

  Future<Set<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_favoritesKey) ?? const <String>[]).toSet();
  }

  Future<List<String>> getRecentRoutes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_recentKey) ?? const <String>[];
  }

  Future<Set<String>> toggleFavorite(String routeId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = (prefs.getStringList(_favoritesKey) ?? const <String>[])
        .toSet();
    if (!favorites.add(routeId)) favorites.remove(routeId);
    await prefs.setStringList(_favoritesKey, favorites.toList());
    return favorites;
  }

  Future<List<String>> recordRecent(String routeId) async {
    final prefs = await SharedPreferences.getInstance();
    final recent = prefs.getStringList(_recentKey) ?? <String>[];
    recent.remove(routeId);
    recent.insert(0, routeId);
    if (recent.length > 20) recent.removeRange(20, recent.length);
    await prefs.setStringList(_recentKey, recent);
    return recent;
  }
}
