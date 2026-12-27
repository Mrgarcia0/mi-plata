import 'package:mi_plata/features/deteccion/domain/captured_notification.dart';
import 'package:mi_plata/features/deteccion/domain/parsed_movement.dart';
import 'package:mi_plata/features/deteccion/domain/text_utils.dart';

/// Lee la notificación de un banco y la convierte en un movimiento propuesto.
///
/// Cada banco tiene su propio parser y, si ninguno entiende la notificación,
/// queda el parser genérico como respaldo. Para sumar un banco nuevo basta con
/// implementar esta interfaz y agregarlo a la lista del lector.
abstract interface class BankParser {
  /// Si este parser sabe leer notificaciones de esta app.
  bool canHandle(CapturedNotification notification);

  /// Lee la notificación, o devuelve `null` si no la entiende.
  ParsedMovement? parse(CapturedNotification notification);
}

/// Une el título y el texto de una notificación en una sola cadena.
String notificationFullText(CapturedNotification notification) =>
    '${notification.title ?? ''}\n${notification.fullText}'.trim();

/// El texto sin tildes y en minúsculas, para buscar palabras clave sin pelear
/// con mayúsculas ni acentos.
String notificationSearchText(CapturedNotification notification) =>
    stripAccents(notificationFullText(notification)).toLowerCase();
