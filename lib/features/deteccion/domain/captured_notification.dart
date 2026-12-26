import 'package:freezed_annotation/freezed_annotation.dart';

part 'captured_notification.freezed.dart';

/// Una notificación capturada de una app que el usuario eligió.
///
/// En esta fase todavía no se interpretan montos ni se crean movimientos: solo
/// se guarda el texto para recolectar ejemplos reales. Los campos `title`,
/// `text` y `bigText` pueden venir nulos según cómo arme la notificación la
/// app de origen.
@freezed
abstract class CapturedNotification with _$CapturedNotification {
  const factory({
    required String id,
    required String packageName,
    required String appLabel,
    required DateTime capturedAt,
    String? title,
    String? text,
    String? bigText,
  }) = _CapturedNotification;

  /// Arma una entrada con el mapa que manda el lado nativo.
  factory fromMap(Map<Object?, Object?> map) => CapturedNotification(
    id: map['id']! as String,
    packageName: map['packageName']! as String,
    appLabel: map['appLabel']! as String,
    title: map['title'] as String?,
    text: map['text'] as String?,
    bigText: map['bigText'] as String?,
    capturedAt: DateTime.fromMillisecondsSinceEpoch(
      (map['postTime'] as int?) ?? 0,
    ),
  );
}

/// Texto completo de la notificación.
extension CapturedNotificationText on CapturedNotification {
  /// El texto tal como se muestra: el `bigText` si la app lo mandó (suele ser
  /// el más completo) y, si no, el `text`.
  String get fullText {
    final big = bigText;
    if (big != null && big.trim().isNotEmpty) {
      return big;
    }
    return text ?? '';
  }
}
