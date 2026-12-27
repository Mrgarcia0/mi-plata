import 'package:mi_plata/features/movimientos/domain/transaction.dart';

/// La categoría sugerida para un movimiento, según el comercio.
///
/// Mira el último movimiento **confirmado** con el mismo comercio (sin
/// distinguir mayúsculas ni espacios de sobra) y devuelve su categoría. Si no
/// hay ninguno, o si ese movimiento quedó sin categoría, no sugiere nada.
String? suggestedCategoryIdFor(
  List<Transaction> transactions,
  String? merchant,
) {
  final target = merchant?.trim().toLowerCase();
  if (target == null || target.isEmpty) {
    return null;
  }

  Transaction? latest;
  for (final transaction in transactions) {
    if (transaction.status != TransactionStatus.confirmado) {
      continue;
    }
    if (transaction.categoryId == null) {
      continue;
    }
    if (transaction.merchant?.trim().toLowerCase() != target) {
      continue;
    }
    if (latest == null || transaction.occurredAt.isAfter(latest.occurredAt)) {
      latest = transaction;
    }
  }
  return latest?.categoryId;
}
