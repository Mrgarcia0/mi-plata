import 'dart:async';

import 'package:mi_plata/features/auth/application/auth_repository.dart';
import 'package:mi_plata/features/auth/domain/auth_session_state.dart';
import 'package:mocktail/mocktail.dart';

/// Doble de prueba de [AuthRepository] construido con `mocktail`.
class MockAuthRepository extends Mock implements AuthRepository;

/// Repositorio simulado: nada de esto llama a Supabase de verdad.
///
/// Arranca en [initial] y permite emitir cambios de sesión con [emit], como lo
/// haría `onAuthStateChange`.
class FakeAuthRepository {
  new({required this.initial});

  /// Estado con el que arranca la sesión.
  final AuthSessionState initial;

  final _controller = StreamController<AuthSessionState>.broadcast();

  /// Mock listo para pasar a los overrides de `ProviderScope`.
  late final MockAuthRepository repository = _build();

  MockAuthRepository _build() {
    final mock = MockAuthRepository();
    when(() => mock.currentState).thenReturn(initial);
    when(() => mock.onAuthStateChange).thenAnswer((_) => _controller.stream);
    return mock;
  }

  /// Emite un cambio de sesión.
  void emit(AuthSessionState state) => _controller.add(state);

  /// Libera el stream.
  void dispose() => _controller.close();
}
