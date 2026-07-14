import '../../data/models/bus_route.dart';
import '../../data/models/bus_stop.dart';

abstract interface class StopRepository {
  Future<List<BusStop>> getStops(BusRoute route, {bool forceRefresh = false});
}
