import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/deteccion/domain/amount_parser.dart';
import 'package:mi_plata/features/deteccion/domain/bank_parser.dart';
import 'package:mi_plata/features/deteccion/domain/captured_notification.dart';
import 'package:mi_plata/features/deteccion/domain/parsed_movement.dart';
import 'package:mi_plata/features/deteccion/domain/text_utils.dart';

/// Parser de respaldo: sirve para cualquier banco, con menos confianza.
///
/// Busca el monto y decide la dirección por palabras clave. Nunca inventa un
/// monto: si no encuentra uno, devuelve `null`.
class GenericParser implements BankParser {
  /// Crea el parser genérico.
  const new();

  /// Confianza con la que se lee un texto genérico.
  static const double confidence = 0.4;

  /// Palabras que indican que la plata salió.
  static const List<String> _spendWords = [
    'compraste',
    'compra',
    'pagaste',
    'pago',
    'debito',
    'retiro',
    'retiraste',
    'enviaste',
    'transferiste',
  ];

  /// Palabras que indican que la plata entró.
  static const List<String> _incomeWords = [
    'recibiste',
    'te enviaron',
    'te llego',
    'abono',
    'consignacion',
    'consignaron',
  ];

  /// Palabras de parada: cortan el nombre del comercio.
  static const Set<String> _merchantStops = {
    'por',
    'con',
    'desde',
    'de',
    'del',
    'la',
    'el',
    'los',
    'las',
    'a',
    'y',
  };

  static final RegExp _afterEn = RegExp(r'\ben\s+(.+)', caseSensitive: false);
  static final RegExp _punctuation = RegExp('[.,;:!?]');
  static final RegExp _spaces = RegExp(r'\s+');
  static final RegExp _hasDigit = RegExp(r'\d');
  static final RegExp _maskedLast4 = RegExp(r'\*\s*(\d{4})\b');
  static final RegExp _spokenLast4 = RegExp(
    r'terminad[ao]\s+en\s+(\d{4})\b',
    caseSensitive: false,
  );

  @override
  bool canHandle(CapturedNotification notification) => true;

  @override
  ParsedMovement? parse(CapturedNotification notification) {
    final raw = notificationFullText(notification);
    final text = notificationSearchText(notification);

    final amount = parseAmount(raw);
    if (amount == null) {
      return null;
    }

    final direction = _directionOf(text);
    if (direction == null) {
      return null;
    }

    return ParsedMovement(
      kind: _kindOf(text, direction),
      direction: direction,
      amount: amount,
      merchant: _merchantOf(raw),
      last4: _last4Of(raw),
      sourceApp: notification.packageName,
      sourceLabel: notification.appLabel,
      postedAt: notification.capturedAt,
      confidence: confidence,
      notificationId: notification.id,
    );
  }

  /// Decide la dirección por la primera palabra clave que aparece.
  MovementDirection? _directionOf(String text) {
    int? earliest;
    MovementDirection? direction;
    for (final word in _spendWords) {
      final index = text.indexOf(word);
      if (index != -1 && (earliest == null || index < earliest)) {
        earliest = index;
        direction = MovementDirection.gasto;
      }
    }
    for (final word in _incomeWords) {
      final index = text.indexOf(word);
      if (index != -1 && (earliest == null || index < earliest)) {
        earliest = index;
        direction = MovementDirection.ingreso;
      }
    }
    return direction;
  }

  MovementKind _kindOf(String text, MovementDirection direction) {
    if (direction == MovementDirection.ingreso) {
      return _containsAny(text, ['recibiste', 'te enviaron', 'te llego'])
          ? MovementKind.transferenciaRecibida
          : MovementKind.desconocido;
    }
    if (_containsAny(text, ['compraste', 'compra'])) {
      return MovementKind.compra;
    }
    if (_containsAny(text, ['pagaste', 'pago'])) {
      return MovementKind.pago;
    }
    if (_containsAny(text, ['retiraste', 'retiro', 'debito'])) {
      return MovementKind.retiro;
    }
    if (_containsAny(text, ['enviaste', 'transferiste'])) {
      return MovementKind.transferenciaEnviada;
    }
    return MovementKind.desconocido;
  }

  bool _containsAny(String text, List<String> words) =>
      words.any((word) => text.contains(word));

  /// Saca el comercio de un patrón tipo `en <COMERCIO>`.
  String? _merchantOf(String raw) {
    final match = _afterEn.firstMatch(raw);
    if (match == null) {
      return null;
    }
    final beforePunctuation = match.group(1)!.split(_punctuation).first;
    final merchant = <String>[];
    for (final word in beforePunctuation.split(_spaces)) {
      if (word.isEmpty) {
        continue;
      }
      if (_hasDigit.hasMatch(word)) {
        break;
      }
      if (_merchantStops.contains(stripAccents(word).toLowerCase())) {
        break;
      }
      merchant.add(word);
    }
    return merchant.isEmpty ? null : merchant.join(' ');
  }

  /// Saca los últimos cuatro dígitos de una tarjeta o cuenta.
  String? _last4Of(String raw) {
    final masked = _maskedLast4.firstMatch(raw);
    if (masked != null) {
      return masked.group(1);
    }
    return _spokenLast4.firstMatch(raw)?.group(1);
  }
}
