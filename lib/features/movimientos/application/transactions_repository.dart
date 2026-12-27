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

  /// Los movimientos pendientes de confirmar (`status = 'pendiente'`, sin
  /// borrar), del más nuevo al más viejo.
  Future<List<Transaction>> fetchPendingTransactions();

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

  /// Guarda un movimiento detectado como `pendiente` y `notificacion`.
  ///
  /// Usa [externalRef] (el id de la notificación) para no duplicar: hace
  /// `upsert` sobre `user_id, external_ref` e ignora lo que ya exista. La
  /// categoría siempre va vacía: la elige la persona al confirmar.
  Future<void> upsertDetectedTransaction({
    required String accountId,
    required int amount,
    required MovementDirection direction,
    required DateTime occurredAt,
    required String externalRef,
    String? merchant,
    String? cardLast4,
    String? transferGroupId,
  });

  /// Pasa un movimiento detectado a `confirmado`, con la categoría y la cuenta
  /// que elija la persona.
  Future<void> confirmDetectedTransaction({
    required String id,
    String? categoryId,
    String? accountId,
  });

  /// Pasa un movimiento detectado a `descartado`.
  Future<void> discardDetectedTransaction(String id);

  /// Confirma las dos patas de una transferencia interna a la vez.
  Future<void> confirmTransferGroup({
    required String groupId,
    String? categoryId,
  });

  /// Descarta las dos patas de una transferencia interna a la vez.
  Future<void> discardTransferGroup(String groupId);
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
  Future<List<Transaction>> fetchPendingTransactions() async {
    try {
      // Consulta propia y directa: no depende de la lista completa ni de otra
      // consulta que filtre solo los confirmados.
      final rows = await _gateway.select(
        _table,
        onlyNotDeleted: true,
        equalTo: {'status': TransactionStatus.pendiente.name},
        orderBy: 'occurred_at',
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

  @override
  Future<void> upsertDetectedTransaction({
    required String accountId,
    required int amount,
    required MovementDirection direction,
    required DateTime occurredAt,
    required String externalRef,
    String? merchant,
    String? cardLast4,
    String? transferGroupId,
  }) async {
    try {
      // A propósito NO va ni el título ni el texto de la notificación: solo
      // campos del movimiento. El texto nunca sale del teléfono.
      await _gateway.upsert(
        _table,
        [
          {
            'account_id': accountId,
            'amount': amount,
            'direction': movementDirectionToJson(direction),
            'occurred_at': occurredAt.toUtc().toIso8601String(),
            'merchant': merchant,
            'source': TransactionSource.notificacion.name,
            'status': TransactionStatus.pendiente.name,
            'external_ref': externalRef,
            'card_last4': cardLast4,
            'transfer_group_id': transferGroupId,
          },
        ],
        onConflict: 'user_id,external_ref',
        ignoreDuplicates: true,
      );
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<void> confirmDetectedTransaction({
    required String id,
    String? categoryId,
    String? accountId,
  }) async {
    try {
      final values = <String, dynamic>{
        'status': TransactionStatus.confirmado.name,
      };
      if (categoryId != null) {
        values['category_id'] = categoryId;
      }
      if (accountId != null) {
        values['account_id'] = accountId;
      }
      await _gateway.updateById(_table, id, values);
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<void> discardDetectedTransaction(String id) async {
    try {
      await _gateway.updateById(_table, id, {
        'status': TransactionStatus.descartado.name,
      });
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<void> confirmTransferGroup({
    required String groupId,
    String? categoryId,
  }) async {
    try {
      final values = <String, dynamic>{
        'status': TransactionStatus.confirmado.name,
      };
      if (categoryId != null) {
        values['category_id'] = categoryId;
      }
      await _gateway.updateWhere(_table, 'transfer_group_id', groupId, values);
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<void> discardTransferGroup(String groupId) async {
    try {
      await _gateway.updateWhere(_table, 'transfer_group_id', groupId, {
        'status': TransactionStatus.descartado.name,
      });
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }
}
