/// Estado de la sesión del usuario.
enum AuthStatus {
  /// Todavía no se sabe si hay sesión (arranque).
  unknown,

  /// No hay sesión: hay que entrar.
  signedOut,

  /// Hay una sesión activa.
  signedIn,
}

/// Fotografía del estado de la sesión.
class AuthSessionState {
  const new({required this.status, this.email, this.userId});

  /// Sin sesión (o todavía sin resolver).
  const new unknown() : this(status: AuthStatus.unknown);

  /// No hay sesión.
  const new signedOut() : this(status: AuthStatus.signedOut);

  /// Hay sesión con el correo y el id dados.
  const new signedIn({required String email, required String userId})
    : this(status: AuthStatus.signedIn, email: email, userId: userId);

  /// Estado actual.
  final AuthStatus status;

  /// Correo de la cuenta, cuando hay sesión.
  final String? email;

  /// Id de la cuenta (`auth.users.id`), cuando hay sesión.
  final String? userId;

  /// Si hay una sesión activa.
  bool get isSignedIn => status == AuthStatus.signedIn;
}
