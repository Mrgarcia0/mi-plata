import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/deteccion/domain/amount_parser.dart';
import 'package:mi_plata/features/deteccion/domain/bank_parser.dart';
import 'package:mi_plata/features/deteccion/domain/captured_notification.dart';
import 'package:mi_plata/features/deteccion/domain/parsed_movement.dart';

/// Lee las notificaciones de Nequi: envíos y recepciones de plata.
class NequiParser implements BankParser {
  /// Crea el parser de Nequi.
  const new();

  /// Confianza con la que se leen los textos reconocidos de Nequi.
  static const double confidence = 0.9;

  @override
  bool canHandle(CapturedNotification notification) =>
      notification.appLabel.toLowerCase().contains('nequi');

  @override
  ParsedMovement? parse(CapturedNotification notification) {
    final text = notificationSearchText(notification);

    final MovementKind kind;
    final MovementDirection direction;
    if (text.contains('te enviaron')) {
      kind = MovementKind.transferenciaRecibida;
      direction = MovementDirection.ingreso;
    } else if (text.contains('envio de plata') || text.contains('enviaste')) {
      kind = MovementKind.transferenciaEnviada;
      direction = MovementDirection.gasto;
    } else {
      return null;
    }

    final amount = parseAmount(notificationFullText(notification));
    if (amount == null) {
      return null;
    }

    return ParsedMovement(
      kind: kind,
      direction: direction,
      amount: amount,
      sourceApp: notification.packageName,
      sourceLabel: notification.appLabel,
      postedAt: notification.capturedAt,
      confidence: confidence,
      notificationId: notification.id,
    );
  }
}
