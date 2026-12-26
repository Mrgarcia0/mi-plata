// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shortcut.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Shortcut _$ShortcutFromJson(Map<String, dynamic> json) => _Shortcut(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  name: json['name'] as String,
  direction: movementDirectionFromJson(json['direction'] as String),
  amount: (json['amount'] as num?)?.toInt(),
  categoryId: json['category_id'] as String?,
  accountId: json['account_id'] as String?,
  icon: json['icon'] as String?,
  position: (json['position'] as num?)?.toInt() ?? 0,
  useCount: (json['use_count'] as num?)?.toInt() ?? 0,
  lastUsedAt: json['last_used_at'] == null
      ? null
      : DateTime.parse(json['last_used_at'] as String),
);

Map<String, dynamic> _$ShortcutToJson(_Shortcut instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'name': instance.name,
  'direction': movementDirectionToJson(instance.direction),
  'amount': instance.amount,
  'category_id': instance.categoryId,
  'account_id': instance.accountId,
  'icon': instance.icon,
  'position': instance.position,
  'use_count': instance.useCount,
  'last_used_at': instance.lastUsedAt?.toIso8601String(),
};
