import 'dart:convert';

import 'package:mi_plata/features/deteccion/domain/parsed_movement.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Guarda en el teléfono los movimientos que todavía no tienen cuenta.
///
/// Cuando una app no tiene ninguna cuenta asignada, sus movimientos no se
/// suben: se quedan aquí, esperando a que la persona le asigne la cuenta. En
/// la próxima pasada el procesador los vuelve a intentar.
class PendingMovementsStore {
  /// Crea el almacén sobre las preferencias del teléfono.
  new(this._preferences);

  final SharedPreferences _preferences;

  static const String _key = 'deteccion_esperando_cuenta';

  /// Los movimientos que están esperando cuenta.
  List<ParsedMovement> read() {
    final raw = _preferences.getStringList(_key) ?? const <String>[];
    return [
      for (final item in raw)
        ParsedMovement.fromJson(jsonDecode(item) as Map<String, dynamic>),
    ];
  }

  /// Reemplaza la lista de movimientos que esperan cuenta.
  Future<void> write(List<ParsedMovement> movements) async {
    await _preferences.setStringList(_key, [
      for (final movement in movements) jsonEncode(movement.toJson()),
    ]);
  }
}
