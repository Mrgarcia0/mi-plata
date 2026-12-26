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
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        12,
        AppSpacing.screen,
        24,
      ),
      children: [
        for (final group in groups) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
            child: Text(
              group.label,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < group.transactions.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                  _DismissibleRow(
                    transaction: group.transactions[i],
                    accountName:
                        accountNames[group.transactions[i].accountId] ??
                        'Sin cuenta',
                    categoryName: group.transactions[i].categoryId == null
                        ? 'Sin categoría'
                        : categoryNames[group.transactions[i].categoryId] ??
                              'Sin categoría',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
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
