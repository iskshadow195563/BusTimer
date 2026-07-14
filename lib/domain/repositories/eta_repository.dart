import '../../data/models/bus_route.dart';
import '../../data/models/bus_stop.dart';
import '../../data/models/eta_record.dart';

abstract interface class EtaRepository {
  Future<List<EtaRecord>> getEta(BusRoute route, BusStop stop);
}
