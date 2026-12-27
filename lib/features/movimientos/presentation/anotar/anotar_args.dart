import 'package:mi_plata/features/movimientos/domain/transaction.dart';

/// Con qué se abre la pantalla Anotar cuando se está editando un movimiento.
///
/// [transaction] es el movimiento que se edita y [confirmOnSave] indica que, al
/// guardar, además de actualizar el movimiento debe quedar **confirmado** (es
/// el caso de "Editar monto" desde la pantalla de confirmar).
class AnotarArgs {
  /// Crea los argumentos de edición.
  const new({required this.transaction, this.confirmOnSave = false});

  /// El movimiento que se edita.
  final Transaction transaction;

  /// Si al guardar el movimiento debe quedar confirmado.
  final bool confirmOnSave;
}
