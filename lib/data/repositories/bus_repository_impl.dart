import '../../domain/repositories/bus_repository.dart';
import '../../domain/repositories/eta_repository.dart';
import '../../domain/repositories/route_repository.dart';
import '../../domain/repositories/stop_repository.dart';
import '../models/bus_route.dart';
import '../models/bus_stop.dart';
import '../models/eta_record.dart';

class BusRepositoryImpl implements BusRepository {
  BusRepositoryImpl({
    required RouteRepository routes,
    required StopRepository stops,
    required EtaRepository eta,
  }) : _routes = routes,
       _stops = stops,
       _eta = eta;

  final RouteRepository _routes;
  final StopRepository _stops;
  final EtaRepository _eta;

  @override
  Future<List<BusRoute>> getRoutes({bool forceRefresh = false}) =>
      _routes.getRoutes(forceRefresh: forceRefresh);

  @override
  Future<List<BusRoute>> getDirections(BusRoute route) =>
      _routes.getDirections(route);

  @override
  Future<List<BusStop>> getStops(BusRoute route, {bool forceRefresh = false}) =>
      _stops.getStops(route, forceRefresh: forceRefresh);

  @override
  Future<List<EtaRecord>> getEta(BusRoute route, BusStop stop) =>
      _eta.getEta(route, stop);
}
