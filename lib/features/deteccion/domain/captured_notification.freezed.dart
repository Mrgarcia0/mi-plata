// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'captured_notification.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CapturedNotification {

 String get id; String get packageName; String get appLabel; DateTime get capturedAt; String? get title; String? get text; String? get bigText;
/// Create a copy of CapturedNotification
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CapturedNotificationCopyWith<CapturedNotification> get copyWith => _$CapturedNotificationCopyWithImpl<CapturedNotification>(this as CapturedNotification, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CapturedNotification;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CapturedNotification&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.packageName, _this.packageName) || other.packageName == _this.packageName)&&(identical(other.appLabel, _this.appLabel) || other.appLabel == _this.appLabel)&&(identical(other.capturedAt, _this.capturedAt) || other.capturedAt == _this.capturedAt)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.bigText, _this.bigText) || other.bigText == _this.bigText));
}


@override
int get hashCode {
  final _this = this as CapturedNotification;
  return Object.hash(runtimeType,_this.id,_this.packageName,_this.appLabel,_this.capturedAt,_this.title,_this.text,_this.bigText);
}

@override
String toString() {
  final _this = this as CapturedNotification;
  return 'CapturedNotification(id: ${_this.id}, packageName: ${_this.packageName}, appLabel: ${_this.appLabel}, capturedAt: ${_this.capturedAt}, title: ${_this.title}, text: ${_this.text}, bigText: ${_this.bigText})';
}


}

/// @nodoc
abstract mixin class $CapturedNotificationCopyWith<$Res>  {
  factory $CapturedNotificationCopyWith(CapturedNotification value, $Res Function(CapturedNotification) _then) = _$CapturedNotificationCopyWithImpl;
@useResult
$Res call({
 String id, String packageName, String appLabel, DateTime capturedAt, String? title, String? text, String? bigText
});




}
/// @nodoc
class _$CapturedNotificationCopyWithImpl<$Res>
    implements $CapturedNotificationCopyWith<$Res> {
  _$CapturedNotificationCopyWithImpl(this._self, this._then);

  final CapturedNotification _self;
  final $Res Function(CapturedNotification) _then;

/// Create a copy of CapturedNotification
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? packageName = null,Object? appLabel = null,Object? capturedAt = null,Object? title = freezed,Object? text = freezed,Object? bigText = freezed,}) {
  return _then(CapturedNotification(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,packageName: null == packageName ? _self.packageName : packageName // ignore: cast_nullable_to_non_nullable
as String,appLabel: null == appLabel ? _self.appLabel : appLabel // ignore: cast_nullable_to_non_nullable
as String,capturedAt: null == capturedAt ? _self.capturedAt : capturedAt // ignore: cast_nullable_to_non_nullable
as DateTime,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,bigText: freezed == bigText ? _self.bigText : bigText // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CapturedNotification].
extension CapturedNotificationPatterns on CapturedNotification {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CapturedNotification value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CapturedNotification() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CapturedNotification value)  $default,){
final _that = this;
switch (_that) {
case _CapturedNotification():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CapturedNotification value)?  $default,){
final _that = this;
switch (_that) {
case _CapturedNotification() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String packageName,  String appLabel,  DateTime capturedAt,  String? title,  String? text,  String? bigText)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CapturedNotification() when $default != null:
return $default(_that.id,_that.packageName,_that.appLabel,_that.capturedAt,_that.title,_that.text,_that.bigText);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String packageName,  String appLabel,  DateTime capturedAt,  String? title,  String? text,  String? bigText)  $default,) {final _that = this;
switch (_that) {
case _CapturedNotification():
return $default(_that.id,_that.packageName,_that.appLabel,_that.capturedAt,_that.title,_that.text,_that.bigText);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String packageName,  String appLabel,  DateTime capturedAt,  String? title,  String? text,  String? bigText)?  $default,) {final _that = this;
switch (_that) {
case _CapturedNotification() when $default != null:
return $default(_that.id,_that.packageName,_that.appLabel,_that.capturedAt,_that.title,_that.text,_that.bigText);case _:
  return null;

}
}

}

/// @nodoc


class _CapturedNotification implements CapturedNotification {
  const _CapturedNotification({required this.id, required this.packageName, required this.appLabel, required this.capturedAt, this.title, this.text, this.bigText});
  

@override final  String id;
@override final  String packageName;
@override final  String appLabel;
@override final  DateTime capturedAt;
@override final  String? title;
@override final  String? text;
@override final  String? bigText;

/// Create a copy of CapturedNotification
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CapturedNotificationCopyWith<_CapturedNotification> get copyWith => __$CapturedNotificationCopyWithImpl<_CapturedNotification>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CapturedNotification&&(identical(other.id, id) || other.id == id)&&(identical(other.packageName, packageName) || other.packageName == packageName)&&(identical(other.appLabel, appLabel) || other.appLabel == appLabel)&&(identical(other.capturedAt, capturedAt) || other.capturedAt == capturedAt)&&(identical(other.title, title) || other.title == title)&&(identical(other.text, text) || other.text == text)&&(identical(other.bigText, bigText) || other.bigText == bigText));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,packageName,appLabel,capturedAt,title,text,bigText);
}

@override
String toString() {
    return 'CapturedNotification(id: $id, packageName: $packageName, appLabel: $appLabel, capturedAt: $capturedAt, title: $title, text: $text, bigText: $bigText)';
}


}

/// @nodoc
abstract mixin class _$CapturedNotificationCopyWith<$Res> implements $CapturedNotificationCopyWith<$Res> {
  factory _$CapturedNotificationCopyWith(_CapturedNotification value, $Res Function(_CapturedNotification) _then) = __$CapturedNotificationCopyWithImpl;
@override @useResult
$Res call({
 String id, String packageName, String appLabel, DateTime capturedAt, String? title, String? text, String? bigText
});




}
/// @nodoc
class __$CapturedNotificationCopyWithImpl<$Res>
    implements _$CapturedNotificationCopyWith<$Res> {
  __$CapturedNotificationCopyWithImpl(this._self, this._then);

  final _CapturedNotification _self;
  final $Res Function(_CapturedNotification) _then;

/// Create a copy of CapturedNotification
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? packageName = null,Object? appLabel = null,Object? capturedAt = null,Object? title = freezed,Object? text = freezed,Object? bigText = freezed,}) {
  return _then(_CapturedNotification(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,packageName: null == packageName ? _self.packageName : packageName // ignore: cast_nullable_to_non_nullable
as String,appLabel: null == appLabel ? _self.appLabel : appLabel // ignore: cast_nullable_to_non_nullable
as String,capturedAt: null == capturedAt ? _self.capturedAt : capturedAt // ignore: cast_nullable_to_non_nullable
as DateTime,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,bigText: freezed == bigText ? _self.bigText : bigText // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
