import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mi_plata/features/auth/application/auth_repository.dart';
import 'package:mi_plata/features/auth/domain/auth_session_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Repositorio de autenticación. En las pruebas se sobreescribe con uno falso.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(Supabase.instance.client.auth),
);

/// Estado de la sesión, escuchando `onAuthStateChange` de Supabase.
class SessionController extends Notifier<AuthSessionState> {
  @override
  AuthSessionState build() {
    final repository = ref.watch(authRepositoryProvider);
    final subscription = repository.onAuthStateChange.listen((state) {
      this.state = state;
    });
    ref.onDispose(subscription.cancel);
    return repository.currentState;
  }
}

/// Estado actual de la sesión.
final sessionProvider = NotifierProvider<SessionController, AuthSessionState>(
  SessionController.new,
);
