/// Nombres de los meses en español (1 = enero).
const List<String> _monthNames = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

/// Fecha larga en español: "17 de mayo de 2025".
String formatLongDateEs(DateTime date) {
  final month = _monthNames[date.month - 1];
  return '${date.day} de $month de ${date.year}';
}

/// Hora en formato de 24 horas: "08:05".
String formatTimeHm(DateTime date) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

/// Rótulo del día: "Hoy", "Ayer" o la fecha larga.
String formatDayLabelEs(DateTime date, {required DateTime now}) {
  final localNow = now.toLocal();
  final today = DateTime(localNow.year, localNow.month, localNow.day);
  final day = DateTime(date.year, date.month, date.day);
  if (day == today) {
    return 'Hoy';
  }
  if (day == today.subtract(const Duration(days: 1))) {
    return 'Ayer';
  }
  return formatLongDateEs(date);
}

/// El último día del mes al que pertenece [date].
///
/// Sirve para los meses de 28, 30 y 31 días: dejar el día 0 del mes siguiente
/// es, justamente, el último día de este mes.
DateTime lastDayOfMonth(DateTime date) =>
    DateTime(date.year, date.month + 1, 0);

/// Rótulo del último día del mes de [date], como "31 de diciembre".
String formatMonthEndLabelEs(DateTime date) {
  final last = lastDayOfMonth(date);
  return '${last.day} de ${_monthNames[last.month - 1]}';
}
