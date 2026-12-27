// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'parsed_movement.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ParsedMovement {

@JsonKey(fromJson: movementKindFromJson, toJson: movementKindToJson) MovementKind get kind;@JsonKey(fromJson: movementDirectionFromJson, toJson: movementDirectionToJson) MovementDirection get direction; int get amount; String get sourceApp; String get sourceLabel; DateTime get postedAt; double get confidence; String get notificationId; String? get merchant; String? get counterparty; String? get last4; String? get destinationApp;
/// Create a copy of ParsedMovement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParsedMovementCopyWith<ParsedMovement> get copyWith => _$ParsedMovementCopyWithImpl<ParsedMovement>(this as ParsedMovement, _$identity);

  /// Serializes this ParsedMovement to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ParsedMovement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParsedMovement&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.sourceApp, _this.sourceApp) || other.sourceApp == _this.sourceApp)&&(identical(other.sourceLabel, _this.sourceLabel) || other.sourceLabel == _this.sourceLabel)&&(identical(other.postedAt, _this.postedAt) || other.postedAt == _this.postedAt)&&(identical(other.confidence, _this.confidence) || other.confidence == _this.confidence)&&(identical(other.notificationId, _this.notificationId) || other.notificationId == _this.notificationId)&&(identical(other.merchant, _this.merchant) || other.merchant == _this.merchant)&&(identical(other.counterparty, _this.counterparty) || other.counterparty == _this.counterparty)&&(identical(other.last4, _this.last4) || other.last4 == _this.last4)&&(identical(other.destinationApp, _this.destinationApp) || other.destinationApp == _this.destinationApp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ParsedMovement;
  return Object.hash(runtimeType,_this.kind,_this.direction,_this.amount,_this.sourceApp,_this.sourceLabel,_this.postedAt,_this.confidence,_this.notificationId,_this.merchant,_this.counterparty,_this.last4,_this.destinationApp);
}

@override
String toString() {
  final _this = this as ParsedMovement;
  return 'ParsedMovement(kind: ${_this.kind}, direction: ${_this.direction}, amount: ${_this.amount}, sourceApp: ${_this.sourceApp}, sourceLabel: ${_this.sourceLabel}, postedAt: ${_this.postedAt}, confidence: ${_this.confidence}, notificationId: ${_this.notificationId}, merchant: ${_this.merchant}, counterparty: ${_this.counterparty}, last4: ${_this.last4}, destinationApp: ${_this.destinationApp})';
}


}

/// @nodoc
abstract mixin class $ParsedMovementCopyWith<$Res>  {
  factory $ParsedMovementCopyWith(ParsedMovement value, $Res Function(ParsedMovement) _then) = _$ParsedMovementCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: movementKindFromJson, toJson: movementKindToJson) MovementKind kind,@JsonKey(fromJson: movementDirectionFromJson, toJson: movementDirectionToJson) MovementDirection direction, int amount, String sourceApp, String sourceLabel, DateTime postedAt, double confidence, String notificationId, String? merchant, String? counterparty, String? last4, String? destinationApp
});




}
/// @nodoc
class _$ParsedMovementCopyWithImpl<$Res>
    implements $ParsedMovementCopyWith<$Res> {
  _$ParsedMovementCopyWithImpl(this._self, this._then);

  final ParsedMovement _self;
  final $Res Function(ParsedMovement) _then;

/// Create a copy of ParsedMovement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? direction = null,Object? amount = null,Object? sourceApp = null,Object? sourceLabel = null,Object? postedAt = null,Object? confidence = null,Object? notificationId = null,Object? merchant = freezed,Object? counterparty = freezed,Object? last4 = freezed,Object? destinationApp = freezed,}) {
  return _then(ParsedMovement(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MovementKind,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as MovementDirection,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,sourceApp: null == sourceApp ? _self.sourceApp : sourceApp // ignore: cast_nullable_to_non_nullable
as String,sourceLabel: null == sourceLabel ? _self.sourceLabel : sourceLabel // ignore: cast_nullable_to_non_nullable
as String,postedAt: null == postedAt ? _self.postedAt : postedAt // ignore: cast_nullable_to_non_nullable
as DateTime,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,notificationId: null == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as String,merchant: freezed == merchant ? _self.merchant : merchant // ignore: cast_nullable_to_non_nullable
as String?,counterparty: freezed == counterparty ? _self.counterparty : counterparty // ignore: cast_nullable_to_non_nullable
as String?,last4: freezed == last4 ? _self.last4 : last4 // ignore: cast_nullable_to_non_nullable
as String?,destinationApp: freezed == destinationApp ? _self.destinationApp : destinationApp // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ParsedMovement].
extension ParsedMovementPatterns on ParsedMovement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParsedMovement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParsedMovement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParsedMovement value)  $default,){
final _that = this;
switch (_that) {
case _ParsedMovement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParsedMovement value)?  $default,){
final _that = this;
switch (_that) {
case _ParsedMovement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: movementKindFromJson, toJson: movementKindToJson)  MovementKind kind, @JsonKey(fromJson: movementDirectionFromJson, toJson: movementDirectionToJson)  MovementDirection direction,  int amount,  String sourceApp,  String sourceLabel,  DateTime postedAt,  double confidence,  String notificationId,  String? merchant,  String? counterparty,  String? last4,  String? destinationApp)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParsedMovement() when $default != null:
return $default(_that.kind,_that.direction,_that.amount,_that.sourceApp,_that.sourceLabel,_that.postedAt,_that.confidence,_that.notificationId,_that.merchant,_that.counterparty,_that.last4,_that.destinationApp);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: movementKindFromJson, toJson: movementKindToJson)  MovementKind kind, @JsonKey(fromJson: movementDirectionFromJson, toJson: movementDirectionToJson)  MovementDirection direction,  int amount,  String sourceApp,  String sourceLabel,  DateTime postedAt,  double confidence,  String notificationId,  String? merchant,  String? counterparty,  String? last4,  String? destinationApp)  $default,) {final _that = this;
switch (_that) {
case _ParsedMovement():
return $default(_that.kind,_that.direction,_that.amount,_that.sourceApp,_that.sourceLabel,_that.postedAt,_that.confidence,_that.notificationId,_that.merchant,_that.counterparty,_that.last4,_that.destinationApp);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: movementKindFromJson, toJson: movementKindToJson)  MovementKind kind, @JsonKey(fromJson: movementDirectionFromJson, toJson: movementDirectionToJson)  MovementDirection direction,  int amount,  String sourceApp,  String sourceLabel,  DateTime postedAt,  double confidence,  String notificationId,  String? merchant,  String? counterparty,  String? last4,  String? destinationApp)?  $default,) {final _that = this;
switch (_that) {
case _ParsedMovement() when $default != null:
return $default(_that.kind,_that.direction,_that.amount,_that.sourceApp,_that.sourceLabel,_that.postedAt,_that.confidence,_that.notificationId,_that.merchant,_that.counterparty,_that.last4,_that.destinationApp);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ParsedMovement implements ParsedMovement {
  const _ParsedMovement({@JsonKey(fromJson: movementKindFromJson, toJson: movementKindToJson) required this.kind, @JsonKey(fromJson: movementDirectionFromJson, toJson: movementDirectionToJson) required this.direction, required this.amount, required this.sourceApp, required this.sourceLabel, required this.postedAt, required this.confidence, required this.notificationId, this.merchant, this.counterparty, this.last4, this.destinationApp});
  factory _ParsedMovement.fromJson(Map<String, dynamic> json) => _$ParsedMovementFromJson(json);

@override@JsonKey(fromJson: movementKindFromJson, toJson: movementKindToJson) final  MovementKind kind;
@override@JsonKey(fromJson: movementDirectionFromJson, toJson: movementDirectionToJson) final  MovementDirection direction;
@override final  int amount;
@override final  String sourceApp;
@override final  String sourceLabel;
@override final  DateTime postedAt;
@override final  double confidence;
@override final  String notificationId;
@override final  String? merchant;
@override final  String? counterparty;
@override final  String? last4;
@override final  String? destinationApp;

/// Create a copy of ParsedMovement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParsedMovementCopyWith<_ParsedMovement> get copyWith => __$ParsedMovementCopyWithImpl<_ParsedMovement>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ParsedMovementToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParsedMovement&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.sourceApp, sourceApp) || other.sourceApp == sourceApp)&&(identical(other.sourceLabel, sourceLabel) || other.sourceLabel == sourceLabel)&&(identical(other.postedAt, postedAt) || other.postedAt == postedAt)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.notificationId, notificationId) || other.notificationId == notificationId)&&(identical(other.merchant, merchant) || other.merchant == merchant)&&(identical(other.counterparty, counterparty) || other.counterparty == counterparty)&&(identical(other.last4, last4) || other.last4 == last4)&&(identical(other.destinationApp, destinationApp) || other.destinationApp == destinationApp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,direction,amount,sourceApp,sourceLabel,postedAt,confidence,notificationId,merchant,counterparty,last4,destinationApp);
}

@override
String toString() {
    return 'ParsedMovement(kind: $kind, direction: $direction, amount: $amount, sourceApp: $sourceApp, sourceLabel: $sourceLabel, postedAt: $postedAt, confidence: $confidence, notificationId: $notificationId, merchant: $merchant, counterparty: $counterparty, last4: $last4, destinationApp: $destinationApp)';
}


}

/// @nodoc
abstract mixin class _$ParsedMovementCopyWith<$Res> implements $ParsedMovementCopyWith<$Res> {
  factory _$ParsedMovementCopyWith(_ParsedMovement value, $Res Function(_ParsedMovement) _then) = __$ParsedMovementCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: movementKindFromJson, toJson: movementKindToJson) MovementKind kind,@JsonKey(fromJson: movementDirectionFromJson, toJson: movementDirectionToJson) MovementDirection direction, int amount, String sourceApp, String sourceLabel, DateTime postedAt, double confidence, String notificationId, String? merchant, String? counterparty, String? last4, String? destinationApp
});




}
/// @nodoc
class __$ParsedMovementCopyWithImpl<$Res>
    implements _$ParsedMovementCopyWith<$Res> {
  __$ParsedMovementCopyWithImpl(this._self, this._then);

  final _ParsedMovement _self;
  final $Res Function(_ParsedMovement) _then;

/// Create a copy of ParsedMovement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? direction = null,Object? amount = null,Object? sourceApp = null,Object? sourceLabel = null,Object? postedAt = null,Object? confidence = null,Object? notificationId = null,Object? merchant = freezed,Object? counterparty = freezed,Object? last4 = freezed,Object? destinationApp = freezed,}) {
  return _then(_ParsedMovement(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MovementKind,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as MovementDirection,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,sourceApp: null == sourceApp ? _self.sourceApp : sourceApp // ignore: cast_nullable_to_non_nullable
as String,sourceLabel: null == sourceLabel ? _self.sourceLabel : sourceLabel // ignore: cast_nullable_to_non_nullable
as String,postedAt: null == postedAt ? _self.postedAt : postedAt // ignore: cast_nullable_to_non_nullable
as DateTime,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,notificationId: null == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as String,merchant: freezed == merchant ? _self.merchant : merchant // ignore: cast_nullable_to_non_nullable
as String?,counterparty: freezed == counterparty ? _self.counterparty : counterparty // ignore: cast_nullable_to_non_nullable
as String?,last4: freezed == last4 ? _self.last4 : last4 // ignore: cast_nullable_to_non_nullable
as String?,destinationApp: freezed == destinationApp ? _self.destinationApp : destinationApp // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
