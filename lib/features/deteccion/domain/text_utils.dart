/// Quita las tildes (y la diéresis de la u) para comparar texto sin depender
/// de los acentos. La `ñ` se trata como `n`.
String stripAccents(String value) {
  const accented = 'áéíóúüÁÉÍÓÚÜñÑ';
  const plain = 'aeiouuAEIOUUnN';
  final buffer = StringBuffer();
  for (final rune in value.runes) {
    final char = String.fromCharCode(rune);
    final index = accented.indexOf(char);
    buffer.write(index == -1 ? char : plain[index]);
  }
  return buffer.toString();
}
