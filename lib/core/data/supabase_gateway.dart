import 'package:supabase_flutter/supabase_flutter.dart';

/// Envuelve las consultas de Supabase que usan los repositorios.
///
/// Es a propósito muy delgada: así los repositorios se pueden probar sin red
/// reemplazándola por un doble de prueba (con `mocktail`). Simular directo los
/// *builders* de PostgREST no sirve en la práctica, porque implementan
/// `Future` con un `then<U>` genérico que termina haciendo la petición HTTP.
abstract interface class SupabaseGateway {
  /// SELECT de [source] (una tabla o una vista), ordenado.
  ///
  /// Con [onlyNotDeleted] agrega `deleted_at is null`, que es como se ocultan
  /// las filas borradas de forma suave.
  Future<List<Map<String, dynamic>>> select(
    String source, {
    required String orderBy,
    bool ascending = false,
    bool onlyNotDeleted = false,
    int? limit,
  });

  /// INSERT de una fila y devuelve la fila guardada.
  Future<Map<String, dynamic>> insertSingle(
    String table,
    Map<String, dynamic> values,
  );

  /// UPDATE de la fila con [id] y devuelve la fila actualizada.
  Future<Map<String, dynamic>> updateSingle(
    String table,
    String id,
    Map<String, dynamic> values,
  );

  /// UPDATE de la fila con [id], sin devolver la fila.
  Future<void> updateById(String table, String id, Map<String, dynamic> values);
}

/// Implementación real sobre un [SupabaseClient].
class SupabaseClientGateway implements SupabaseGateway {
  new(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Map<String, dynamic>>> select(
    String source, {
    required String orderBy,
    bool ascending = false,
    bool onlyNotDeleted = false,
    int? limit,
  }) async {
    var filter = _client.from(source).select();
    if (onlyNotDeleted) {
      filter = filter.isFilter('deleted_at', null);
    }
    final ordered = filter.order(orderBy, ascending: ascending);
    return limit == null ? await ordered : await ordered.limit(limit);
  }

  @override
  Future<Map<String, dynamic>> insertSingle(
    String table,
    Map<String, dynamic> values,
  ) {
    return _client.from(table).insert(values).select().single();
  }

  @override
  Future<Map<String, dynamic>> updateSingle(
    String table,
    String id,
    Map<String, dynamic> values,
  ) {
    return _client.from(table).update(values).eq('id', id).select().single();
  }

  @override
  Future<void> updateById(
    String table,
    String id,
    Map<String, dynamic> values,
  ) async {
    await _client.from(table).update(values).eq('id', id);
  }
}
