import 'package:supabase_flutter/supabase_flutter.dart';

/// Traduce los errores de autenticación a mensajes claros en español.
abstract final class AuthMessages {
  /// Mensaje para mostrarle al usuario cuando algo falla al entrar.
  static String describe(Object error) {
    if (error is AuthRetryableFetchException) {
      return 'No hay conexión. Revisa tu internet e inténtalo de nuevo.';
    }
    if (error is AuthException) {
      switch (error.code) {
        case 'otp_expired':
        case 'otp_disabled':
          return 'Ese código venció o no es válido. Pide uno nuevo.';
        case 'over_request_rate_limit':
        case 'over_email_send_rate_limit':
        case 'over_sms_send_rate_limit':
          return 'Demasiados intentos. Espera un momento y vuelve a probar.';
        case 'validation_failed':
          return 'Ese correo no es válido. Revísalo.';
        case 'email_provider_disabled':
          return 'El ingreso por correo está desactivado.';
        case 'email_not_confirmed':
          return 'Todavía no has confirmado tu correo.';
      }
      return 'No pudimos completar la operación. Inténtalo otra vez.';
    }
    return 'Algo salió mal. Inténtalo otra vez.';
  }
}
