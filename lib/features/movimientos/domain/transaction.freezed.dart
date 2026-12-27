// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Transaction {

 String get id;@JsonKey(name: 'user_id') String get userId;@JsonKey(name: 'account_id') String get accountId; int get amount;@JsonKey(name: 'direction', fromJson: movementDirectionFromJson, toJson: movementDirectionToJson) MovementDirection get direction;@JsonKey(name: 'occurred_at') DateTime get occurredAt;@JsonKey(name: 'category_id') String? get categoryId; String? get merchant; String? get note; TransactionSource get source; TransactionStatus get status;@JsonKey(name: 'external_ref') String? get externalRef;@JsonKey(name: 'transfer_group_id') String? get transferGroupId;@JsonKey(name: 'card_last4') String? get cardLast4;
/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionCopyWith<Transaction> get copyWith => _$TransactionCopyWithImpl<Transaction>(this as Transaction, _$identity);

  /// Serializes this Transaction to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Transaction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Transaction&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.occurredAt, _this.occurredAt) || other.occurredAt == _this.occurredAt)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.merchant, _this.merchant) || other.merchant == _this.merchant)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.externalRef, _this.externalRef) || other.externalRef == _this.externalRef)&&(identical(other.transferGroupId, _this.transferGroupId) || other.transferGroupId == _this.transferGroupId)&&(identical(other.cardLast4, _this.cardLast4) || other.cardLast4 == _this.cardLast4));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Transaction;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.accountId,_this.amount,_this.direction,_this.occurredAt,_this.categoryId,_this.merchant,_this.note,_this.source,_this.status,_this.externalRef,_this.transferGroupId,_this.cardLast4);
}

@override
String toString() {
  final _this = this as Transaction;
  return 'Transaction(id: ${_this.id}, userId: ${_this.userId}, accountId: ${_this.accountId}, amount: ${_this.amount}, direction: ${_this.direction}, occurredAt: ${_this.occurredAt}, categoryId: ${_this.categoryId}, merchant: ${_this.merchant}, note: ${_this.note}, source: ${_this.source}, status: ${_this.status}, externalRef: ${_this.externalRef}, transferGroupId: ${_this.transferGroupId}, cardLast4: ${_this.cardLast4})';
}


}

/// @nodoc
abstract mixin class $TransactionCopyWith<$Res>  {
  factory $TransactionCopyWith(Transaction value, $Res Function(Transaction) _then) = _$TransactionCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'account_id') String accountId, int amount,@JsonKey(name: 'direction', fromJson: movementDirectionFromJson, toJson: movementDirectionToJson) MovementDirection direction,@JsonKey(name: 'occurred_at') DateTime occurredAt,@JsonKey(name: 'category_id') String? categoryId, String? merchant, String? note, TransactionSource source, TransactionStatus status,@JsonKey(name: 'external_ref') String? externalRef,@JsonKey(name: 'transfer_group_id') String? transferGroupId,@JsonKey(name: 'card_last4') String? cardLast4
});




}
/// @nodoc
class _$TransactionCopyWithImpl<$Res>
    implements $TransactionCopyWith<$Res> {
  _$TransactionCopyWithImpl(this._self, this._then);

  final Transaction _self;
  final $Res Function(Transaction) _then;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? accountId = null,Object? amount = null,Object? direction = null,Object? occurredAt = null,Object? categoryId = freezed,Object? merchant = freezed,Object? note = freezed,Object? source = null,Object? status = null,Object? externalRef = freezed,Object? transferGroupId = freezed,Object? cardLast4 = freezed,}) {
  return _then(Transaction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as MovementDirection,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,merchant: freezed == merchant ? _self.merchant : merchant // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as TransactionSource,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TransactionStatus,externalRef: freezed == externalRef ? _self.externalRef : externalRef // ignore: cast_nullable_to_non_nullable
as String?,transferGroupId: freezed == transferGroupId ? _self.transferGroupId : transferGroupId // ignore: cast_nullable_to_non_nullable
as String?,cardLast4: freezed == cardLast4 ? _self.cardLast4 : cardLast4 // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Transaction].
extension TransactionPatterns on Transaction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Transaction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Transaction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Transaction value)  $default,){
final _that = this;
switch (_that) {
case _Transaction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Transaction value)?  $default,){
final _that = this;
switch (_that) {
case _Transaction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'account_id')  String accountId,  int amount, @JsonKey(name: 'direction', fromJson: movementDirectionFromJson, toJson: movementDirectionToJson)  MovementDirection direction, @JsonKey(name: 'occurred_at')  DateTime occurredAt, @JsonKey(name: 'category_id')  String? categoryId,  String? merchant,  String? note,  TransactionSource source,  TransactionStatus status, @JsonKey(name: 'external_ref')  String? externalRef, @JsonKey(name: 'transfer_group_id')  String? transferGroupId, @JsonKey(name: 'card_last4')  String? cardLast4)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Transaction() when $default != null:
return $default(_that.id,_that.userId,_that.accountId,_that.amount,_that.direction,_that.occurredAt,_that.categoryId,_that.merchant,_that.note,_that.source,_that.status,_that.externalRef,_that.transferGroupId,_that.cardLast4);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'account_id')  String accountId,  int amount, @JsonKey(name: 'direction', fromJson: movementDirectionFromJson, toJson: movementDirectionToJson)  MovementDirection direction, @JsonKey(name: 'occurred_at')  DateTime occurredAt, @JsonKey(name: 'category_id')  String? categoryId,  String? merchant,  String? note,  TransactionSource source,  TransactionStatus status, @JsonKey(name: 'external_ref')  String? externalRef, @JsonKey(name: 'transfer_group_id')  String? transferGroupId, @JsonKey(name: 'card_last4')  String? cardLast4)  $default,) {final _that = this;
switch (_that) {
case _Transaction():
return $default(_that.id,_that.userId,_that.accountId,_that.amount,_that.direction,_that.occurredAt,_that.categoryId,_that.merchant,_that.note,_that.source,_that.status,_that.externalRef,_that.transferGroupId,_that.cardLast4);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'account_id')  String accountId,  int amount, @JsonKey(name: 'direction', fromJson: movementDirectionFromJson, toJson: movementDirectionToJson)  MovementDirection direction, @JsonKey(name: 'occurred_at')  DateTime occurredAt, @JsonKey(name: 'category_id')  String? categoryId,  String? merchant,  String? note,  TransactionSource source,  TransactionStatus status, @JsonKey(name: 'external_ref')  String? externalRef, @JsonKey(name: 'transfer_group_id')  String? transferGroupId, @JsonKey(name: 'card_last4')  String? cardLast4)?  $default,) {final _that = this;
switch (_that) {
case _Transaction() when $default != null:
return $default(_that.id,_that.userId,_that.accountId,_that.amount,_that.direction,_that.occurredAt,_that.categoryId,_that.merchant,_that.note,_that.source,_that.status,_that.externalRef,_that.transferGroupId,_that.cardLast4);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Transaction implements Transaction {
  const _Transaction({required this.id, @JsonKey(name: 'user_id') required this.userId, @JsonKey(name: 'account_id') required this.accountId, required this.amount, @JsonKey(name: 'direction', fromJson: movementDirectionFromJson, toJson: movementDirectionToJson) required this.direction, @JsonKey(name: 'occurred_at') required this.occurredAt, @JsonKey(name: 'category_id') this.categoryId, this.merchant, this.note, this.source = TransactionSource.manual, this.status = TransactionStatus.confirmado, @JsonKey(name: 'external_ref') this.externalRef, @JsonKey(name: 'transfer_group_id') this.transferGroupId, @JsonKey(name: 'card_last4') this.cardLast4});
  factory _Transaction.fromJson(Map<String, dynamic> json) => _$TransactionFromJson(json);

@override final  String id;
@override@JsonKey(name: 'user_id') final  String userId;
@override@JsonKey(name: 'account_id') final  String accountId;
@override final  int amount;
@override@JsonKey(name: 'direction', fromJson: movementDirectionFromJson, toJson: movementDirectionToJson) final  MovementDirection direction;
@override@JsonKey(name: 'occurred_at') final  DateTime occurredAt;
@override@JsonKey(name: 'category_id') final  String? categoryId;
@override final  String? merchant;
@override final  String? note;
@override@JsonKey() final  TransactionSource source;
@override@JsonKey() final  TransactionStatus status;
@override@JsonKey(name: 'external_ref') final  String? externalRef;
@override@JsonKey(name: 'transfer_group_id') final  String? transferGroupId;
@override@JsonKey(name: 'card_last4') final  String? cardLast4;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionCopyWith<_Transaction> get copyWith => __$TransactionCopyWithImpl<_Transaction>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransactionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Transaction&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.merchant, merchant) || other.merchant == merchant)&&(identical(other.note, note) || other.note == note)&&(identical(other.source, source) || other.source == source)&&(identical(other.status, status) || other.status == status)&&(identical(other.externalRef, externalRef) || other.externalRef == externalRef)&&(identical(other.transferGroupId, transferGroupId) || other.transferGroupId == transferGroupId)&&(identical(other.cardLast4, cardLast4) || other.cardLast4 == cardLast4));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,accountId,amount,direction,occurredAt,categoryId,merchant,note,source,status,externalRef,transferGroupId,cardLast4);
}

@override
String toString() {
    return 'Transaction(id: $id, userId: $userId, accountId: $accountId, amount: $amount, direction: $direction, occurredAt: $occurredAt, categoryId: $categoryId, merchant: $merchant, note: $note, source: $source, status: $status, externalRef: $externalRef, transferGroupId: $transferGroupId, cardLast4: $cardLast4)';
}


}

/// @nodoc
abstract mixin class _$TransactionCopyWith<$Res> implements $TransactionCopyWith<$Res> {
  factory _$TransactionCopyWith(_Transaction value, $Res Function(_Transaction) _then) = __$TransactionCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'account_id') String accountId, int amount,@JsonKey(name: 'direction', fromJson: movementDirectionFromJson, toJson: movementDirectionToJson) MovementDirection direction,@JsonKey(name: 'occurred_at') DateTime occurredAt,@JsonKey(name: 'category_id') String? categoryId, String? merchant, String? note, TransactionSource source, TransactionStatus status,@JsonKey(name: 'external_ref') String? externalRef,@JsonKey(name: 'transfer_group_id') String? transferGroupId,@JsonKey(name: 'card_last4') String? cardLast4
});




}
/// @nodoc
class __$TransactionCopyWithImpl<$Res>
    implements _$TransactionCopyWith<$Res> {
  __$TransactionCopyWithImpl(this._self, this._then);

  final _Transaction _self;
  final $Res Function(_Transaction) _then;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? accountId = null,Object? amount = null,Object? direction = null,Object? occurredAt = null,Object? categoryId = freezed,Object? merchant = freezed,Object? note = freezed,Object? source = null,Object? status = null,Object? externalRef = freezed,Object? transferGroupId = freezed,Object? cardLast4 = freezed,}) {
  return _then(_Transaction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as MovementDirection,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,merchant: freezed == merchant ? _self.merchant : merchant // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as TransactionSource,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TransactionStatus,externalRef: freezed == externalRef ? _self.externalRef : externalRef // ignore: cast_nullable_to_non_nullable
as String?,transferGroupId: freezed == transferGroupId ? _self.transferGroupId : transferGroupId // ignore: cast_nullable_to_non_nullable
as String?,cardLast4: freezed == cardLast4 ? _self.cardLast4 : cardLast4 // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
