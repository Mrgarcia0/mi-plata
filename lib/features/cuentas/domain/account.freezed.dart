// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'account.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Account {

 String get id;@JsonKey(name: 'user_id') String get userId; String get name; AccountKind get kind; String? get institution; String? get last4;@JsonKey(name: 'opening_balance') int get openingBalance; bool get archived;@JsonKey(name: 'notification_package') String? get notificationPackage;
/// Create a copy of Account
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountCopyWith<Account> get copyWith => _$AccountCopyWithImpl<Account>(this as Account, _$identity);

  /// Serializes this Account to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Account;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Account&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.institution, _this.institution) || other.institution == _this.institution)&&(identical(other.last4, _this.last4) || other.last4 == _this.last4)&&(identical(other.openingBalance, _this.openingBalance) || other.openingBalance == _this.openingBalance)&&(identical(other.archived, _this.archived) || other.archived == _this.archived)&&(identical(other.notificationPackage, _this.notificationPackage) || other.notificationPackage == _this.notificationPackage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Account;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.name,_this.kind,_this.institution,_this.last4,_this.openingBalance,_this.archived,_this.notificationPackage);
}

@override
String toString() {
  final _this = this as Account;
  return 'Account(id: ${_this.id}, userId: ${_this.userId}, name: ${_this.name}, kind: ${_this.kind}, institution: ${_this.institution}, last4: ${_this.last4}, openingBalance: ${_this.openingBalance}, archived: ${_this.archived}, notificationPackage: ${_this.notificationPackage})';
}


}

/// @nodoc
abstract mixin class $AccountCopyWith<$Res>  {
  factory $AccountCopyWith(Account value, $Res Function(Account) _then) = _$AccountCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'user_id') String userId, String name, AccountKind kind, String? institution, String? last4,@JsonKey(name: 'opening_balance') int openingBalance, bool archived,@JsonKey(name: 'notification_package') String? notificationPackage
});




}
/// @nodoc
class _$AccountCopyWithImpl<$Res>
    implements $AccountCopyWith<$Res> {
  _$AccountCopyWithImpl(this._self, this._then);

  final Account _self;
  final $Res Function(Account) _then;

/// Create a copy of Account
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? name = null,Object? kind = null,Object? institution = freezed,Object? last4 = freezed,Object? openingBalance = null,Object? archived = null,Object? notificationPackage = freezed,}) {
  return _then(Account(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AccountKind,institution: freezed == institution ? _self.institution : institution // ignore: cast_nullable_to_non_nullable
as String?,last4: freezed == last4 ? _self.last4 : last4 // ignore: cast_nullable_to_non_nullable
as String?,openingBalance: null == openingBalance ? _self.openingBalance : openingBalance // ignore: cast_nullable_to_non_nullable
as int,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,notificationPackage: freezed == notificationPackage ? _self.notificationPackage : notificationPackage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Account].
extension AccountPatterns on Account {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Account value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Account() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Account value)  $default,){
final _that = this;
switch (_that) {
case _Account():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Account value)?  $default,){
final _that = this;
switch (_that) {
case _Account() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'user_id')  String userId,  String name,  AccountKind kind,  String? institution,  String? last4, @JsonKey(name: 'opening_balance')  int openingBalance,  bool archived, @JsonKey(name: 'notification_package')  String? notificationPackage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Account() when $default != null:
return $default(_that.id,_that.userId,_that.name,_that.kind,_that.institution,_that.last4,_that.openingBalance,_that.archived,_that.notificationPackage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'user_id')  String userId,  String name,  AccountKind kind,  String? institution,  String? last4, @JsonKey(name: 'opening_balance')  int openingBalance,  bool archived, @JsonKey(name: 'notification_package')  String? notificationPackage)  $default,) {final _that = this;
switch (_that) {
case _Account():
return $default(_that.id,_that.userId,_that.name,_that.kind,_that.institution,_that.last4,_that.openingBalance,_that.archived,_that.notificationPackage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'user_id')  String userId,  String name,  AccountKind kind,  String? institution,  String? last4, @JsonKey(name: 'opening_balance')  int openingBalance,  bool archived, @JsonKey(name: 'notification_package')  String? notificationPackage)?  $default,) {final _that = this;
switch (_that) {
case _Account() when $default != null:
return $default(_that.id,_that.userId,_that.name,_that.kind,_that.institution,_that.last4,_that.openingBalance,_that.archived,_that.notificationPackage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Account implements Account {
  const _Account({required this.id, @JsonKey(name: 'user_id') required this.userId, required this.name, required this.kind, this.institution, this.last4, @JsonKey(name: 'opening_balance') this.openingBalance = 0, this.archived = false, @JsonKey(name: 'notification_package') this.notificationPackage});
  factory _Account.fromJson(Map<String, dynamic> json) => _$AccountFromJson(json);

@override final  String id;
@override@JsonKey(name: 'user_id') final  String userId;
@override final  String name;
@override final  AccountKind kind;
@override final  String? institution;
@override final  String? last4;
@override@JsonKey(name: 'opening_balance') final  int openingBalance;
@override@JsonKey() final  bool archived;
@override@JsonKey(name: 'notification_package') final  String? notificationPackage;

/// Create a copy of Account
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccountCopyWith<_Account> get copyWith => __$AccountCopyWithImpl<_Account>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AccountToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Account&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.institution, institution) || other.institution == institution)&&(identical(other.last4, last4) || other.last4 == last4)&&(identical(other.openingBalance, openingBalance) || other.openingBalance == openingBalance)&&(identical(other.archived, archived) || other.archived == archived)&&(identical(other.notificationPackage, notificationPackage) || other.notificationPackage == notificationPackage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,name,kind,institution,last4,openingBalance,archived,notificationPackage);
}

@override
String toString() {
    return 'Account(id: $id, userId: $userId, name: $name, kind: $kind, institution: $institution, last4: $last4, openingBalance: $openingBalance, archived: $archived, notificationPackage: $notificationPackage)';
}


}

/// @nodoc
abstract mixin class _$AccountCopyWith<$Res> implements $AccountCopyWith<$Res> {
  factory _$AccountCopyWith(_Account value, $Res Function(_Account) _then) = __$AccountCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'user_id') String userId, String name, AccountKind kind, String? institution, String? last4,@JsonKey(name: 'opening_balance') int openingBalance, bool archived,@JsonKey(name: 'notification_package') String? notificationPackage
});




}
/// @nodoc
class __$AccountCopyWithImpl<$Res>
    implements _$AccountCopyWith<$Res> {
  __$AccountCopyWithImpl(this._self, this._then);

  final _Account _self;
  final $Res Function(_Account) _then;

/// Create a copy of Account
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? name = null,Object? kind = null,Object? institution = freezed,Object? last4 = freezed,Object? openingBalance = null,Object? archived = null,Object? notificationPackage = freezed,}) {
  return _then(_Account(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AccountKind,institution: freezed == institution ? _self.institution : institution // ignore: cast_nullable_to_non_nullable
as String?,last4: freezed == last4 ? _self.last4 : last4 // ignore: cast_nullable_to_non_nullable
as String?,openingBalance: null == openingBalance ? _self.openingBalance : openingBalance // ignore: cast_nullable_to_non_nullable
as int,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,notificationPackage: freezed == notificationPackage ? _self.notificationPackage : notificationPackage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
