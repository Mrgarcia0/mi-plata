import 'package:mi_plata/features/deteccion/domain/bank_parser.dart';
import 'package:mi_plata/features/deteccion/domain/captured_notification.dart';
import 'package:mi_plata/features/deteccion/domain/generic_parser.dart';
import 'package:mi_plata/features/deteccion/domain/nequi_parser.dart';
import 'package:mi_plata/features/deteccion/domain/nubank_parser.dart';
import 'package:mi_plata/features/deteccion/domain/parsed_movement.dart';

/// Recorre los parsers, en orden, y devuelve la lectura del primero que
/// entienda la notificación.
///
/// El orden importa: los bancos conocidos van antes que el genérico de
/// respaldo. Para sumar un banco nuevo basta con agregar su parser a la lista.
class NotificationParser {
  /// Crea el lector con los parsers por defecto, o con una lista propia (útil
  /// en las pruebas).
  const new({
    this.parsers = const [NequiParser(), NubankParser(), GenericParser()],
  });

  /// Los parsers que se recorren, en orden.
  final List<BankParser> parsers;

  /// Lee la notificación, o devuelve `null` si ningún parser la entiende.
  ParsedMovement? parse(CapturedNotification notification) {
    for (final parser in parsers) {
      if (!parser.canHandle(notification)) {
        continue;
      }
      final movement = parser.parse(notification);
      if (movement != null) {
        return movement;
      }
    }
    return null;
  }
}
