import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mi_plata/core/data/supabase_gateway.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/movimientos/application/transactions_repository.dart';
import 'package:mi_plata/features/movimientos/domain/category_suggestion.dart';
import 'package:mi_plata/features/movimientos/domain/pending_item.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Repositorio de movimientos. En las pruebas se sobreescribe con uno falso.
final transactionsRepositoryProvider = Provider<TransactionsRepository>(
  (ref) => SupabaseTransactionsRepository(
    SupabaseClientGateway(Supabase.instance.client),
  ),
);

/// Lista y modifica los movimientos del usuario.
class TransactionsController extends AsyncNotifier<List<Transaction>> {
  @override
  Future<List<Transaction>> build() async {
    final transactions = await ref
        .watch(transactionsRepositoryProvider)
        .fetchTransactions();
    // Los descartados no se muestran en ninguna lista.
    return transactions
        .where(
          (transaction) => transaction.status != TransactionStatus.descartado,
        )
        .toList();
  }

  /// Guarda un movimiento anotado a mano y refresca listas y saldos.
  Future<void> create({
    required String accountId,
    required int amount,
    required MovementDirection direction,
    required DateTime occurredAt,
    String? categoryId,
    String? merchant,
    String? note,
  }) async {
    await ref
        .read(transactionsRepositoryProvider)
        .createTransaction(
          accountId: accountId,
          categoryId: categoryId,
          amount: amount,
          direction: direction,
          occurredAt: occurredAt,
          merchant: merchant,
          note: note,
        );
    _refresh();
  }

  /// Edita un movimiento y refresca listas y saldos.
  Future<void> updateTransaction({
    required String id,
    required String accountId,
    required int amount,
    required MovementDirection direction,
    required DateTime occurredAt,
    String? categoryId,
    String? merchant,
    String? note,
  }) async {
    await ref
        .read(transactionsRepositoryProvider)
        .updateTransaction(
          id: id,
          accountId: accountId,
          categoryId: categoryId,
          amount: amount,
          direction: direction,
          occurredAt: occurredAt,
          merchant: merchant,
          note: note,
        );
    _refresh();
  }

  /// Borra un movimiento de forma suave y refresca listas y saldos.
  Future<void> delete(String id) async {
    await ref.read(transactionsRepositoryProvider).deleteTransaction(id);
    _refresh();
  }

  /// Deshace el borrado de un movimiento y refresca listas y saldos.
  Future<void> restore(String id) async {
    await ref.read(transactionsRepositoryProvider).restoreTransaction(id);
    _refresh();
  }

  /// Confirma un pendiente y refresca listas y saldos.
  ///
  /// Con [groupId] confirma las dos patas de una transferencia a la vez; si no,
  /// confirma el movimiento [id]. [categoryId] y [accountId] son opcionales.
  Future<void> confirmPending({
    String? id,
    String? groupId,
    String? categoryId,
    String? accountId,
  }) async {
    final repository = ref.read(transactionsRepositoryProvider);
    if (groupId != null) {
      await repository.confirmTransferGroup(
        groupId: groupId,
        categoryId: categoryId,
      );
    } else if (id != null) {
      await repository.confirmDetectedTransaction(
        id: id,
        categoryId: categoryId,
        accountId: accountId,
      );
    }
    _refresh();
  }

  /// Descarta un pendiente y refresca listas y saldos.
  ///
  /// Con [groupId] descarta las dos patas de una transferencia a la vez; si no,
  /// descarta el movimiento [id].
  Future<void> discardPending({String? id, String? groupId}) async {
    final repository = ref.read(transactionsRepositoryProvider);
    if (groupId != null) {
      await repository.discardTransferGroup(groupId);
    } else if (id != null) {
      await repository.discardDetectedTransaction(id);
    }
    _refresh();
  }

  void _refresh() {
    ref
      ..invalidateSelf()
      ..invalidate(accountBalancesProvider)
      ..invalidate(pendingTransactionsProvider);
  }
}

/// Los movimientos del usuario, del más nuevo al más viejo.
final transactionsProvider =
    AsyncNotifierProvider<TransactionsController, List<Transaction>>(
      TransactionsController.new,
    );

/// Los movimientos de hoy, del más nuevo al más viejo.
final todayTransactionsProvider = Provider<List<Transaction>>((ref) {
  final transactions =
      ref.watch(transactionsProvider).value ?? const <Transaction>[];
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return transactions.where((transaction) {
    final local = transaction.occurredAt.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    return day == today;
  }).toList();
});

/// La cuenta usada en el último movimiento, si hay alguno.
final lastUsedAccountIdProvider = Provider<String?>((ref) {
  final transactions =
      ref.watch(transactionsProvider).value ?? const <Transaction>[];
  return transactions.isEmpty ? null : transactions.first.accountId;
});

/// Mantiene los movimientos pendientes de confirmar.
///
/// Hace su propia consulta (`status = 'pendiente'`, sin borrar) para no
/// depender de la lista completa de movimientos.
class PendingTransactionsController extends AsyncNotifier<List<PendingItem>> {
  @override
  Future<List<PendingItem>> build() async {
    final transactions = await ref
        .watch(transactionsRepositoryProvider)
        .fetchPendingTransactions();
    return groupPending(transactions);
  }
}

/// Los movimientos pendientes de confirmar, de la más reciente a la más vieja.
///
/// Las dos patas de una misma transferencia entre cuentas propias quedan juntas
/// en un solo [PendingItem].
final pendingTransactionsProvider =
    AsyncNotifierProvider<PendingTransactionsController, List<PendingItem>>(
      PendingTransactionsController.new,
    );

/// La categoría sugerida para un comercio, o `null` si no hay ninguna.
///
/// Sale del último movimiento confirmado con ese comercio.
final Provider<String?> Function(String) categorySuggestionProvider =
    Provider.family<String?, String>((ref, merchant) {
      final transactions =
          ref.watch(transactionsProvider).value ?? const <Transaction>[];
      return suggestedCategoryIdFor(transactions, merchant);
    }).call;
