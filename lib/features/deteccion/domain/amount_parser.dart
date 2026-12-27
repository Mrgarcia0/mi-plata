/// Cosas que parecen números pero no son montos (máscaras de tarjeta y
/// terminaciones de cuenta). Se borran antes de buscar la plata.
final RegExp _nonAmount = RegExp(
  r'\*\s*\d+|terminad[ao]\s+en\s+\d+',
  caseSensitive: false,
);

/// Un monto con el símbolo o el código de la moneda: `$2.000`, `COP 18.000`,
/// `$ 1.250.000`.
final RegExp _currencyAmount = RegExp(
  r'(?:\$|COP)\s*\d[\d.,]*',
  caseSensitive: false,
);

/// Un monto con separador de miles y, si los trae, centavos: `2.000`,
/// `1.250.000`, `46.900,50`.
final RegExp _groupedAmount = RegExp(r'\b\d{1,3}(?:\.\d{3})+(?:,\d+)?\b');

/// Un número suelto y corto: `50000`. Se limita a seis dígitos para no
/// confundir un número de cuenta ni un celular con un monto.
final RegExp _bareAmount = RegExp(r'\b\d{1,6}\b');

/// Lee el monto, en pesos, que aparece en un texto.
///
/// En Colombia el punto separa los miles y la coma los centavos. Los centavos
/// se ignoran siempre, porque la plata se maneja como pesos enteros:
///
/// ```dart
/// parseAmount(r'Te enviaron $2.000. Entra a tu app.'); // 2000
/// parseAmount(r'$46.900,50'); // 46900
/// parseAmount('COP 18.000'); // 18000
/// parseAmount('50000'); // 50000
/// parseAmount('cuenta 1234567890'); // null
/// parseAmount('*4417'); // null
/// ```
///
/// Devuelve `null` cuando no hay nada que se pueda leer como un monto.
int? parseAmount(String text) {
  final clean = text.replaceAllMapped(_nonAmount, (_) => ' ');
  for (final pattern in [_currencyAmount, _groupedAmount, _bareAmount]) {
    final match = pattern.firstMatch(clean);
    if (match == null) {
      continue;
    }
    final value = _toPesos(match.group(0)!);
    if (value != null) {
      return value;
    }
  }
  return null;
}

/// Convierte un pedazo de texto con dígitos a pesos enteros.
int? _toPesos(String token) {
  var digits = token.replaceAll(RegExp('[^0-9,.]'), '');
  final comma = digits.indexOf(',');
  if (comma != -1) {
    digits = digits.substring(0, comma);
  }
  digits = digits.replaceAll('.', '');
  if (digits.isEmpty) {
    return null;
  }
  return int.tryParse(digits);
}
