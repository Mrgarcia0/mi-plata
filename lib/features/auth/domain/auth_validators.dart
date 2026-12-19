/// Validaciones del correo y del código que escribe el usuario.
///
/// Son funciones puras para poder probarlas sin levantar la app ni tocar
/// Supabase. Devuelven el mensaje de error en español, o `null` si el dato
/// sirve.
abstract final class AuthValidators {
  static final RegExp _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static final RegExp _code = RegExp(r'^\d{6}$');

  /// Valida el correo.
  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Escribe tu correo.';
    }
    if (!_email.hasMatch(email)) {
      return 'Ese correo no se ve bien. Revísalo.';
    }
    return null;
  }

  /// Valida el código de 6 dígitos.
  static String? code(String? value) {
    final code = value?.trim() ?? '';
    if (code.isEmpty) {
      return 'Escribe el código de 6 dígitos.';
    }
    if (!_code.hasMatch(code)) {
      return 'El código son 6 dígitos.';
    }
    return null;
  }
}
