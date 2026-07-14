import '../../data/models/bus_route.dart';

abstract interface class RouteRepository {
  Future<List<BusRoute>> getRoutes({bool forceRefresh = false});
  Future<List<BusRoute>> getDirections(BusRoute route);
}
