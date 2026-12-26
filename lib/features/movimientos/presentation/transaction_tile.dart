import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/core/utils/money.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';

/// Fila de un movimiento, usada en Inicio y en Movimientos.
class TransactionTile extends StatelessWidget {
  const new({
    required this.transaction,
    required this.accountName,
    required this.categoryName,
    this.onTap,
    this.onLongPress,
    super.key,
  });

  /// El movimiento a mostrar.
  final Transaction transaction;

  /// Nombre de la cuenta del movimiento.
  final String accountName;

  /// Nombre de la categoría (o "Sin categoría").
  final String categoryName;

  /// Qué hacer al tocar la fila.
  final VoidCallback? onTap;

  /// Qué hacer al mantener presionada la fila.
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isExpense = transaction.direction == MovementDirection.gasto;
    final detail = transaction.merchant ?? transaction.note;
    final subtitle = detail == null || detail.trim().isEmpty
        ? '$categoryName · $accountName'
        : '$categoryName · $accountName · $detail';
    final amount = isExpense
        ? formatCop(-transaction.amount)
        : '+${formatCop(transaction.amount)}';

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isExpense
            ? colors.errorContainer
            : colors.primaryContainer,
        child: Icon(
          isExpense ? Icons.arrow_upward : Icons.arrow_downward,
          color: isExpense
              ? colors.onErrorContainer
              : colors.onPrimaryContainer,
        ),
      ),
      title: Text(categoryName),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(
        amount,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: isExpense ? colors.error : colors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}
