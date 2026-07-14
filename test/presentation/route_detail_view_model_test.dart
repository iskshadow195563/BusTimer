import 'dart:async';

import 'package:bustimer/core/location/location_service.dart';
import 'package:bustimer/data/models/bus_operator.dart';
import 'package:bustimer/data/models/bus_route.dart';
import 'package:bustimer/data/models/bus_stop.dart';
import 'package:bustimer/data/models/eta_record.dart';
import 'package:bustimer/domain/repositories/bus_repository.dart';
import 'package:bustimer/presentation/viewmodels/route_detail_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const route = BusRoute(
    id: 'KMB|66X|O|1',
    routeNumber: '66X',
    operator: BusOperator.kmb,
    bound: 'O',
    serviceType: 1,
    originTc: '屯門（大興邨）',
    destinationTc: '奧運站',
  );
  const stops = [
    BusStop(
      id: 'first',
      nameTc: '第一站',
      sequence: 1,
      latitude: 22.4000,
      longitude: 113.9700,
    ),
    BusStop(
      id: 'nearest',
      nameTc: '最近站',
      sequence: 2,
      latitude: 22.4101,
      longitude: 113.9801,
    ),
  ];

  test('載入路線後以 GPS 自動展開最近車站', () async {
    final repository = _FakeBusRepository(
      stops: stops,
      etaResponses: [
        [_eta(stopId: 'nearest')],
      ],
    );
    final viewModel = RouteDetailViewModel(
      repository: repository,
      locationService: const _FakeLocationService(
        DeviceLocation(
          latitude: 22.4100,
          longitude: 113.9800,
          accuracyMeters: 6,
        ),
      ),
      route: route,
    );

    await _waitUntil(() => viewModel.state.lastUpdated != null);

    expect(viewModel.state.selectedStopId, 'nearest');
    expect(viewModel.state.nearestStopId, 'nearest');
    expect(viewModel.state.nearestStopDistanceMeters, lessThan(20));
    expect(viewModel.state.eta, hasLength(1));
    viewModel.dispose();
  });

  test('首次沒有可識別 ETA 時只自動重刷新一次', () async {
    final repository = _FakeBusRepository(
      stops: stops,
      etaResponses: const [[], []],
    );
    final viewModel = RouteDetailViewModel(
      repository: repository,
      locationService: const _FakeLocationService(
        DeviceLocation(
          latitude: 22.4100,
          longitude: 113.9800,
          accuracyMeters: 6,
        ),
      ),
      route: route,
    );

    await _waitUntil(() => viewModel.state.noEtaAvailable);

    expect(repository.etaRequestCount, 2);
    expect(viewModel.state.eta, isEmpty);
    expect(viewModel.state.noEtaAvailable, isTrue);
    expect(viewModel.state.isEtaRetrying, isFalse);
    viewModel.dispose();
  });

  test('有有效官方 ETA 時不作多餘重刷新', () async {
    final repository = _FakeBusRepository(
      stops: stops,
      etaResponses: [
        [_eta(stopId: 'nearest')],
      ],
    );
    final viewModel = RouteDetailViewModel(
      repository: repository,
      locationService: const _FakeLocationService(
        DeviceLocation(
          latitude: 22.4100,
          longitude: 113.9800,
          accuracyMeters: 6,
        ),
      ),
      route: route,
    );

    await _waitUntil(() => viewModel.state.lastUpdated != null);

    expect(repository.etaRequestCount, 1);
    expect(viewModel.state.noEtaAvailable, isFalse);
    viewModel.dispose();
  });

  test('首次官方時間無法解析時重刷新並採用第二次有效回應', () async {
    final repository = _FakeBusRepository(
      stops: stops,
      etaResponses: [
        [_eta(stopId: 'nearest', nullEta: true)],
        [_eta(stopId: 'nearest')],
      ],
    );
    final viewModel = RouteDetailViewModel(
      repository: repository,
      locationService: const _FakeLocationService(
        DeviceLocation(
          latitude: 22.4100,
          longitude: 113.9800,
          accuracyMeters: 6,
        ),
      ),
      route: route,
    );

    await _waitUntil(() => viewModel.state.lastUpdated != null);

    expect(repository.etaRequestCount, 2);
    expect(viewModel.state.eta, hasLength(1));
    expect(viewModel.state.eta.single.eta, isNotNull);
    viewModel.dispose();
  });

  test('相同 ETA 更新會保留原有 List，避免不必要重繪', () async {
    final record = _eta(stopId: 'nearest');
    final repository = _FakeBusRepository(
      stops: stops,
      etaResponses: [
        [record],
        [record],
      ],
    );
    final viewModel = RouteDetailViewModel(
      repository: repository,
      locationService: const _FakeLocationService(
        DeviceLocation(
          latitude: 22.4100,
          longitude: 113.9800,
          accuracyMeters: 6,
        ),
      ),
      route: route,
    );

    await _waitUntil(() => viewModel.state.lastUpdated != null);
    final original = viewModel.state.eta;
    await viewModel.refreshEta();

    expect(identical(viewModel.state.eta, original), isTrue);
    expect(repository.etaRequestCount, 2);
    viewModel.dispose();
  });

  test('上一個 ETA 請求未完成時不會發出重複請求', () async {
    final completer = Completer<List<EtaRecord>>();
    final repository = _BlockingBusRepository(stops: stops, eta: completer);
    final viewModel = RouteDetailViewModel(
      repository: repository,
      locationService: const _FakeLocationService(
        DeviceLocation(
          latitude: 22.4100,
          longitude: 113.9800,
          accuracyMeters: 6,
        ),
      ),
      route: route,
    );

    await _waitUntil(() => viewModel.state.isEtaLoading);
    await viewModel.refreshEta();

    expect(repository.etaRequestCount, 1);
    completer.complete([_eta(stopId: 'nearest')]);
    await _waitUntil(() => viewModel.state.lastUpdated != null);
    viewModel.dispose();
  });
}

EtaRecord _eta({required String stopId, DateTime? eta, bool nullEta = false}) =>
    EtaRecord(
      stopId: stopId,
      sequence: 2,
      etaSequence: 1,
      destinationTc: '奧運站',
      remarkTc: '',
      eta: nullEta
          ? null
          : eta ?? DateTime.now().add(const Duration(minutes: 5)),
      dataTimestamp: DateTime.now(),
    );

Future<void> _waitUntil(bool Function() condition) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('等待狀態更新逾時');
}

class _FakeLocationService implements LocationService {
  const _FakeLocationService(this.location);

  final DeviceLocation location;

  @override
  Future<DeviceLocation> getCurrentLocation() async => location;

  @override
  Future<bool> openRelevantSettings(LocationFailureType failureType) async =>
      true;
}

class _FakeBusRepository implements BusRepository {
  _FakeBusRepository({required this.stops, required this.etaResponses});

  final List<BusStop> stops;
  final List<List<EtaRecord>> etaResponses;
  int etaRequestCount = 0;

  @override
  Future<List<BusRoute>> getDirections(BusRoute route) async => [route];

  @override
  Future<List<EtaRecord>> getEta(BusRoute route, BusStop stop) async {
    final index = etaRequestCount++;
    return etaResponses[index.clamp(0, etaResponses.length - 1)];
  }

  @override
  Future<List<BusRoute>> getRoutes({bool forceRefresh = false}) async =>
      const [];

  @override
  Future<List<BusStop>> getStops(
    BusRoute route, {
    bool forceRefresh = false,
  }) async => stops;
}

class _BlockingBusRepository implements BusRepository {
  _BlockingBusRepository({required this.stops, required this.eta});

  final List<BusStop> stops;
  final Completer<List<EtaRecord>> eta;
  int etaRequestCount = 0;

  @override
  Future<List<BusRoute>> getDirections(BusRoute route) async => [route];

  @override
  Future<List<EtaRecord>> getEta(BusRoute route, BusStop stop) {
    etaRequestCount++;
    return eta.future;
  }

  @override
  Future<List<BusRoute>> getRoutes({bool forceRefresh = false}) async =>
      const [];

  @override
  Future<List<BusStop>> getStops(
    BusRoute route, {
    bool forceRefresh = false,
  }) async => stops;
}
