import 'package:bustimer/data/models/bus_operator.dart';
import 'package:bustimer/data/models/bus_route.dart';
import 'package:bustimer/presentation/viewmodels/home_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const routes = [
    BusRoute(
      id: 'CTB|970|O|1',
      routeNumber: '970',
      operator: BusOperator.citybus,
      bound: 'O',
      serviceType: 1,
      originTc: '數碼港',
      destinationTc: '蘇屋',
    ),
    BusRoute(
      id: 'CTB|970X|O|1',
      routeNumber: '970X',
      operator: BusOperator.citybus,
      bound: 'O',
      serviceType: 1,
      originTc: '香港仔',
      destinationTc: '長沙灣',
    ),
    BusRoute(
      id: 'LWB|A41|O|1',
      routeNumber: 'A41',
      operator: BusOperator.lwb,
      bound: 'O',
      serviceType: 1,
      originTc: '沙田',
      destinationTc: '機場',
    ),
  ];

  test('路線搜尋使用前綴並即時計算', () {
    const state = HomeState(routes: routes, query: '970', isLoading: false);
    expect(state.searchResults.map((route) => route.routeNumber), [
      '970',
      '970X',
    ]);
  });

  test('最近搜尋按保存次序映射路線', () {
    const state = HomeState(
      routes: routes,
      recentIds: ['LWB|A41|O|1', 'CTB|970|O|1'],
      isLoading: false,
    );
    expect(state.recentRoutes.map((route) => route.routeNumber), [
      'A41',
      '970',
    ]);
  });

  test('2500 個方向的前綴搜尋低於 50ms', () {
    final largeRoutes = List.generate(
      2500,
      (index) => BusRoute(
        id: 'KMB|$index|O|1',
        routeNumber: '$index',
        operator: BusOperator.kmb,
        bound: 'O',
        serviceType: 1,
        originTc: '起點 $index',
        destinationTc: '終點 $index',
      ),
    );
    final state = HomeState(
      routes: largeRoutes,
      query: '970',
      isLoading: false,
    );
    final stopwatch = Stopwatch()..start();
    final results = state.searchResults;
    stopwatch.stop();

    expect(results, isNotEmpty);
    expect(stopwatch.elapsedMilliseconds, lessThan(50));
  });
}
