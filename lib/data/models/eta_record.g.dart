// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'eta_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EtaRecord _$EtaRecordFromJson(Map<String, dynamic> json) => _EtaRecord(
  stopId: json['stopId'] as String,
  sequence: (json['sequence'] as num).toInt(),
  etaSequence: (json['etaSequence'] as num).toInt(),
  destinationTc: json['destinationTc'] as String,
  remarkTc: json['remarkTc'] as String,
  eta: json['eta'] == null ? null : DateTime.parse(json['eta'] as String),
  dataTimestamp: DateTime.parse(json['dataTimestamp'] as String),
);

Map<String, dynamic> _$EtaRecordToJson(_EtaRecord instance) =>
    <String, dynamic>{
      'stopId': instance.stopId,
      'sequence': instance.sequence,
      'etaSequence': instance.etaSequence,
      'destinationTc': instance.destinationTc,
      'remarkTc': instance.remarkTc,
      'eta': instance.eta?.toIso8601String(),
      'dataTimestamp': instance.dataTimestamp.toIso8601String(),
    };
