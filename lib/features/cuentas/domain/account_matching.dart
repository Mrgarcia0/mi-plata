import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/deteccion/domain/parsed_movement.dart';

/// Encuentra la cuenta a la que pertenece un movimiento detectado.
///
/// Mira las cuentas que tienen como `notification_package` el paquete de la
/// app que mandó la notificación (y que no estén archivadas). Si hay varias,
/// se queda con la del mismo `last4`. Si no hay ninguna —o si hay varias y el
/// `last4` no desempata—, devuelve `null` y el movimiento queda "sin cuenta
/// asignada".
Account? accountForMovement(List<Account> accounts, ParsedMovement movement) {
  final candidates = accounts
      .where(
        (account) =>
            !account.archived &&
            account.notificationPackage == movement.sourceApp,
      )
      .toList();
  if (candidates.isEmpty) {
    return null;
  }
  if (candidates.length == 1) {
    return candidates.first;
  }
  final last4 = movement.last4;
  if (last4 == null) {
    return null;
  }
  for (final account in candidates) {
    if (account.last4 == last4) {
      return account;
    }
  }
  return null;
}
