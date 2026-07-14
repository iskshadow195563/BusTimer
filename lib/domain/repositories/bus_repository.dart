import '../../data/models/bus_route.dart';
import '../../data/models/bus_stop.dart';
import '../../data/models/eta_record.dart';

abstract interface class BusRepository {
  Future<List<BusRoute>> getRoutes({bool forceRefresh = false});
  Future<List<BusRoute>> getDirections(BusRoute route);
  Future<List<BusStop>> getStops(BusRoute route, {bool forceRefresh = false});
  Future<List<EtaRecord>> getEta(BusRoute route, BusStop stop);
}
