import 'package:bustimer/core/constants/app_constants.dart';
import 'package:bustimer/core/location/location_service.dart';
import 'package:bustimer/core/theme/app_theme.dart';
import 'package:bustimer/data/models/bus_operator.dart';
import 'package:bustimer/data/models/bus_route.dart';
import 'package:bustimer/data/models/bus_stop.dart';
import 'package:bustimer/data/models/eta_record.dart';
import 'package:bustimer/domain/repositories/bus_repository.dart';
import 'package:bustimer/presentation/providers/app_providers.dart';
import 'package:bustimer/presentation/screens/route_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const route = BusRoute(
    id: 'KMB|66X|O|1',
    routeNumber: '66X',
    operator: BusOperator.kmb,
    bound: 'O',
    serviceType: 1,
    originTc: '屯門',
    destinationTc: '奧運站',
  );
  const stop = BusStop(
    id: 'nearest',
    nameTc: '最近站',
    sequence: 1,
    latitude: 22.41,
    longitude: 113.98,
  );

  test('ETA 更新週期固定為 10 秒', () {
    expect(etaRefreshInterval, const Duration(seconds: 10));
  });

  testWidgets('第 10 秒刷新，背景停止，返回前景立即刷新', (tester) async {
    final repository = _CountingBusRepository(route: route, stop: stop);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          busRepositoryProvider.overrideWithValue(repository),
          locationServiceProvider.overrideWithValue(
            const _FixedLocationService(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: RouteDirectionContent(route: route)),
        ),
      ),
    );
    for (
      var attempt = 0;
      attempt < 10 && repository.etaRequestCount == 0;
      attempt++
    ) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(repository.etaRequestCount, 1);

    await tester.pump(const Duration(seconds: 9));
    expect(repository.etaRequestCount, 1);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(repository.etaRequestCount, 2);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 20));
    expect(repository.etaRequestCount, 2);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(repository.etaRequestCount, 3);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _FixedLocationService implements LocationService {
  const _FixedLocationService();

  @override
  Future<DeviceLocation> getCurrentLocation() async => const DeviceLocation(
    latitude: 22.41,
    longitude: 113.98,
    accuracyMeters: 5,
  );

  @override
  Future<bool> openRelevantSettings(LocationFailureType failureType) async =>
      true;
}

class _CountingBusRepository implements BusRepository {
  _CountingBusRepository({required this.route, required this.stop});

  final BusRoute route;
  final BusStop stop;
  int etaRequestCount = 0;

  @override
  Future<List<BusRoute>> getDirections(BusRoute route) async => [this.route];

  @override
  Future<List<EtaRecord>> getEta(BusRoute route, BusStop stop) async {
    etaRequestCount++;
    return [
      EtaRecord(
        stopId: stop.id,
        sequence: stop.sequence,
        etaSequence: 1,
        destinationTc: route.destinationTc,
        remarkTc: '',
        eta: DateTime.now().add(const Duration(minutes: 5)),
        dataTimestamp: DateTime.now(),
      ),
    ];
  }

  @override
  Future<List<BusRoute>> getRoutes({bool forceRefresh = false}) async => [
    route,
  ];

  @override
  Future<List<BusStop>> getStops(
    BusRoute route, {
    bool forceRefresh = false,
  }) async => [stop];
}
