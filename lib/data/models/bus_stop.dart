import 'package:freezed_annotation/freezed_annotation.dart';

part 'bus_stop.freezed.dart';
part 'bus_stop.g.dart';

@freezed
abstract class BusStop with _$BusStop {
  const factory BusStop({
    required String id,
    required String nameTc,
    required int sequence,
    required double latitude,
    required double longitude,
    double? fareToTerminus,
  }) = _BusStop;

  factory BusStop.fromJson(Map<String, dynamic> json) =>
      _$BusStopFromJson(json);
}
