// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'eta_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EtaRecord {

 String get stopId; int get sequence; int get etaSequence; String get destinationTc; String get remarkTc; DateTime? get eta; DateTime get dataTimestamp;
/// Create a copy of EtaRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EtaRecordCopyWith<EtaRecord> get copyWith => _$EtaRecordCopyWithImpl<EtaRecord>(this as EtaRecord, _$identity);

  /// Serializes this EtaRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EtaRecord&&(identical(other.stopId, stopId) || other.stopId == stopId)&&(identical(other.sequence, sequence) || other.sequence == sequence)&&(identical(other.etaSequence, etaSequence) || other.etaSequence == etaSequence)&&(identical(other.destinationTc, destinationTc) || other.destinationTc == destinationTc)&&(identical(other.remarkTc, remarkTc) || other.remarkTc == remarkTc)&&(identical(other.eta, eta) || other.eta == eta)&&(identical(other.dataTimestamp, dataTimestamp) || other.dataTimestamp == dataTimestamp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,stopId,sequence,etaSequence,destinationTc,remarkTc,eta,dataTimestamp);

@override
String toString() {
  return 'EtaRecord(stopId: $stopId, sequence: $sequence, etaSequence: $etaSequence, destinationTc: $destinationTc, remarkTc: $remarkTc, eta: $eta, dataTimestamp: $dataTimestamp)';
}


}

/// @nodoc
abstract mixin class $EtaRecordCopyWith<$Res>  {
  factory $EtaRecordCopyWith(EtaRecord value, $Res Function(EtaRecord) _then) = _$EtaRecordCopyWithImpl;
@useResult
$Res call({
 String stopId, int sequence, int etaSequence, String destinationTc, String remarkTc, DateTime? eta, DateTime dataTimestamp
});




}
/// @nodoc
class _$EtaRecordCopyWithImpl<$Res>
    implements $EtaRecordCopyWith<$Res> {
  _$EtaRecordCopyWithImpl(this._self, this._then);

  final EtaRecord _self;
  final $Res Function(EtaRecord) _then;

/// Create a copy of EtaRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stopId = null,Object? sequence = null,Object? etaSequence = null,Object? destinationTc = null,Object? remarkTc = null,Object? eta = freezed,Object? dataTimestamp = null,}) {
  return _then(_self.copyWith(
stopId: null == stopId ? _self.stopId : stopId // ignore: cast_nullable_to_non_nullable
as String,sequence: null == sequence ? _self.sequence : sequence // ignore: cast_nullable_to_non_nullable
as int,etaSequence: null == etaSequence ? _self.etaSequence : etaSequence // ignore: cast_nullable_to_non_nullable
as int,destinationTc: null == destinationTc ? _self.destinationTc : destinationTc // ignore: cast_nullable_to_non_nullable
as String,remarkTc: null == remarkTc ? _self.remarkTc : remarkTc // ignore: cast_nullable_to_non_nullable
as String,eta: freezed == eta ? _self.eta : eta // ignore: cast_nullable_to_non_nullable
as DateTime?,dataTimestamp: null == dataTimestamp ? _self.dataTimestamp : dataTimestamp // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [EtaRecord].
extension EtaRecordPatterns on EtaRecord {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EtaRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EtaRecord() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EtaRecord value)  $default,){
final _that = this;
switch (_that) {
case _EtaRecord():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EtaRecord value)?  $default,){
final _that = this;
switch (_that) {
case _EtaRecord() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String stopId,  int sequence,  int etaSequence,  String destinationTc,  String remarkTc,  DateTime? eta,  DateTime dataTimestamp)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EtaRecord() when $default != null:
return $default(_that.stopId,_that.sequence,_that.etaSequence,_that.destinationTc,_that.remarkTc,_that.eta,_that.dataTimestamp);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String stopId,  int sequence,  int etaSequence,  String destinationTc,  String remarkTc,  DateTime? eta,  DateTime dataTimestamp)  $default,) {final _that = this;
switch (_that) {
case _EtaRecord():
return $default(_that.stopId,_that.sequence,_that.etaSequence,_that.destinationTc,_that.remarkTc,_that.eta,_that.dataTimestamp);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String stopId,  int sequence,  int etaSequence,  String destinationTc,  String remarkTc,  DateTime? eta,  DateTime dataTimestamp)?  $default,) {final _that = this;
switch (_that) {
case _EtaRecord() when $default != null:
return $default(_that.stopId,_that.sequence,_that.etaSequence,_that.destinationTc,_that.remarkTc,_that.eta,_that.dataTimestamp);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EtaRecord implements EtaRecord {
  const _EtaRecord({required this.stopId, required this.sequence, required this.etaSequence, required this.destinationTc, required this.remarkTc, required this.eta, required this.dataTimestamp});
  factory _EtaRecord.fromJson(Map<String, dynamic> json) => _$EtaRecordFromJson(json);

@override final  String stopId;
@override final  int sequence;
@override final  int etaSequence;
@override final  String destinationTc;
@override final  String remarkTc;
@override final  DateTime? eta;
@override final  DateTime dataTimestamp;

/// Create a copy of EtaRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EtaRecordCopyWith<_EtaRecord> get copyWith => __$EtaRecordCopyWithImpl<_EtaRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EtaRecordToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EtaRecord&&(identical(other.stopId, stopId) || other.stopId == stopId)&&(identical(other.sequence, sequence) || other.sequence == sequence)&&(identical(other.etaSequence, etaSequence) || other.etaSequence == etaSequence)&&(identical(other.destinationTc, destinationTc) || other.destinationTc == destinationTc)&&(identical(other.remarkTc, remarkTc) || other.remarkTc == remarkTc)&&(identical(other.eta, eta) || other.eta == eta)&&(identical(other.dataTimestamp, dataTimestamp) || other.dataTimestamp == dataTimestamp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,stopId,sequence,etaSequence,destinationTc,remarkTc,eta,dataTimestamp);

@override
String toString() {
  return 'EtaRecord(stopId: $stopId, sequence: $sequence, etaSequence: $etaSequence, destinationTc: $destinationTc, remarkTc: $remarkTc, eta: $eta, dataTimestamp: $dataTimestamp)';
}


}

/// @nodoc
abstract mixin class _$EtaRecordCopyWith<$Res> implements $EtaRecordCopyWith<$Res> {
  factory _$EtaRecordCopyWith(_EtaRecord value, $Res Function(_EtaRecord) _then) = __$EtaRecordCopyWithImpl;
@override @useResult
$Res call({
 String stopId, int sequence, int etaSequence, String destinationTc, String remarkTc, DateTime? eta, DateTime dataTimestamp
});




}
/// @nodoc
class __$EtaRecordCopyWithImpl<$Res>
    implements _$EtaRecordCopyWith<$Res> {
  __$EtaRecordCopyWithImpl(this._self, this._then);

  final _EtaRecord _self;
  final $Res Function(_EtaRecord) _then;

/// Create a copy of EtaRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stopId = null,Object? sequence = null,Object? etaSequence = null,Object? destinationTc = null,Object? remarkTc = null,Object? eta = freezed,Object? dataTimestamp = null,}) {
  return _then(_EtaRecord(
stopId: null == stopId ? _self.stopId : stopId // ignore: cast_nullable_to_non_nullable
as String,sequence: null == sequence ? _self.sequence : sequence // ignore: cast_nullable_to_non_nullable
as int,etaSequence: null == etaSequence ? _self.etaSequence : etaSequence // ignore: cast_nullable_to_non_nullable
as int,destinationTc: null == destinationTc ? _self.destinationTc : destinationTc // ignore: cast_nullable_to_non_nullable
as String,remarkTc: null == remarkTc ? _self.remarkTc : remarkTc // ignore: cast_nullable_to_non_nullable
as String,eta: freezed == eta ? _self.eta : eta // ignore: cast_nullable_to_non_nullable
as DateTime?,dataTimestamp: null == dataTimestamp ? _self.dataTimestamp : dataTimestamp // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
