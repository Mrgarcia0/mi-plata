import 'package:mi_plata/core/data/supabase_gateway.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/features/atajos/domain/shortcut.dart';

/// Acceso a los atajos del usuario.
///
/// Se abstrae para poder simularlo en las pruebas sin llamar a Supabase.
abstract interface class ShortcutsRepository {
  /// Los atajos que no se han borrado, de una dirección, ordenados por
  /// `position` y luego por nombre.
  Future<List<Shortcut>> fetchShortcuts(MovementDirection direction);

  /// Crea un atajo.
  Future<Shortcut> createShortcut({
    required String name,
    required MovementDirection direction,
    int? amount,
    String? categoryId,
    String? accountId,
    String? icon,
    int position,
  });

  /// Actualiza un atajo existente (no toca `position`: eso es [reorder]).
  Future<Shortcut> updateShortcut({
    required String id,
    required String name,
    required MovementDirection direction,
    int? amount,
    String? categoryId,
    String? accountId,
    String? icon,
  });

  /// Borra un atajo de forma suave: le pone `deleted_at`.
  Future<void> deleteShortcut(String id);

  /// Guarda el nuevo orden: cada id queda en la posición que ocupa en [ids].
  Future<void> reorder(List<String> ids);

  /// Anota que se usó el atajo: suma 1 a `use_count` y actualiza
  /// `last_used_at`.
  Future<void> registerUse(String id);
}

/// Implementación real sobre Supabase.
class SupabaseShortcutsRepository implements ShortcutsRepository {
  new(this._gateway);

  final SupabaseGateway _gateway;

  static const String _table = 'shortcuts';

  @override
  Future<List<Shortcut>> fetchShortcuts(MovementDirection direction) async {
    try {
      final shortcuts =
          (await _fetchAll())
              .where((shortcut) => shortcut.direction == direction)
              .toList()
            ..sort(_byPositionThenName);
      return shortcuts;
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<Shortcut> createShortcut({
    required String name,
    required MovementDirection direction,
    int? amount,
    String? categoryId,
    String? accountId,
    String? icon,
    int position = 0,
  }) async {
    try {
      final row = await _gateway.insertSingle(_table, {
        'name': name,
        'direction': movementDirectionToJson(direction),
        'amount': amount,
        'category_id': categoryId,
        'account_id': accountId,
        'icon': icon,
        'position': position,
      });
      return Shortcut.fromJson(row);
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<Shortcut> updateShortcut({
    required String id,
    required String name,
    required MovementDirection direction,
    int? amount,
    String? categoryId,
    String? accountId,
    String? icon,
  }) async {
    try {
      final row = await _gateway.updateSingle(_table, id, {
        'name': name,
        'direction': movementDirectionToJson(direction),
        'amount': amount,
        'category_id': categoryId,
        'account_id': accountId,
        'icon': icon,
      });
      return Shortcut.fromJson(row);
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<void> deleteShortcut(String id) async {
    try {
      // Borrado suave: nunca se hace DELETE.
      await _gateway.updateById(_table, id, {
        'deleted_at': DateTime.now().toUtc().toIso8601String(),
      });
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<void> reorder(List<String> ids) async {
    try {
      for (var index = 0; index < ids.length; index++) {
        await _gateway.updateById(_table, ids[index], {'position': index});
      }
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<void> registerUse(String id) async {
    try {
      final rows = await _fetchRows();
      Shortcut? current;
      for (final row in rows) {
        final shortcut = Shortcut.fromJson(row);
        if (shortcut.id == id) {
          current = shortcut;
          break;
        }
      }
      if (current == null) {
        throw const DataException('No encontramos ese atajo.');
      }
      await _gateway.updateById(_table, id, {
        'use_count': current.useCount + 1,
        'last_used_at': DateTime.now().toUtc().toIso8601String(),
      });
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  Future<List<Shortcut>> _fetchAll() async =>
      (await _fetchRows()).map(Shortcut.fromJson).toList();

  Future<List<Map<String, dynamic>>> _fetchRows() => _gateway.select(
    _table,
    onlyNotDeleted: true,
    orderBy: 'position',
    ascending: true,
  );

  int _byPositionThenName(Shortcut a, Shortcut b) {
    final byPosition = a.position.compareTo(b.position);
    if (byPosition != 0) {
      return byPosition;
    }
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }
}
