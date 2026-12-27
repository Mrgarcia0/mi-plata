import 'package:mi_plata/features/deteccion/domain/text_utils.dart';

/// Si el nombre de la contraparte corresponde al nombre del usuario.
///
/// El nombre puede venir completo ("JUAN PEREZ GOMEZ") o enmascarado por el
/// banco ("JUA*** PER*** GOM***"). Se comparan, parte por parte, las letras
/// visibles: cada trozo visible debe ser el comienzo de la parte del nombre.
/// Si algo viene totalmente enmascarado o el número de partes no cuadra, no se
/// puede confirmar y devuelve `false`.
bool nameMatchesCounterparty(String userName, String? counterparty) {
  if (counterparty == null) {
    return false;
  }
  final nameParts = _parts(userName);
  final otherParts = _parts(counterparty);
  if (nameParts.isEmpty || nameParts.length != otherParts.length) {
    return false;
  }
  for (var i = 0; i < nameParts.length; i++) {
    if (!_visibleStartsWith(otherParts[i], nameParts[i])) {
      return false;
    }
  }
  return true;
}

List<String> _parts(String value) =>
    stripAccents(value.toUpperCase())
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

bool _visibleStartsWith(String masked, String full) {
  final visible = masked.split('*').first;
  if (visible.isEmpty) {
    return false;
  }
  return full.startsWith(visible);
}
