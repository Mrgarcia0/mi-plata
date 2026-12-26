import 'package:mi_plata/core/utils/dates.dart';
import 'package:mi_plata/features/deteccion/domain/captured_notification.dart';

/// Arma el texto plano con todas las notificaciones capturadas.
///
/// Cada entrada ocupa cuatro líneas, así:
///
/// ```text
/// [app] [fecha hora]
/// título
/// texto
/// ---
/// ```
String buildCapturedCopyText(List<CapturedNotification> entries) {
  final buffer = StringBuffer();
  for (final entry in entries) {
    final date = entry.capturedAt.toLocal();
    final when = '${formatLongDateEs(date)} ${formatTimeHm(date)}';
    buffer
      ..writeln('[${entry.appLabel}] [$when]')
      ..writeln(entry.title ?? '')
      ..writeln(entry.fullText)
      ..writeln('---');
  }
  return buffer.toString();
}
