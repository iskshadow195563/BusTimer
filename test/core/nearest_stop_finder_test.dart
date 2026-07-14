import 'package:bustimer/core/location/location_service.dart';
import 'package:bustimer/core/location/nearest_stop_finder.dart';
import 'package:bustimer/data/models/bus_stop.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('使用官方座標找出與裝置位置距離最近的車站', () {
    const stops = [
      BusStop(
        id: 'far',
        nameTc: '較遠車站',
        sequence: 1,
        latitude: 22.3000,
        longitude: 114.1700,
      ),
      BusStop(
        id: 'near',
        nameTc: '最近車站',
        sequence: 2,
        latitude: 22.3101,
        longitude: 114.1801,
      ),
    ];
    const location = DeviceLocation(
      latitude: 22.3100,
      longitude: 114.1800,
      accuracyMeters: 8,
    );

    final result = findNearestStop(stops, location);

    expect(result?.stop.id, 'near');
    expect(result!.distanceMeters, lessThan(20));
  });

  test('忽略沒有有效經緯度的車站', () {
    const invalidStop = BusStop(
      id: 'invalid',
      nameTc: '沒有座標',
      sequence: 1,
      latitude: 0,
      longitude: 0,
    );
    const location = DeviceLocation(
      latitude: 22.3,
      longitude: 114.1,
      accuracyMeters: 10,
    );

    expect(findNearestStop([invalidStop], location), isNull);
  });
}
