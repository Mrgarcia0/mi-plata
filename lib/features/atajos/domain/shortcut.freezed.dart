// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shortcut.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Shortcut {

 String get id;@JsonKey(name: 'user_id') String get userId; String get name;@JsonKey(name: 'direction', fromJson: movementDirectionFromJson, toJson: movementDirectionToJson) MovementDirection get direction; int? get amount;@JsonKey(name: 'category_id') String? get categoryId;@JsonKey(name: 'account_id') String? get accountId; String? get icon; int get position;@JsonKey(name: 'use_count') int get useCount;@JsonKey(name: 'last_used_at') DateTime? get lastUsedAt;
/// Create a copy of Shortcut
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShortcutCopyWith<Shortcut> get copyWith => _$ShortcutCopyWithImpl<Shortcut>(this as Shortcut, _$identity);

  /// Serializes this Shortcut to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Shortcut;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Shortcut&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.useCount, _this.useCount) || other.useCount == _this.useCount)&&(identical(other.lastUsedAt, _this.lastUsedAt) || other.lastUsedAt == _this.lastUsedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Shortcut;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.name,_this.direction,_this.amount,_this.categoryId,_this.accountId,_this.icon,_this.position,_this.useCount,_this.lastUsedAt);
}

@override
String toString() {
  final _this = this as Shortcut;
  return 'Shortcut(id: ${_this.id}, userId: ${_this.userId}, name: ${_this.name}, direction: ${_this.direction}, amount: ${_this.amount}, categoryId: ${_this.categoryId}, accountId: ${_this.accountId}, icon: ${_this.icon}, position: ${_this.position}, useCount: ${_this.useCount}, lastUsedAt: ${_this.lastUsedAt})';
}


}

/// @nodoc
abstract mixin class $ShortcutCopyWith<$Res>  {
  factory $ShortcutCopyWith(Shortcut value, $Res Function(Shortcut) _then) = _$ShortcutCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'user_id') String userId, String name,@JsonKey(name: 'direction', fromJson: movementDirectionFromJson, toJson: movementDirectionToJson) MovementDirection direction, int? amount,@JsonKey(name: 'category_id') String? categoryId,@JsonKey(name: 'account_id') String? accountId, String? icon, int position,@JsonKey(name: 'use_count') int useCount,@JsonKey(name: 'last_used_at') DateTime? lastUsedAt
});




}
/// @nodoc
class _$ShortcutCopyWithImpl<$Res>
    implements $ShortcutCopyWith<$Res> {
  _$ShortcutCopyWithImpl(this._self, this._then);

  final Shortcut _self;
  final $Res Function(Shortcut) _then;

/// Create a copy of Shortcut
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? name = null,Object? direction = null,Object? amount = freezed,Object? categoryId = freezed,Object? accountId = freezed,Object? icon = freezed,Object? position = null,Object? useCount = null,Object? lastUsedAt = freezed,}) {
  return _then(Shortcut(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as MovementDirection,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,useCount: null == useCount ? _self.useCount : useCount // ignore: cast_nullable_to_non_nullable
as int,lastUsedAt: freezed == lastUsedAt ? _self.lastUsedAt : lastUsedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Shortcut].
extension ShortcutPatterns on Shortcut {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Shortcut value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Shortcut() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Shortcut value)  $default,){
final _that = this;
switch (_that) {
case _Shortcut():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Shortcut value)?  $default,){
final _that = this;
switch (_that) {
case _Shortcut() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'user_id')  String userId,  String name, @JsonKey(name: 'direction', fromJson: movementDirectionFromJson, toJson: movementDirectionToJson)  MovementDirection direction,  int? amount, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'account_id')  String? accountId,  String? icon,  int position, @JsonKey(name: 'use_count')  int useCount, @JsonKey(name: 'last_used_at')  DateTime? lastUsedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Shortcut() when $default != null:
return $default(_that.id,_that.userId,_that.name,_that.direction,_that.amount,_that.categoryId,_that.accountId,_that.icon,_that.position,_that.useCount,_that.lastUsedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'user_id')  String userId,  String name, @JsonKey(name: 'direction', fromJson: movementDirectionFromJson, toJson: movementDirectionToJson)  MovementDirection direction,  int? amount, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'account_id')  String? accountId,  String? icon,  int position, @JsonKey(name: 'use_count')  int useCount, @JsonKey(name: 'last_used_at')  DateTime? lastUsedAt)  $default,) {final _that = this;
switch (_that) {
case _Shortcut():
return $default(_that.id,_that.userId,_that.name,_that.direction,_that.amount,_that.categoryId,_that.accountId,_that.icon,_that.position,_that.useCount,_that.lastUsedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'user_id')  String userId,  String name, @JsonKey(name: 'direction', fromJson: movementDirectionFromJson, toJson: movementDirectionToJson)  MovementDirection direction,  int? amount, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'account_id')  String? accountId,  String? icon,  int position, @JsonKey(name: 'use_count')  int useCount, @JsonKey(name: 'last_used_at')  DateTime? lastUsedAt)?  $default,) {final _that = this;
switch (_that) {
case _Shortcut() when $default != null:
return $default(_that.id,_that.userId,_that.name,_that.direction,_that.amount,_that.categoryId,_that.accountId,_that.icon,_that.position,_that.useCount,_that.lastUsedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Shortcut implements Shortcut {
  const _Shortcut({required this.id, @JsonKey(name: 'user_id') required this.userId, required this.name, @JsonKey(name: 'direction', fromJson: movementDirectionFromJson, toJson: movementDirectionToJson) required this.direction, this.amount, @JsonKey(name: 'category_id') this.categoryId, @JsonKey(name: 'account_id') this.accountId, this.icon, this.position = 0, @JsonKey(name: 'use_count') this.useCount = 0, @JsonKey(name: 'last_used_at') this.lastUsedAt});
  factory _Shortcut.fromJson(Map<String, dynamic> json) => _$ShortcutFromJson(json);

@override final  String id;
@override@JsonKey(name: 'user_id') final  String userId;
@override final  String name;
@override@JsonKey(name: 'direction', fromJson: movementDirectionFromJson, toJson: movementDirectionToJson) final  MovementDirection direction;
@override final  int? amount;
@override@JsonKey(name: 'category_id') final  String? categoryId;
@override@JsonKey(name: 'account_id') final  String? accountId;
@override final  String? icon;
@override@JsonKey() final  int position;
@override@JsonKey(name: 'use_count') final  int useCount;
@override@JsonKey(name: 'last_used_at') final  DateTime? lastUsedAt;

/// Create a copy of Shortcut
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShortcutCopyWith<_Shortcut> get copyWith => __$ShortcutCopyWithImpl<_Shortcut>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShortcutToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Shortcut&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.position, position) || other.position == position)&&(identical(other.useCount, useCount) || other.useCount == useCount)&&(identical(other.lastUsedAt, lastUsedAt) || other.lastUsedAt == lastUsedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,name,direction,amount,categoryId,accountId,icon,position,useCount,lastUsedAt);
}

@override
String toString() {
    return 'Shortcut(id: $id, userId: $userId, name: $name, direction: $direction, amount: $amount, categoryId: $categoryId, accountId: $accountId, icon: $icon, position: $position, useCount: $useCount, lastUsedAt: $lastUsedAt)';
}


}

/// @nodoc
abstract mixin class _$ShortcutCopyWith<$Res> implements $ShortcutCopyWith<$Res> {
  factory _$ShortcutCopyWith(_Shortcut value, $Res Function(_Shortcut) _then) = __$ShortcutCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'user_id') String userId, String name,@JsonKey(name: 'direction', fromJson: movementDirectionFromJson, toJson: movementDirectionToJson) MovementDirection direction, int? amount,@JsonKey(name: 'category_id') String? categoryId,@JsonKey(name: 'account_id') String? accountId, String? icon, int position,@JsonKey(name: 'use_count') int useCount,@JsonKey(name: 'last_used_at') DateTime? lastUsedAt
});




}
/// @nodoc
class __$ShortcutCopyWithImpl<$Res>
    implements _$ShortcutCopyWith<$Res> {
  __$ShortcutCopyWithImpl(this._self, this._then);

  final _Shortcut _self;
  final $Res Function(_Shortcut) _then;

/// Create a copy of Shortcut
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? name = null,Object? direction = null,Object? amount = freezed,Object? categoryId = freezed,Object? accountId = freezed,Object? icon = freezed,Object? position = null,Object? useCount = null,Object? lastUsedAt = freezed,}) {
  return _then(_Shortcut(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as MovementDirection,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,useCount: null == useCount ? _self.useCount : useCount // ignore: cast_nullable_to_non_nullable
as int,lastUsedAt: freezed == lastUsedAt ? _self.lastUsedAt : lastUsedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
