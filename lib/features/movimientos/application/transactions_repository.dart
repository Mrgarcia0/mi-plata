import 'package:mi_plata/core/data/supabase_gateway.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';

/// Acceso a los movimientos del usuario.
///
/// Se abstrae para poder simularlo en las pruebas sin llamar a Supabase.
abstract interface class TransactionsRepository {
  /// Los movimientos que no se han borrado, del más nuevo al más viejo.
  ///
  /// [limit] permite traer solo los últimos movimientos.
  Future<List<Transaction>> fetchTransactions({int? limit});

  /// Guarda un movimiento anotado a mano.
  Future<Transaction> createTransaction({
    required String accountId,
    required int amount,
    required MovementDirection direction,
    required DateTime occurredAt,
    String? categoryId,
    String? merchant,
    String? note,
  });

  /// Actualiza un movimiento existente.
  Future<Transaction> updateTransaction({
    required String id,
    required String accountId,
    required int amount,
    required MovementDirection direction,
    required DateTime occurredAt,
    String? categoryId,
    String? merchant,
    String? note,
  });

  /// Borra un movimiento de forma suave: le pone `deleted_at`.
  Future<void> deleteTransaction(String id);

  /// Deshace el borrado suave de un movimiento.
  Future<void> restoreTransaction(String id);
}

/// Implementación real sobre Supabase.
class SupabaseTransactionsRepository implements TransactionsRepository {
  new(this._gateway);

  final SupabaseGateway _gateway;

  static const String _table = 'transactions';

  @override
  Future<List<Transaction>> fetchTransactions({int? limit}) async {
    try {
      // Por defecto `order` va descendente: el más nuevo primero.
      final rows = await _gateway.select(
        _table,
        onlyNotDeleted: true,
        orderBy: 'occurred_at',
        limit: limit,
      );
      return rows.map(Transaction.fromJson).toList();
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<Transaction> createTransaction({
    required String accountId,
    required int amount,
    required MovementDirection direction,
    required DateTime occurredAt,
    String? categoryId,
    String? merchant,
    String? note,
  }) async {
    try {
      final row = await _gateway.insertSingle(_table, {
        'account_id': accountId,
        'category_id': categoryId,
        'amount': amount,
        'direction': movementDirectionToJson(direction),
        'occurred_at': occurredAt.toUtc().toIso8601String(),
        'merchant': merchant,
        'note': note,
        'source': TransactionSource.manual.name,
        'status': TransactionStatus.confirmado.name,
      });
      return Transaction.fromJson(row);
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<Transaction> updateTransaction({
    required String id,
    required String accountId,
    required int amount,
    required MovementDirection direction,
    required DateTime occurredAt,
    String? categoryId,
    String? merchant,
    String? note,
  }) async {
    try {
      final row = await _gateway.updateSingle(_table, id, {
        'account_id': accountId,
        'category_id': categoryId,
        'amount': amount,
        'direction': movementDirectionToJson(direction),
        'occurred_at': occurredAt.toUtc().toIso8601String(),
        'merchant': merchant,
        'note': note,
      });
      return Transaction.fromJson(row);
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<void> deleteTransaction(String id) async {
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
  Future<void> restoreTransaction(String id) async {
    try {
      await _gateway.updateById(_table, id, {'deleted_at': null});
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }
}
