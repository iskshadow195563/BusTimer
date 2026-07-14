// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bus_route.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BusRoute _$BusRouteFromJson(Map<String, dynamic> json) => _BusRoute(
  id: json['id'] as String,
  routeNumber: json['routeNumber'] as String,
  operator: $enumDecode(_$BusOperatorEnumMap, json['operator']),
  bound: json['bound'] as String,
  serviceType: (json['serviceType'] as num).toInt(),
  originTc: json['originTc'] as String,
  destinationTc: json['destinationTc'] as String,
  fullFare: (json['fullFare'] as num?)?.toDouble(),
);

Map<String, dynamic> _$BusRouteToJson(_BusRoute instance) => <String, dynamic>{
  'id': instance.id,
  'routeNumber': instance.routeNumber,
  'operator': _$BusOperatorEnumMap[instance.operator]!,
  'bound': instance.bound,
  'serviceType': instance.serviceType,
  'originTc': instance.originTc,
  'destinationTc': instance.destinationTc,
  'fullFare': instance.fullFare,
};

const _$BusOperatorEnumMap = {
  BusOperator.kmb: 'KMB',
  BusOperator.lwb: 'LWB',
  BusOperator.citybus: 'CTB',
};
