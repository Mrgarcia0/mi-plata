import 'package:mi_plata/features/auth/domain/auth_session_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Acceso a la autenticación.
///
/// Se abstrae para poder simular la sesión en las pruebas sin llamar a
/// Supabase de verdad.
abstract interface class AuthRepository {
  /// Estado de la sesión en este momento.
  AuthSessionState get currentState;

  /// Emite un nuevo estado cada vez que cambia la sesión.
  Stream<AuthSessionState> get onAuthStateChange;

  /// Envía el código de 6 dígitos al correo.
  Future<void> sendCode(String email);

  /// Verifica el código de 6 dígitos.
  Future<void> verifyCode({required String email, required String code});

  /// Cierra la sesión.
  Future<void> signOut();
}

/// Implementación real sobre Supabase Auth.
class SupabaseAuthRepository implements AuthRepository {
  new(this._auth);

  final GoTrueClient _auth;

  @override
  AuthSessionState get currentState => _toState(_auth.currentSession);

  @override
  Stream<AuthSessionState> get onAuthStateChange =>
      _auth.onAuthStateChange.map((state) => _toState(state.session));

  @override
  Future<void> sendCode(String email) =>
      _auth.signInWithOtp(email: email, shouldCreateUser: true);

  @override
  Future<void> verifyCode({required String email, required String code}) =>
      _auth.verifyOTP(type: OtpType.email, email: email, token: code);

  @override
  Future<void> signOut() => _auth.signOut();

  AuthSessionState _toState(Session? session) {
    final user = session?.user;
    if (user == null) {
      return const AuthSessionState.signedOut();
    }
    return AuthSessionState.signedIn(email: user.email ?? '', userId: user.id);
  }
}
