import 'package:flutter_riverpod/legacy.dart';

import '../../core/error/api_exception.dart';
import '../../core/network/network_info.dart';
import '../../core/storage/local_preferences.dart';
import '../../data/models/bus_route.dart';
import '../../domain/repositories/bus_repository.dart';

class HomeState {
  const HomeState({
    this.routes = const [],
    this.favoriteIds = const {},
    this.recentIds = const [],
    this.query = '',
    this.isLoading = true,
    this.isOffline = false,
    this.errorMessage,
  });

  final List<BusRoute> routes;
  final Set<String> favoriteIds;
  final List<String> recentIds;
  final String query;
  final bool isLoading;
  final bool isOffline;
  final String? errorMessage;

  HomeState copyWith({
    List<BusRoute>? routes,
    Set<String>? favoriteIds,
    List<String>? recentIds,
    String? query,
    bool? isLoading,
    bool? isOffline,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HomeState(
      routes: routes ?? this.routes,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      recentIds: recentIds ?? this.recentIds,
      query: query ?? this.query,
      isLoading: isLoading ?? this.isLoading,
      isOffline: isOffline ?? this.isOffline,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  List<BusRoute> get searchResults {
    final normalized = query.trim().toUpperCase();
    if (normalized.isEmpty) return const [];
    return routes
        .where(
          (route) => route.routeNumber.toUpperCase().startsWith(normalized),
        )
        .take(100)
        .toList(growable: false);
  }

  List<BusRoute> get favoriteRoutes => routes
      .where((route) => favoriteIds.contains(route.storageKey))
      .toList(growable: false);

  List<BusRoute> get recentRoutes {
    final index = {for (final route in routes) route.storageKey: route};
    return recentIds.map((id) => index[id]).whereType<BusRoute>().toList();
  }
}

class HomeViewModel extends StateNotifier<HomeState> {
  HomeViewModel({
    required BusRepository repository,
    required LocalPreferences preferences,
    required NetworkInfo networkInfo,
  }) : _repository = repository,
       _preferences = preferences,
       _networkInfo = networkInfo,
       super(const HomeState()) {
    load();
  }

  final BusRepository _repository;
  final LocalPreferences _preferences;
  final NetworkInfo _networkInfo;

  Future<void> load({bool forceRefresh = false}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final local = await Future.wait<dynamic>([
      _preferences.getFavorites(),
      _preferences.getRecentRoutes(),
      _networkInfo.isConnected,
    ]);
    try {
      final routes = await _repository.getRoutes(forceRefresh: forceRefresh);
      state = state.copyWith(
        routes: routes,
        favoriteIds: local[0] as Set<String>,
        recentIds: local[1] as List<String>,
        isOffline: !(local[2] as bool),
        isLoading: false,
        clearError: true,
      );
    } on ApiException catch (error) {
      state = state.copyWith(
        favoriteIds: local[0] as Set<String>,
        recentIds: local[1] as List<String>,
        isOffline: error.isOffline || !(local[2] as bool),
        isLoading: false,
        errorMessage: error.message,
      );
    } on Object {
      state = state.copyWith(isLoading: false, errorMessage: '未能載入巴士路線，請稍後再試');
    }
  }

  void setQuery(String value) {
    if (state.query == value) return;
    state = state.copyWith(query: value);
  }

  Future<void> toggleFavorite(BusRoute route) async {
    final favorites = await _preferences.toggleFavorite(route.storageKey);
    state = state.copyWith(favoriteIds: favorites);
  }

  Future<void> recordRecent(BusRoute route) async {
    final recent = await _preferences.recordRecent(route.storageKey);
    state = state.copyWith(recentIds: recent);
  }
}
