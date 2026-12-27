import 'package:mi_plata/features/deteccion/domain/internal_transfer.dart';
import 'package:mi_plata/features/deteccion/domain/name_match.dart';
import 'package:mi_plata/features/deteccion/domain/parsed_movement.dart';

/// El resultado de emparejar transferencias entre cuentas propias.
class TransferMatch {
  /// Crea el resultado con los pares y los movimientos que quedaron sueltos.
  const new({required this.transfers, required this.remaining});

  /// Los pares que resultaron ser la misma plata moviéndose entre cuentas
  /// propias.
  final List<InternalTransfer> transfers;

  /// Los movimientos que no se pudieron emparejar.
  final List<ParsedMovement> remaining;
}

/// Empareja transferencias enviadas con recibidas que parecen ser la misma
/// plata moviéndose entre dos cuentas propias.
///
/// Dos notificaciones van juntas cuando el monto es igual, vienen de apps
/// distintas y las separan, como mucho, [maxGap]. Si la contraparte coincide
/// con el nombre del usuario, la confianza del par sube.
class TransferMatcher {
  /// Crea el emparejador con la ventana de tiempo indicada.
  const new({this.maxGap = const Duration(minutes: 10)});

  /// Diferencia máxima de tiempo entre las dos notificaciones.
  final Duration maxGap;

  /// Cuánto sube la confianza cuando la contraparte es el usuario.
  static const double _userBoost = 0.2;

  /// Empareja [movements] y devuelve los pares y los movimientos sueltos.
  ///
  /// [userName] es el nombre del usuario, para subir la confianza cuando la
  /// contraparte (aunque venga enmascarada) coincide con él.
  TransferMatch match(List<ParsedMovement> movements, {String? userName}) {
    final sent = movements
        .where((m) => m.kind == MovementKind.transferenciaEnviada)
        .toList();
    final received = movements
        .where((m) => m.kind == MovementKind.transferenciaRecibida)
        .toList();

    final matched = <String>{};
    final transfers = <InternalTransfer>[];

    for (final out in sent) {
      final candidate = _bestCandidate(out, received, matched);
      if (candidate == null) {
        continue;
      }
      matched
        ..add(out.notificationId)
        ..add(candidate.notificationId);
      transfers.add(_pair(out, candidate, userName));
    }

    final remaining = movements
        .where((m) => !matched.contains(m.notificationId))
        .toList();

    return TransferMatch(transfers: transfers, remaining: remaining);
  }

  ParsedMovement? _bestCandidate(
    ParsedMovement out,
    List<ParsedMovement> received,
    Set<String> matched,
  ) {
    ParsedMovement? best;
    Duration? bestGap;
    for (final into in received) {
      if (matched.contains(into.notificationId)) {
        continue;
      }
      if (into.amount != out.amount) {
        continue;
      }
      if (into.sourceApp == out.sourceApp) {
        continue;
      }
      final gap = into.postedAt.difference(out.postedAt).abs();
      if (gap > maxGap) {
        continue;
      }
      if (bestGap == null || gap < bestGap) {
        best = into;
        bestGap = gap;
      }
    }
    return best;
  }

  InternalTransfer _pair(
    ParsedMovement out,
    ParsedMovement into,
    String? userName,
  ) {
    var from = out;
    var to = into;
    if (_isUser(out.counterparty, userName) ||
        _isUser(into.counterparty, userName)) {
      from = out.copyWith(confidence: _bump(out.confidence));
      to = into.copyWith(confidence: _bump(into.confidence));
    }
    return InternalTransfer(desde: from, hacia: to, monto: out.amount);
  }

  bool _isUser(String? counterparty, String? userName) {
    if (userName == null || userName.trim().isEmpty) {
      return false;
    }
    return nameMatchesCounterparty(userName, counterparty);
  }

  double _bump(double confidence) {
    final boosted = confidence + _userBoost;
    return boosted > 1 ? 1.0 : boosted;
  }
}
