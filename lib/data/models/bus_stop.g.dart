// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bus_stop.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BusStop _$BusStopFromJson(Map<String, dynamic> json) => _BusStop(
  id: json['id'] as String,
  nameTc: json['nameTc'] as String,
  sequence: (json['sequence'] as num).toInt(),
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  fareToTerminus: (json['fareToTerminus'] as num?)?.toDouble(),
);

Map<String, dynamic> _$BusStopToJson(_BusStop instance) => <String, dynamic>{
  'id': instance.id,
  'nameTc': instance.nameTc,
  'sequence': instance.sequence,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'fareToTerminus': instance.fareToTerminus,
};
