/// Typographic minus sign (U+2212) used in front of negative amounts.
const String _minusSign = '\u2212';

/// Thousands separator used by the Colombian peso format.
const String _thousandsSeparator = '.';

/// Colombian peso symbol.
const String _currencySymbol = r'$';

/// Formats a whole amount of Colombian pesos.
///
/// Money is always handled as [int] (never `double`). The result uses a dot as
/// the thousands separator and the minus sign goes before the symbol:
///
/// ```dart
/// formatCop(412000); // $412.000
/// formatCop(-46900); // −$46.900
/// formatCop(0); // $0
/// ```
String formatCop(int amount) {
  final digits = amount.abs().toString();
  final groups = <String>[];
  for (var end = digits.length; end > 0; end -= 3) {
    final start = end - 3 < 0 ? 0 : end - 3;
    groups.add(digits.substring(start, end));
  }
  final grouped = groups.reversed.join(_thousandsSeparator);
  final sign = amount < 0 ? _minusSign : '';
  return '$sign$_currencySymbol$grouped';
}
