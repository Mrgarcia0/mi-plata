import 'package:supabase_flutter/supabase_flutter.dart';

/// Error de la capa de datos con un mensaje ya listo para mostrar en español.
class DataException implements Exception {
  const new(this.message, {this.cause});

  /// Mensaje claro para el usuario.
  final String message;

  /// Error original (para la bitácora de desarrollo).
  final Object? cause;

  @override
  String toString() => 'DataException($message, cause: $cause)';
}

/// El mensaje listo para mostrar, a partir de cualquier error.
///
/// Sirve para los errores que ya vienen listos (como los que lanzan los
/// repositorios) y para cualquier otro que se escape.
String messageForError(Object error) {
  if (error is DataException) {
    return error.message;
  }
  return 'Algo salió mal. Inténtalo otra vez.';
}

/// Traduce cualquier error de red o de Supabase a un [DataException] en
/// español.
DataException describeDataError(Object error) {
  if (error is PostgrestException) {
    return DataException(_fromPostgrest(error), cause: error);
  }
  if (error is AuthRetryableFetchException) {
    return DataException(
      'No hay conexión. Revisa tu internet e inténtalo de nuevo.',
      cause: error,
    );
  }
  if (error is DataException) {
    return error;
  }
  return DataException('Algo salió mal. Inténtalo otra vez.', cause: error);
}

String _fromPostgrest(PostgrestException error) {
  return switch (error.code) {
    '23505' => 'Ese registro ya existe.',
    '23503' => 'No se encontró la cuenta o la categoría.',
    '23514' => 'Los datos no son válidos. Revísalos.',
    '42501' => 'No tienes permiso para hacer eso.',
    _ => 'No pudimos guardar los cambios. Inténtalo otra vez.',
  };
}
