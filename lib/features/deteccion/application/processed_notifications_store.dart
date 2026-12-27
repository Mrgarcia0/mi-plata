import 'package:shared_preferences/shared_preferences.dart';

/// Guarda en el teléfono los ids de las notificaciones ya procesadas.
///
/// Así, al volver a leer lo capturado no se vuelve a procesar lo mismo. Se
/// guardan como mucho [maxIds], las más recientes primero.
class ProcessedNotificationsStore {
  /// Crea el almacén sobre las preferencias del teléfono.
  new(this._preferences);

  final SharedPreferences _preferences;

  /// Cuántos ids se conservan, los más recientes.
  static const int maxIds = 1000;

  static const String _key = 'deteccion_procesadas';

  /// Los ids ya procesados.
  Set<String> read() =>
      (_preferences.getStringList(_key) ?? const <String>[]).toSet();

  /// Marca [ids] como procesados, dejando los más recientes primero.
  Future<void> addAll(Iterable<String> ids) async {
    final existing = _preferences.getStringList(_key) ?? const <String>[];
    final seen = <String>{};
    final merged = <String>[];
    for (final id in [...ids, ...existing]) {
      if (seen.add(id)) {
        merged.add(id);
      }
      if (merged.length >= maxIds) {
        break;
      }
    }
    await _preferences.setStringList(_key, merged);
  }
}
