import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:mi_plata/core/domain/movement_direction.dart';

part 'category.freezed.dart';
part 'category.g.dart';

/// Una categoría para clasificar los movimientos.
@freezed
abstract class Category with _$Category {
  const factory({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    required String name,
    @JsonKey(
      name: 'kind',
      fromJson: movementDirectionFromJson,
      toJson: movementDirectionToJson,
    )
    required MovementDirection kind,
    String? icon,
    String? color,
    @JsonKey(name: 'parent_id') String? parentId,
    @Default(false) bool archived,
  }) = _Category;

  factory fromJson(Map<String, dynamic> json) => _$CategoryFromJson(json);
}
