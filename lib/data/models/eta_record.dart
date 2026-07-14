import 'package:freezed_annotation/freezed_annotation.dart';

part 'eta_record.freezed.dart';
part 'eta_record.g.dart';

@freezed
abstract class EtaRecord with _$EtaRecord {
  const factory EtaRecord({
    required String stopId,
    required int sequence,
    required int etaSequence,
    required String destinationTc,
    required String remarkTc,
    required DateTime? eta,
    required DateTime dataTimestamp,
  }) = _EtaRecord;

  factory EtaRecord.fromJson(Map<String, dynamic> json) =>
      _$EtaRecordFromJson(json);
}
