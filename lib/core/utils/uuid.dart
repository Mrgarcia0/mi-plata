import 'dart:math';

/// Genera identificadores aleatorios.
final Random _random = Random.secure();

/// Devuelve un UUID v4 nuevo (36 caracteres, en minúsculas).
///
/// Se usa para el `transfer_group_id` que une las dos patas de una
/// transferencia entre cuentas propias.
String newUuidV4() {
  final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
  // Marca la versión (4) y la variante (RFC 4122).
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
