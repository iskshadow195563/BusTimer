import 'package:bustimer/core/network/api_service.dart';
import 'package:bustimer/data/models/bus_operator.dart';
import 'package:bustimer/data/models/bus_route.dart';
import 'package:bustimer/data/models/bus_stop.dart';
import 'package:bustimer/data/repositories/eta_repository_impl.dart';
import 'package:bustimer/data/services/citybus_api_service.dart';
import 'package:bustimer/data/services/kmb_api_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const citybusRoute = BusRoute(
    id: 'CTB|25A|I|1',
    routeNumber: '25A',
    operator: BusOperator.citybus,
    bound: 'I',
    serviceType: 1,
    originTc: '寶馬山',
    destinationTc: '會展站',
  );
  const citybusStop = BusStop(
    id: '001208',
    nameTc: '豐林閣, 寶馬山道',
    sequence: 10,
    latitude: 22.283,
    longitude: 114.198,
  );

  test('城巴 ETA 以站號及方向配對，不受官方不同資料集站序差異影響', () async {
    final repository = EtaRepositoryImpl(
      kmb: _FakeKmbApiService(const []),
      citybus: _FakeCitybusApiService([
        _etaRow(sequence: 21, etaSequence: 1),
        _etaRow(sequence: 21, etaSequence: 2),
        _etaRow(sequence: 21, etaSequence: 3),
        _etaRow(sequence: 10, etaSequence: 4, direction: 'O'),
        _etaRow(sequence: 10, etaSequence: 5, stopId: 'other-stop'),
      ]),
    );

    final records = await repository.getEta(citybusRoute, citybusStop);

    expect(records, hasLength(3));
    expect(records.map((record) => record.etaSequence), [1, 2, 3]);
    expect(records.every((record) => record.stopId == citybusStop.id), isTrue);
  });

  test('九巴 ETA 仍會以站序過濾同方向及同站號資料', () async {
    const route = BusRoute(
      id: 'KMB|66X|O|1',
      routeNumber: '66X',
      operator: BusOperator.kmb,
      bound: 'O',
      serviceType: 1,
      originTc: '屯門（大興邨）',
      destinationTc: '奧運站',
    );
    const stop = BusStop(
      id: 'A1234',
      nameTc: '測試站',
      sequence: 5,
      latitude: 22.3,
      longitude: 114.1,
    );
    final repository = EtaRepositoryImpl(
      kmb: _FakeKmbApiService([
        _etaRow(sequence: 8, etaSequence: 1, direction: 'O', stopId: 'A1234'),
      ]),
      citybus: _FakeCitybusApiService(const []),
    );

    final records = await repository.getEta(route, stop);

    expect(records, isEmpty);
  });
}

Map<String, dynamic> _etaRow({
  required int sequence,
  required int etaSequence,
  String direction = 'I',
  String stopId = '001208',
}) => {
  'dir': direction,
  'seq': sequence,
  'stop': stopId,
  'dest_tc': '會展站',
  'eta': DateTime.now()
      .add(Duration(minutes: etaSequence * 5))
      .toIso8601String(),
  'eta_seq': etaSequence,
  'rmk_tc': '',
  'data_timestamp': DateTime.now().toIso8601String(),
};

class _FakeCitybusApiService extends CitybusApiService {
  _FakeCitybusApiService(this.rows)
    : super(ApiService(baseUrl: 'https://example.invalid'));

  final List<Map<String, dynamic>> rows;

  @override
  Future<List<Map<String, dynamic>>> getEta({
    required String stopId,
    required String route,
  }) async => rows;
}

class _FakeKmbApiService extends KmbApiService {
  _FakeKmbApiService(this.rows)
    : super(ApiService(baseUrl: 'https://example.invalid'));

  final List<Map<String, dynamic>> rows;

  @override
  Future<List<Map<String, dynamic>>> getRouteEta({
    required String route,
    required int serviceType,
  }) async => rows;
}
