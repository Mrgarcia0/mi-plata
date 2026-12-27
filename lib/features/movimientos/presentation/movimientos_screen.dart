import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/router.dart';
import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/core/widgets/error_retry_view.dart';
import 'package:mi_plata/features/categorias/application/categories_providers.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:mi_plata/features/movimientos/domain/movement_group.dart';
import 'package:mi_plata/features/movimientos/domain/pending_item.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';
import 'package:mi_plata/features/movimientos/domain/transaction_groups.dart';
import 'package:mi_plata/features/movimientos/presentation/transaction_tile.dart';
import 'package:mi_plata/features/movimientos/presentation/transfer_detail_sheet.dart';

/// Lista de movimientos agrupados por día.
class MovimientosScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Movimientos')),
      body: transactionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorRetryView(
          error: error,
          onRetry: () => ref.invalidate(transactionsProvider),
        ),
        data: (transactions) {
          if (transactions.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Todavía no tienes movimientos.\nToca "Anotar" para empezar.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return _MovementsView(transactions: transactions);
        },
      ),
    );
  }
}

class _MovementsView extends ConsumerWidget {
  const new({required this.transactions});

  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final accounts = ref.watch(accountsProvider).value ?? const [];
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final accountNames = {
      for (final account in accounts) account.id: account.name,
    };
    final categoryNames = {
      for (final category in categories) category.id: category.name,
    };
    String accountNameOf(String id) => accountNames[id] ?? 'Sin cuenta';
    String categoryNameOf(String? id) =>
        id == null ? 'Sin categoría' : categoryNames[id] ?? 'Sin categoría';

    final pendingAsync = ref.watch(pendingTransactionsProvider);
    if (pendingAsync.hasError) {
      debugPrint('No se pudieron cargar los pendientes: ${pendingAsync.error}');
      return ErrorRetryView(
        error: pendingAsync.error!,
        onRetry: () => ref.invalidate(pendingTransactionsProvider),
      );
    }
    final pending = pendingAsync.value ?? const <PendingItem>[];
    final confirmed = transactions
        .where(
          (transaction) => transaction.status != TransactionStatus.pendiente,
        )
        .toList();
    final days = groupTransactionsByDay(confirmed, now: DateTime.now());

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        12,
        AppSpacing.screen,
        24,
      ),
      children: [
        if (pending.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
            child: Text(
              'Por confirmar (${pending.length})',
              style: theme.textTheme.titleSmall,
            ),
          ),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < pending.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                  _PendingRow(
                    item: pending[i],
                    accountNameOf: accountNameOf,
                    categoryNameOf: categoryNameOf,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        for (final day in days)
          _DaySection(
            day: day,
            accountNameOf: accountNameOf,
            categoryNameOf: categoryNameOf,
          ),
      ],
    );
  }
}

/// Un día con sus filas (movimientos sueltos y transferencias).
class _DaySection extends StatelessWidget {
  const new({
    required this.day,
    required this.accountNameOf,
    required this.categoryNameOf,
  });

  final DayGroup day;
  final String Function(String accountId) accountNameOf;
  final String Function(String? categoryId) categoryNameOf;

  @override
  Widget build(BuildContext context) {
    final groups = groupByTransfer(day.transactions);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
          child: Text(day.label, style: Theme.of(context).textTheme.titleSmall),
        ),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < groups.length; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                _DayRow(
                  group: groups[i],
                  accountNameOf: accountNameOf,
                  categoryNameOf: categoryNameOf,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Fila de un movimiento por confirmar, con su etiqueta.
class _PendingRow extends StatelessWidget {
  const new({
    required this.item,
    required this.accountNameOf,
    required this.categoryNameOf,
  });

  final PendingItem item;
  final String Function(String accountId) accountNameOf;
  final String Function(String? categoryId) categoryNameOf;

  @override
  Widget build(BuildContext context) {
    void openConfirmar() => unawaited(
      context.push(
        AppRoutes.confirmar,
        extra: item.transferGroupId ?? item.movement.id,
      ),
    );
    if (item.isTransfer) {
      return TransferTile(
        fromName: accountNameOf(item.source.accountId),
        toName: accountNameOf(item.destination.accountId),
        amount: item.movement.amount,
        label: 'Por confirmar',
        onTap: openConfirmar,
      );
    }
    final transaction = item.movement;
    return TransactionTile(
      transaction: transaction,
      accountName: accountNameOf(transaction.accountId),
      categoryName: categoryNameOf(transaction.categoryId),
      label: 'Por confirmar',
      onTap: openConfirmar,
    );
  }
}

/// Fila ya confirmada de un día: un movimiento suelto o una transferencia.
class _DayRow extends StatelessWidget {
  const new({
    required this.group,
    required this.accountNameOf,
    required this.categoryNameOf,
  });

  final MovementGroup group;
  final String Function(String accountId) accountNameOf;
  final String Function(String? categoryId) categoryNameOf;

  @override
  Widget build(BuildContext context) {
    if (group.isTransfer) {
      return TransferTile(
        fromName: accountNameOf(group.source.accountId),
        toName: accountNameOf(group.destination.accountId),
        amount: group.movement.amount,
        onTap: () => unawaited(
          showTransferDetailSheet(
            context,
            group: group,
            accountNameOf: accountNameOf,
          ),
        ),
      );
    }
    final transaction = group.movement;
    return _DismissibleRow(
      transaction: transaction,
      accountName: accountNameOf(transaction.accountId),
      categoryName: categoryNameOf(transaction.categoryId),
    );
  }
}

class _DismissibleRow extends ConsumerWidget {
  const new({
    required this.transaction,
    required this.accountName,
    required this.categoryName,
  });

  final Transaction transaction;
  final String accountName;
  final String categoryName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: ValueKey(transaction.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: Theme.of(context).colorScheme.errorContainer,
        child: Icon(
          Icons.delete_outline,
          color: Theme.of(context).colorScheme.onErrorContainer,
        ),
      ),
      confirmDismiss: (_) async {
        await _confirmDelete(context, ref, transaction);
        // El borrado lo maneja la lista, no el Dismissible.
        return false;
      },
      child: TransactionTile(
        transaction: transaction,
        accountName: accountName,
        categoryName: categoryName,
        onTap: () => context.push(AppRoutes.anotar, extra: transaction),
        onLongPress: () => unawaited(_confirmDelete(context, ref, transaction)),
      ),
    );
  }
}

/// Pide confirmación, borra (suave) y ofrece "Deshacer".
Future<void> _confirmDelete(
  BuildContext context,
  WidgetRef ref,
  Transaction transaction,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Borrar movimiento'),
      content: const Text('¿Quieres borrar este movimiento?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Borrar'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) {
    return;
  }

  final messenger = ScaffoldMessenger.of(context);
  final controller = ref.read(transactionsProvider.notifier);
  try {
    await controller.delete(transaction.id);
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Movimiento borrado'),
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: () => unawaited(_restore(ref, transaction.id, messenger)),
        ),
      ),
    );
  } on Object catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(messageForError(error))));
  }
}

Future<void> _restore(
  WidgetRef ref,
  String id,
  ScaffoldMessengerState messenger,
) async {
  try {
    await ref.read(transactionsProvider.notifier).restore(id);
  } on Object catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(messageForError(error))));
  }
}
