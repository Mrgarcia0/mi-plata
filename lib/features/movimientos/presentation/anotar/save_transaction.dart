import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/features/atajos/application/shortcuts_providers.dart';
import 'package:mi_plata/features/categorias/application/categories_providers.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/anotar_controller.dart';

/// Guarda el movimiento del formulario de Anotar (nuevo o editado).
///
/// Si [transaction] es `null` crea uno nuevo y, si corresponde, guarda el
/// atajo o registra su uso. En edición, con [confirmOnSave] el movimiento
/// queda confirmado. El estado de "guardando" se avisa con [onSaving].
Future<void> saveAnotarTransaction({
  required BuildContext context,
  required WidgetRef ref,
  required AnotarController controller,
  required String note,
  required Transaction? transaction,
  required ValueChanged<bool> onSaving,
  bool confirmOnSave = false,
}) async {
  final accounts = ref.read(activeAccountsProvider);
  final accountId = controller.resolveAccountId(
    accounts,
    lastUsedAccountId: ref.read(lastUsedAccountIdProvider),
  );
  final categoryId = controller.categoryId;
  if (controller.amount == 0 || accountId == null || categoryId == null) {
    return;
  }
  onSaving(true);

  final transactions = ref.read(transactionsProvider.notifier);
  final shortcuts = ref.read(shortcutsProvider.notifier);
  final selectedShortcutId = controller.selectedShortcutId;
  final saveAsShortcut = controller.saveAsShortcut;
  try {
    if (transaction == null) {
      await transactions.create(
        accountId: accountId,
        categoryId: categoryId,
        amount: controller.amount,
        direction: controller.direction,
        occurredAt: controller.date,
        note: note.isEmpty ? null : note,
      );
      if (saveAsShortcut) {
        // El nombre del atajo es la nota (el comercio) o la categoría.
        final categoryName = ref
            .read(categoriesProvider)
            .value
            ?.where((category) => category.id == categoryId)
            .map((category) => category.name)
            .firstOrNull;
        await shortcuts.create(
          name: note.isNotEmpty ? note : (categoryName ?? 'Atajo'),
          direction: controller.direction,
          amount: controller.amount,
          categoryId: categoryId,
          accountId: accountId,
        );
      } else if (selectedShortcutId != null) {
        // Se anotó desde un atajo (monto variable u "otro monto"): solo se
        // registra el uso. El movimiento ya se creó con el monto escrito.
        await shortcuts.registerUse(selectedShortcutId);
      }
    } else {
      await transactions.updateTransaction(
        id: transaction.id,
        accountId: accountId,
        categoryId: categoryId,
        amount: controller.amount,
        direction: controller.direction,
        occurredAt: controller.date,
        merchant: transaction.merchant,
        note: note.isEmpty ? null : note,
      );
      if (confirmOnSave) {
        await transactions.confirmPending(
          id: transaction.id,
          categoryId: categoryId,
          accountId: accountId,
        );
      }
    }
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Guardado')));
    Navigator.of(context).pop(true);
  } on Object catch (error) {
    if (!context.mounted) {
      return;
    }
    onSaving(false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(messageForError(error))));
  }
}
