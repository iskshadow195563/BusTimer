// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bus_stop.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BusStop {

 String get id; String get nameTc; int get sequence; double get latitude; double get longitude; double? get fareToTerminus;
/// Create a copy of BusStop
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusStopCopyWith<BusStop> get copyWith => _$BusStopCopyWithImpl<BusStop>(this as BusStop, _$identity);

  /// Serializes this BusStop to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusStop&&(identical(other.id, id) || other.id == id)&&(identical(other.nameTc, nameTc) || other.nameTc == nameTc)&&(identical(other.sequence, sequence) || other.sequence == sequence)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.fareToTerminus, fareToTerminus) || other.fareToTerminus == fareToTerminus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nameTc,sequence,latitude,longitude,fareToTerminus);

@override
String toString() {
  return 'BusStop(id: $id, nameTc: $nameTc, sequence: $sequence, latitude: $latitude, longitude: $longitude, fareToTerminus: $fareToTerminus)';
}


}

/// @nodoc
abstract mixin class $BusStopCopyWith<$Res>  {
  factory $BusStopCopyWith(BusStop value, $Res Function(BusStop) _then) = _$BusStopCopyWithImpl;
@useResult
$Res call({
 String id, String nameTc, int sequence, double latitude, double longitude, double? fareToTerminus
});




}
/// @nodoc
class _$BusStopCopyWithImpl<$Res>
    implements $BusStopCopyWith<$Res> {
  _$BusStopCopyWithImpl(this._self, this._then);

  final BusStop _self;
  final $Res Function(BusStop) _then;

/// Create a copy of BusStop
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nameTc = null,Object? sequence = null,Object? latitude = null,Object? longitude = null,Object? fareToTerminus = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nameTc: null == nameTc ? _self.nameTc : nameTc // ignore: cast_nullable_to_non_nullable
as String,sequence: null == sequence ? _self.sequence : sequence // ignore: cast_nullable_to_non_nullable
as int,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,fareToTerminus: freezed == fareToTerminus ? _self.fareToTerminus : fareToTerminus // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [BusStop].
extension BusStopPatterns on BusStop {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BusStop value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BusStop() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BusStop value)  $default,){
final _that = this;
switch (_that) {
case _BusStop():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BusStop value)?  $default,){
final _that = this;
switch (_that) {
case _BusStop() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String nameTc,  int sequence,  double latitude,  double longitude,  double? fareToTerminus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BusStop() when $default != null:
return $default(_that.id,_that.nameTc,_that.sequence,_that.latitude,_that.longitude,_that.fareToTerminus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String nameTc,  int sequence,  double latitude,  double longitude,  double? fareToTerminus)  $default,) {final _that = this;
switch (_that) {
case _BusStop():
return $default(_that.id,_that.nameTc,_that.sequence,_that.latitude,_that.longitude,_that.fareToTerminus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String nameTc,  int sequence,  double latitude,  double longitude,  double? fareToTerminus)?  $default,) {final _that = this;
switch (_that) {
case _BusStop() when $default != null:
return $default(_that.id,_that.nameTc,_that.sequence,_that.latitude,_that.longitude,_that.fareToTerminus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BusStop implements BusStop {
  const _BusStop({required this.id, required this.nameTc, required this.sequence, required this.latitude, required this.longitude, this.fareToTerminus});
  factory _BusStop.fromJson(Map<String, dynamic> json) => _$BusStopFromJson(json);

@override final  String id;
@override final  String nameTc;
@override final  int sequence;
@override final  double latitude;
@override final  double longitude;
@override final  double? fareToTerminus;

/// Create a copy of BusStop
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BusStopCopyWith<_BusStop> get copyWith => __$BusStopCopyWithImpl<_BusStop>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BusStopToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BusStop&&(identical(other.id, id) || other.id == id)&&(identical(other.nameTc, nameTc) || other.nameTc == nameTc)&&(identical(other.sequence, sequence) || other.sequence == sequence)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.fareToTerminus, fareToTerminus) || other.fareToTerminus == fareToTerminus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nameTc,sequence,latitude,longitude,fareToTerminus);

@override
String toString() {
  return 'BusStop(id: $id, nameTc: $nameTc, sequence: $sequence, latitude: $latitude, longitude: $longitude, fareToTerminus: $fareToTerminus)';
}


}

/// @nodoc
abstract mixin class _$BusStopCopyWith<$Res> implements $BusStopCopyWith<$Res> {
  factory _$BusStopCopyWith(_BusStop value, $Res Function(_BusStop) _then) = __$BusStopCopyWithImpl;
@override @useResult
$Res call({
 String id, String nameTc, int sequence, double latitude, double longitude, double? fareToTerminus
});




}
/// @nodoc
class __$BusStopCopyWithImpl<$Res>
    implements _$BusStopCopyWith<$Res> {
  __$BusStopCopyWithImpl(this._self, this._then);

  final _BusStop _self;
  final $Res Function(_BusStop) _then;

/// Create a copy of BusStop
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nameTc = null,Object? sequence = null,Object? latitude = null,Object? longitude = null,Object? fareToTerminus = freezed,}) {
  return _then(_BusStop(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nameTc: null == nameTc ? _self.nameTc : nameTc // ignore: cast_nullable_to_non_nullable
as String,sequence: null == sequence ? _self.sequence : sequence // ignore: cast_nullable_to_non_nullable
as int,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,fareToTerminus: freezed == fareToTerminus ? _self.fareToTerminus : fareToTerminus // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
