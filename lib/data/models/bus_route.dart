import 'package:freezed_annotation/freezed_annotation.dart';

import 'bus_operator.dart';

part 'bus_route.freezed.dart';
part 'bus_route.g.dart';

@freezed
abstract class BusRoute with _$BusRoute {
  const BusRoute._();

  const factory BusRoute({
    required String id,
    required String routeNumber,
    required BusOperator operator,
    required String bound,
    required int serviceType,
    required String originTc,
    required String destinationTc,
    double? fullFare,
  }) = _BusRoute;

  factory BusRoute.fromJson(Map<String, dynamic> json) =>
      _$BusRouteFromJson(json);

  String get directionLabel => '往 $destinationTc';

  String get storageKey => id;
}
