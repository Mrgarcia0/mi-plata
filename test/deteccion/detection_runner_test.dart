import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/features/auth/application/auth_providers.dart';
import 'package:mi_plata/features/auth/domain/auth_session_state.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/deteccion/application/detection_processor.dart';
import 'package:mi_plata/features/deteccion/application/detection_providers.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../support/auth_test_support.dart';
import '../support/deteccion_test_support.dart';

class _MockDetectionProcessor extends Mock implements DetectionProcessor;

void main() {
  late MockTransactionsRepository transactionsRepository;
  late MockAccountsRepository accountsRepository;
  late _MockDetectionProcessor processor;

  setUp(() {
    transactionsRepository = MockTransactionsRepository();
    accountsRepository = MockAccountsRepository();
    processor = _MockDetectionProcessor();
    when(() => transactionsRepository.fetchTransactions())
        .thenAnswer((_) async => []);
    when(() => transactionsRepository.fetchPendingTransactions())
        .thenAnswer((_) async => []);
    when(() => accountsRepository.fetchBalances()).thenAnswer((_) async => []);
  });

  test(
    'al crear movimientos refresca pendientes, movimientos y saldos',
    () async {
      final auth = FakeAuthRepository(
        initial: const AuthSessionState.signedIn(email: 'a@b.c', userId: 'u-1'),
      );
      addTearDown(auth.dispose);

      // La pasada queda esperando a que se le abra la compuerta, para poder
      // observar con calma la invalidación que hace al terminar.
      final gate = Completer<DetectionSummary>();
      when(processor.run).thenAnswer((_) => gate.future);

      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth.repository),
          detectionProcessorProvider.overrideWithValue(processor),
          transactionsRepositoryProvider.overrideWithValue(
            transactionsRepository,
          ),
          accountsRepositoryProvider.overrideWithValue(accountsRepository),
        ],
      );
      addTearDown(container.dispose);

      // Los tres proveedores se construyen una primera vez.
      container
        ..listen(pendingTransactionsProvider, (_, _) {})
        ..listen(transactionsProvider, (_, _) {})
        ..listen(accountBalancesProvider, (_, _) {});
      await container.read(pendingTransactionsProvider.future);
      await container.read(transactionsProvider.future);
      await container.read(accountBalancesProvider.future);

      // Al leerlo, el runner arranca una pasada (hay sesión).
      container.listen(detectionRunnerProvider, (_, _) {});

      // Termina la pasada: el runner debe invalidar los tres.
      gate.complete(
        const DetectionSummary(
          created: 1,
          transfers: 0,
          pendingAccount: 0,
          ignored: 0,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      // Los tres se vuelven a construir (una segunda consulta a cada uno).
      await container.read(pendingTransactionsProvider.future);
      await container.read(transactionsProvider.future);
      await container.read(accountBalancesProvider.future);

      verify(() => transactionsRepository.fetchPendingTransactions()).called(2);
      verify(() => transactionsRepository.fetchTransactions()).called(2);
      verify(() => accountsRepository.fetchBalances()).called(2);
    },
  );
}
