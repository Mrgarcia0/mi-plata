import 'package:mi_plata/core/utils/dates.dart';

/// Cuánto queda disponible por día hasta el final del mes.
///
/// Reparte [available] (lo que queda de plata) entre los días que faltan del
/// mes contando hoy, es decir incluyendo el último día. Si ya no queda nada o
/// el mes se acabó, devuelve 0.
///
/// ```dart
/// // El 1 de enero (mes de 31 días) queda un día de 31.
/// dailyBudget(31000, now: DateTime(2025, 1, 1)); // 1000
/// ```
int dailyBudget(int available, {required DateTime now}) {
  final daysLeft = lastDayOfMonth(now).day - now.day + 1;
  if (daysLeft <= 0 || available <= 0) {
    return 0;
  }
  return available ~/ daysLeft;
}
