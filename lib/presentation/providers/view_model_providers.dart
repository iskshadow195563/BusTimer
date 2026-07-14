import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../data/models/bus_route.dart';
import '../viewmodels/appearance_view_model.dart';
import '../viewmodels/home_view_model.dart';
import '../viewmodels/route_detail_view_model.dart';
import 'app_providers.dart';

final appearanceViewModelProvider =
    StateNotifierProvider<AppearanceViewModel, AppearanceState>((ref) {
      return AppearanceViewModel(
        repository: ref.watch(appearanceRepositoryProvider),
      );
    });

final homeViewModelProvider = StateNotifierProvider<HomeViewModel, HomeState>((
  ref,
) {
  return HomeViewModel(
    repository: ref.watch(busRepositoryProvider),
    preferences: ref.watch(localPreferencesProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final routeDetailViewModelProvider = StateNotifierProvider.autoDispose
    .family<RouteDetailViewModel, RouteDetailState, BusRoute>((ref, route) {
      return RouteDetailViewModel(
        repository: ref.watch(busRepositoryProvider),
        locationService: ref.watch(locationServiceProvider),
        route: route,
      );
    });

final routeDirectionsProvider = FutureProvider.autoDispose
    .family<List<BusRoute>, BusRoute>((ref, route) {
      return ref.watch(busRepositoryProvider).getDirections(route);
    });
