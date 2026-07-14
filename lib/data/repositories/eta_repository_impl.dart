import '../../domain/repositories/eta_repository.dart';
import '../models/bus_operator.dart';
import '../models/bus_route.dart';
import '../models/bus_stop.dart';
import '../models/eta_record.dart';
import '../services/citybus_api_service.dart';
import '../services/kmb_api_service.dart';

class EtaRepositoryImpl implements EtaRepository {
  EtaRepositoryImpl({
    required KmbApiService kmb,
    required CitybusApiService citybus,
  }) : _kmb = kmb,
       _citybus = citybus;

  final KmbApiService _kmb;
  final CitybusApiService _citybus;

  @override
  Future<List<EtaRecord>> getEta(BusRoute route, BusStop stop) async {
    final rows = route.operator == BusOperator.citybus
        ? await _citybus.getEta(stopId: stop.id, route: route.routeNumber)
        : await _kmb.getRouteEta(
            route: route.routeNumber,
            serviceType: route.serviceType,
          );
    final records =
        rows
            .where((row) {
              final direction = row['dir']?.toString();
              final rowStop = row['stop']?.toString();
              final rowSequence = int.tryParse(row['seq']?.toString() ?? '');
              final sequenceMatches =
                  route.operator == BusOperator.citybus ||
                  rowSequence == null ||
                  rowSequence == stop.sequence;
              return direction == route.bound &&
                  (rowStop == null || rowStop == stop.id) &&
                  sequenceMatches;
            })
            .map((row) => _fromRow(row, stop.id))
            .where((record) => record.etaSequence > 0)
            .toList()
          ..sort((a, b) => a.etaSequence.compareTo(b.etaSequence));
    return records.take(3).toList(growable: false);
  }

  EtaRecord _fromRow(Map<String, dynamic> row, String stopId) {
    final etaText = row['eta']?.toString();
    final timestampText = row['data_timestamp']?.toString();
    return EtaRecord(
      stopId: stopId,
      sequence: int.tryParse(row['seq']?.toString() ?? '') ?? 0,
      etaSequence: int.tryParse(row['eta_seq']?.toString() ?? '') ?? 0,
      destinationTc: row['dest_tc']?.toString() ?? '',
      remarkTc: row['rmk_tc']?.toString() ?? '',
      eta: etaText == null || etaText.isEmpty
          ? null
          : DateTime.tryParse(etaText),
      dataTimestamp: timestampText == null
          ? DateTime.now()
          : DateTime.tryParse(timestampText) ?? DateTime.now(),
    );
  }
}
