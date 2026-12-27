// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'internal_transfer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InternalTransfer {

 ParsedMovement get desde; ParsedMovement get hacia; int get monto;
/// Create a copy of InternalTransfer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InternalTransferCopyWith<InternalTransfer> get copyWith => _$InternalTransferCopyWithImpl<InternalTransfer>(this as InternalTransfer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as InternalTransfer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InternalTransfer&&(identical(other.desde, _this.desde) || other.desde == _this.desde)&&(identical(other.hacia, _this.hacia) || other.hacia == _this.hacia)&&(identical(other.monto, _this.monto) || other.monto == _this.monto));
}


@override
int get hashCode {
  final _this = this as InternalTransfer;
  return Object.hash(runtimeType,_this.desde,_this.hacia,_this.monto);
}

@override
String toString() {
  final _this = this as InternalTransfer;
  return 'InternalTransfer(desde: ${_this.desde}, hacia: ${_this.hacia}, monto: ${_this.monto})';
}


}

/// @nodoc
abstract mixin class $InternalTransferCopyWith<$Res>  {
  factory $InternalTransferCopyWith(InternalTransfer value, $Res Function(InternalTransfer) _then) = _$InternalTransferCopyWithImpl;
@useResult
$Res call({
 ParsedMovement desde, ParsedMovement hacia, int monto
});


$ParsedMovementCopyWith<$Res> get desde;$ParsedMovementCopyWith<$Res> get hacia;

}
/// @nodoc
class _$InternalTransferCopyWithImpl<$Res>
    implements $InternalTransferCopyWith<$Res> {
  _$InternalTransferCopyWithImpl(this._self, this._then);

  final InternalTransfer _self;
  final $Res Function(InternalTransfer) _then;

/// Create a copy of InternalTransfer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? desde = null,Object? hacia = null,Object? monto = null,}) {
  return _then(InternalTransfer(
desde: null == desde ? _self.desde : desde // ignore: cast_nullable_to_non_nullable
as ParsedMovement,hacia: null == hacia ? _self.hacia : hacia // ignore: cast_nullable_to_non_nullable
as ParsedMovement,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of InternalTransfer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ParsedMovementCopyWith<$Res> get desde {
  
  return $ParsedMovementCopyWith<$Res>(_self.desde, (value) {
    return _then(_self.copyWith(desde: value));
  });
}/// Create a copy of InternalTransfer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ParsedMovementCopyWith<$Res> get hacia {
  
  return $ParsedMovementCopyWith<$Res>(_self.hacia, (value) {
    return _then(_self.copyWith(hacia: value));
  });
}
}


/// Adds pattern-matching-related methods to [InternalTransfer].
extension InternalTransferPatterns on InternalTransfer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InternalTransfer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InternalTransfer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InternalTransfer value)  $default,){
final _that = this;
switch (_that) {
case _InternalTransfer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InternalTransfer value)?  $default,){
final _that = this;
switch (_that) {
case _InternalTransfer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ParsedMovement desde,  ParsedMovement hacia,  int monto)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InternalTransfer() when $default != null:
return $default(_that.desde,_that.hacia,_that.monto);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ParsedMovement desde,  ParsedMovement hacia,  int monto)  $default,) {final _that = this;
switch (_that) {
case _InternalTransfer():
return $default(_that.desde,_that.hacia,_that.monto);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ParsedMovement desde,  ParsedMovement hacia,  int monto)?  $default,) {final _that = this;
switch (_that) {
case _InternalTransfer() when $default != null:
return $default(_that.desde,_that.hacia,_that.monto);case _:
  return null;

}
}

}

/// @nodoc


class _InternalTransfer implements InternalTransfer {
  const _InternalTransfer({required this.desde, required this.hacia, required this.monto});
  

@override final  ParsedMovement desde;
@override final  ParsedMovement hacia;
@override final  int monto;

/// Create a copy of InternalTransfer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InternalTransferCopyWith<_InternalTransfer> get copyWith => __$InternalTransferCopyWithImpl<_InternalTransfer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InternalTransfer&&(identical(other.desde, desde) || other.desde == desde)&&(identical(other.hacia, hacia) || other.hacia == hacia)&&(identical(other.monto, monto) || other.monto == monto));
}


@override
int get hashCode {
    return Object.hash(runtimeType,desde,hacia,monto);
}

@override
String toString() {
    return 'InternalTransfer(desde: $desde, hacia: $hacia, monto: $monto)';
}


}

/// @nodoc
abstract mixin class _$InternalTransferCopyWith<$Res> implements $InternalTransferCopyWith<$Res> {
  factory _$InternalTransferCopyWith(_InternalTransfer value, $Res Function(_InternalTransfer) _then) = __$InternalTransferCopyWithImpl;
@override @useResult
$Res call({
 ParsedMovement desde, ParsedMovement hacia, int monto
});


@override $ParsedMovementCopyWith<$Res> get desde;@override $ParsedMovementCopyWith<$Res> get hacia;

}
/// @nodoc
class __$InternalTransferCopyWithImpl<$Res>
    implements _$InternalTransferCopyWith<$Res> {
  __$InternalTransferCopyWithImpl(this._self, this._then);

  final _InternalTransfer _self;
  final $Res Function(_InternalTransfer) _then;

/// Create a copy of InternalTransfer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? desde = null,Object? hacia = null,Object? monto = null,}) {
  return _then(_InternalTransfer(
desde: null == desde ? _self.desde : desde // ignore: cast_nullable_to_non_nullable
as ParsedMovement,hacia: null == hacia ? _self.hacia : hacia // ignore: cast_nullable_to_non_nullable
as ParsedMovement,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of InternalTransfer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ParsedMovementCopyWith<$Res> get desde {
  
  return $ParsedMovementCopyWith<$Res>(_self.desde, (value) {
    return _then(_self.copyWith(desde: value));
  });
}/// Create a copy of InternalTransfer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ParsedMovementCopyWith<$Res> get hacia {
  
  return $ParsedMovementCopyWith<$Res>(_self.hacia, (value) {
    return _then(_self.copyWith(hacia: value));
  });
}
}

// dart format on
