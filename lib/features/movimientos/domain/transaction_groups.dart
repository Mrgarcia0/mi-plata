import 'package:mi_plata/features/movimientos/domain/transaction.dart';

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

/// Un día con sus movimientos, para mostrar la lista agrupada.
class DayGroup {
  const new({
    required this.day,
    required this.label,
    required this.transactions,
  });

  /// El día (solo fecha, en hora local).
  final DateTime day;

  /// Rótulo para mostrar: "Hoy", "Ayer" o la fecha.
  final String label;

  /// Los movimientos de ese día, del más nuevo al más viejo.
  final List<Transaction> transactions;
}

/// Agrupa los movimientos por día, del más reciente al más viejo.
///
/// [now] permite fijar "hoy" en las pruebas.
List<DayGroup> groupTransactionsByDay(
  List<Transaction> transactions, {
  required DateTime now,
}) {
  final localNow = now.toLocal();
  final today = DateTime(localNow.year, localNow.month, localNow.day);
  final yesterday = today.subtract(const Duration(days: 1));

  final buckets = <DateTime, List<Transaction>>{};
  for (final transaction in transactions) {
    final local = transaction.occurredAt.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    buckets.putIfAbsent(day, () => []).add(transaction);
  }

  final days = buckets.keys.toList()..sort((a, b) => b.compareTo(a));

  return [
    for (final day in days)
      DayGroup(
        day: day,
        label: _labelFor(day, today: today, yesterday: yesterday),
        transactions: buckets[day]!
          ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt)),
      ),
  ];
}

String _labelFor(
  DateTime day, {
  required DateTime today,
  required DateTime yesterday,
}) {
  if (day == today) {
    return 'Hoy';
  }
  if (day == yesterday) {
    return 'Ayer';
  }
  final month = _monthNames[day.month - 1];
  if (day.year == today.year) {
    return '${day.day} de $month';
  }
  return '${day.day} de $month de ${day.year}';
}
