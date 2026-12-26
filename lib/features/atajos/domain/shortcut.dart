import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:mi_plata/core/domain/movement_direction.dart';

part 'shortcut.freezed.dart';
part 'shortcut.g.dart';

/// Un atajo de "lo de siempre": un toque y queda anotado.
///
/// [amount] es `null` cuando el atajo tiene monto variable: la app pide
/// escribirlo al usarlo. La plata siempre se maneja como [int] de pesos.
@freezed
abstract class Shortcut with _$Shortcut {
  const factory({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    required String name,
    @JsonKey(
      name: 'direction',
      fromJson: movementDirectionFromJson,
      toJson: movementDirectionToJson,
    )
    required MovementDirection direction,
    int? amount,
    @JsonKey(name: 'category_id') String? categoryId,
    @JsonKey(name: 'account_id') String? accountId,
    String? icon,
    @Default(0) int position,
    @JsonKey(name: 'use_count') @Default(0) int useCount,
    @JsonKey(name: 'last_used_at') DateTime? lastUsedAt,
  }) = _Shortcut;

  factory fromJson(Map<String, dynamic> json) => _$ShortcutFromJson(json);
}
