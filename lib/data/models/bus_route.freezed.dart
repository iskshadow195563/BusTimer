// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bus_route.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BusRoute {

 String get id; String get routeNumber; BusOperator get operator; String get bound; int get serviceType; String get originTc; String get destinationTc; double? get fullFare;
/// Create a copy of BusRoute
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusRouteCopyWith<BusRoute> get copyWith => _$BusRouteCopyWithImpl<BusRoute>(this as BusRoute, _$identity);

  /// Serializes this BusRoute to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusRoute&&(identical(other.id, id) || other.id == id)&&(identical(other.routeNumber, routeNumber) || other.routeNumber == routeNumber)&&(identical(other.operator, operator) || other.operator == operator)&&(identical(other.bound, bound) || other.bound == bound)&&(identical(other.serviceType, serviceType) || other.serviceType == serviceType)&&(identical(other.originTc, originTc) || other.originTc == originTc)&&(identical(other.destinationTc, destinationTc) || other.destinationTc == destinationTc)&&(identical(other.fullFare, fullFare) || other.fullFare == fullFare));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,routeNumber,operator,bound,serviceType,originTc,destinationTc,fullFare);

@override
String toString() {
  return 'BusRoute(id: $id, routeNumber: $routeNumber, operator: $operator, bound: $bound, serviceType: $serviceType, originTc: $originTc, destinationTc: $destinationTc, fullFare: $fullFare)';
}


}

/// @nodoc
abstract mixin class $BusRouteCopyWith<$Res>  {
  factory $BusRouteCopyWith(BusRoute value, $Res Function(BusRoute) _then) = _$BusRouteCopyWithImpl;
@useResult
$Res call({
 String id, String routeNumber, BusOperator operator, String bound, int serviceType, String originTc, String destinationTc, double? fullFare
});




}
/// @nodoc
class _$BusRouteCopyWithImpl<$Res>
    implements $BusRouteCopyWith<$Res> {
  _$BusRouteCopyWithImpl(this._self, this._then);

  final BusRoute _self;
  final $Res Function(BusRoute) _then;

/// Create a copy of BusRoute
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? routeNumber = null,Object? operator = null,Object? bound = null,Object? serviceType = null,Object? originTc = null,Object? destinationTc = null,Object? fullFare = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,routeNumber: null == routeNumber ? _self.routeNumber : routeNumber // ignore: cast_nullable_to_non_nullable
as String,operator: null == operator ? _self.operator : operator // ignore: cast_nullable_to_non_nullable
as BusOperator,bound: null == bound ? _self.bound : bound // ignore: cast_nullable_to_non_nullable
as String,serviceType: null == serviceType ? _self.serviceType : serviceType // ignore: cast_nullable_to_non_nullable
as int,originTc: null == originTc ? _self.originTc : originTc // ignore: cast_nullable_to_non_nullable
as String,destinationTc: null == destinationTc ? _self.destinationTc : destinationTc // ignore: cast_nullable_to_non_nullable
as String,fullFare: freezed == fullFare ? _self.fullFare : fullFare // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [BusRoute].
extension BusRoutePatterns on BusRoute {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BusRoute value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BusRoute() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BusRoute value)  $default,){
final _that = this;
switch (_that) {
case _BusRoute():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BusRoute value)?  $default,){
final _that = this;
switch (_that) {
case _BusRoute() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String routeNumber,  BusOperator operator,  String bound,  int serviceType,  String originTc,  String destinationTc,  double? fullFare)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BusRoute() when $default != null:
return $default(_that.id,_that.routeNumber,_that.operator,_that.bound,_that.serviceType,_that.originTc,_that.destinationTc,_that.fullFare);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String routeNumber,  BusOperator operator,  String bound,  int serviceType,  String originTc,  String destinationTc,  double? fullFare)  $default,) {final _that = this;
switch (_that) {
case _BusRoute():
return $default(_that.id,_that.routeNumber,_that.operator,_that.bound,_that.serviceType,_that.originTc,_that.destinationTc,_that.fullFare);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String routeNumber,  BusOperator operator,  String bound,  int serviceType,  String originTc,  String destinationTc,  double? fullFare)?  $default,) {final _that = this;
switch (_that) {
case _BusRoute() when $default != null:
return $default(_that.id,_that.routeNumber,_that.operator,_that.bound,_that.serviceType,_that.originTc,_that.destinationTc,_that.fullFare);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BusRoute extends BusRoute {
  const _BusRoute({required this.id, required this.routeNumber, required this.operator, required this.bound, required this.serviceType, required this.originTc, required this.destinationTc, this.fullFare}): super._();
  factory _BusRoute.fromJson(Map<String, dynamic> json) => _$BusRouteFromJson(json);

@override final  String id;
@override final  String routeNumber;
@override final  BusOperator operator;
@override final  String bound;
@override final  int serviceType;
@override final  String originTc;
@override final  String destinationTc;
@override final  double? fullFare;

/// Create a copy of BusRoute
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BusRouteCopyWith<_BusRoute> get copyWith => __$BusRouteCopyWithImpl<_BusRoute>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BusRouteToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BusRoute&&(identical(other.id, id) || other.id == id)&&(identical(other.routeNumber, routeNumber) || other.routeNumber == routeNumber)&&(identical(other.operator, operator) || other.operator == operator)&&(identical(other.bound, bound) || other.bound == bound)&&(identical(other.serviceType, serviceType) || other.serviceType == serviceType)&&(identical(other.originTc, originTc) || other.originTc == originTc)&&(identical(other.destinationTc, destinationTc) || other.destinationTc == destinationTc)&&(identical(other.fullFare, fullFare) || other.fullFare == fullFare));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,routeNumber,operator,bound,serviceType,originTc,destinationTc,fullFare);

@override
String toString() {
  return 'BusRoute(id: $id, routeNumber: $routeNumber, operator: $operator, bound: $bound, serviceType: $serviceType, originTc: $originTc, destinationTc: $destinationTc, fullFare: $fullFare)';
}


}

/// @nodoc
abstract mixin class _$BusRouteCopyWith<$Res> implements $BusRouteCopyWith<$Res> {
  factory _$BusRouteCopyWith(_BusRoute value, $Res Function(_BusRoute) _then) = __$BusRouteCopyWithImpl;
@override @useResult
$Res call({
 String id, String routeNumber, BusOperator operator, String bound, int serviceType, String originTc, String destinationTc, double? fullFare
});




}
/// @nodoc
class __$BusRouteCopyWithImpl<$Res>
    implements _$BusRouteCopyWith<$Res> {
  __$BusRouteCopyWithImpl(this._self, this._then);

  final _BusRoute _self;
  final $Res Function(_BusRoute) _then;

/// Create a copy of BusRoute
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? routeNumber = null,Object? operator = null,Object? bound = null,Object? serviceType = null,Object? originTc = null,Object? destinationTc = null,Object? fullFare = freezed,}) {
  return _then(_BusRoute(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,routeNumber: null == routeNumber ? _self.routeNumber : routeNumber // ignore: cast_nullable_to_non_nullable
as String,operator: null == operator ? _self.operator : operator // ignore: cast_nullable_to_non_nullable
as BusOperator,bound: null == bound ? _self.bound : bound // ignore: cast_nullable_to_non_nullable
as String,serviceType: null == serviceType ? _self.serviceType : serviceType // ignore: cast_nullable_to_non_nullable
as int,originTc: null == originTc ? _self.originTc : originTc // ignore: cast_nullable_to_non_nullable
as String,destinationTc: null == destinationTc ? _self.destinationTc : destinationTc // ignore: cast_nullable_to_non_nullable
as String,fullFare: freezed == fullFare ? _self.fullFare : fullFare // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
