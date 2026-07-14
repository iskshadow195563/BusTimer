import 'dart:math' as math;

import '../../data/models/bus_stop.dart';
import 'location_service.dart';

class NearestStopResult {
  const NearestStopResult({required this.stop, required this.distanceMeters});

  final BusStop stop;
  final double distanceMeters;
}

NearestStopResult? findNearestStop(
  List<BusStop> stops,
  DeviceLocation location,
) {
  NearestStopResult? nearest;
  for (final stop in stops) {
    if (stop.latitude == 0 || stop.longitude == 0) continue;
    final distance = distanceBetweenCoordinates(
      location.latitude,
      location.longitude,
      stop.latitude,
      stop.longitude,
    );
    if (nearest == null || distance < nearest.distanceMeters) {
      nearest = NearestStopResult(stop: stop, distanceMeters: distance);
    }
  }
  return nearest;
}

double distanceBetweenCoordinates(
  double latitude1,
  double longitude1,
  double latitude2,
  double longitude2,
) {
  const earthRadiusMeters = 6371000.0;
  double radians(double degrees) => degrees * math.pi / 180;

  final deltaLatitude = radians(latitude2 - latitude1);
  final deltaLongitude = radians(longitude2 - longitude1);
  final firstLatitude = radians(latitude1);
  final secondLatitude = radians(latitude2);
  final haversine =
      math.sin(deltaLatitude / 2) * math.sin(deltaLatitude / 2) +
      math.cos(firstLatitude) *
          math.cos(secondLatitude) *
          math.sin(deltaLongitude / 2) *
          math.sin(deltaLongitude / 2);
  return earthRadiusMeters *
      2 *
      math.atan2(math.sqrt(haversine), math.sqrt(1 - haversine));
}
