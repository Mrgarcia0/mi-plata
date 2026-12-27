import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/deteccion/domain/amount_parser.dart';
import 'package:mi_plata/features/deteccion/domain/bank_parser.dart';
import 'package:mi_plata/features/deteccion/domain/captured_notification.dart';
import 'package:mi_plata/features/deteccion/domain/parsed_movement.dart';

/// Lee las notificaciones de Nubank (Nu).
class NubankParser implements BankParser {
  /// Crea el parser de Nubank.
  const new();

  /// Confianza con la que se leen los textos reconocidos de Nubank.
  static const double confidence = 0.9;

  static final RegExp _receivedCounterparty = RegExp(
    r'\bde\s+(.+?)\s+con\b',
    caseSensitive: false,
  );

  static final RegExp _sentCounterparty = RegExp(
    r'le enviaste a\s+(.+?)\s+en\s+su\s+cuenta',
    caseSensitive: false,
  );

  static final RegExp _destination = RegExp(
    r'en su cuenta de\s+([a-záéíóúñ]+)',
    caseSensitive: false,
  );

  @override
  bool canHandle(CapturedNotification notification) =>
      notification.appLabel.toLowerCase().contains('nu');

  @override
  ParsedMovement? parse(CapturedNotification notification) {
    final text = notificationSearchText(notification);
    final raw = notificationFullText(notification);

    final MovementKind kind;
    final MovementDirection direction;
    if (text.contains('recibiste') || text.contains('te llego')) {
      kind = MovementKind.transferenciaRecibida;
      direction = MovementDirection.ingreso;
    } else if (text.contains('enviaste')) {
      kind = MovementKind.transferenciaEnviada;
      direction = MovementDirection.gasto;
    } else {
      return null;
    }

    final amount = parseAmount(raw);
    if (amount == null) {
      return null;
    }

    return ParsedMovement(
      kind: kind,
      direction: direction,
      amount: amount,
      counterparty: _counterpartyOf(kind, raw),
      destinationApp: kind == MovementKind.transferenciaEnviada
          ? _destinationOf(raw)
          : null,
      sourceApp: notification.packageName,
      sourceLabel: notification.appLabel,
      postedAt: notification.capturedAt,
      confidence: confidence,
      notificationId: notification.id,
    );
  }

  String? _counterpartyOf(MovementKind kind, String raw) {
    final pattern = kind == MovementKind.transferenciaRecibida
        ? _receivedCounterparty
        : _sentCounterparty;
    final value = pattern.firstMatch(raw)?.group(1)?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  String? _destinationOf(String raw) => _destination.firstMatch(raw)?.group(1);
}
