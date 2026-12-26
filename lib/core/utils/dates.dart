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
