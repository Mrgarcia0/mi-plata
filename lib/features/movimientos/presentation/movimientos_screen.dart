import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/router.dart';
import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/core/widgets/error_retry_view.dart';
import 'package:mi_plata/features/categorias/application/categories_providers.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';
import 'package:mi_plata/features/movimientos/domain/transaction_groups.dart';
import 'package:mi_plata/features/movimientos/presentation/transaction_tile.dart';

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
          return _MovementsList(transactions: transactions);
        },
      ),
    );
  }
}

class _MovementsList extends ConsumerWidget {
  const new({required this.transactions});

  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsProvider).value ?? const [];
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final accountNames = {
      for (final account in accounts) account.id: account.name,
    };
    final categoryNames = {
      for (final category in categories) category.id: category.name,
    };
    final groups = groupTransactionsByDay(transactions, now: DateTime.now());

    return ListView(
      children: [
        for (final group in groups) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              group.label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final transaction in group.transactions)
            Dismissible(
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
                accountName:
                    accountNames[transaction.accountId] ?? 'Sin cuenta',
                categoryName: transaction.categoryId == null
                    ? 'Sin categoría'
                    : categoryNames[transaction.categoryId] ?? 'Sin categoría',
                onTap: () => context.push(AppRoutes.anotar, extra: transaction),
                onLongPress: () =>
                    unawaited(_confirmDelete(context, ref, transaction)),
              ),
            ),
        ],
      ],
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
