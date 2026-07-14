import 'package:json_annotation/json_annotation.dart';

enum BusOperator {
  @JsonValue('KMB')
  kmb,
  @JsonValue('LWB')
  lwb,
  @JsonValue('CTB')
  citybus;

  String get code => switch (this) {
    BusOperator.kmb => 'KMB',
    BusOperator.lwb => 'LWB',
    BusOperator.citybus => 'CTB',
  };

  String get displayName => switch (this) {
    BusOperator.kmb => '九巴',
    BusOperator.lwb => '龍運',
    BusOperator.citybus => '城巴',
  };
}
