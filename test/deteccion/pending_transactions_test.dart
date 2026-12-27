import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:mi_plata/features/movimientos/domain/pending_item.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';
import 'package:mocktail/mocktail.dart';

import '../support/deteccion_test_support.dart';

Transaction tx({
  required String id,
  String? transferGroupId,
  TransactionStatus status = TransactionStatus.pendiente,
  MovementDirection direction = MovementDirection.gasto,
  int amount = 1000,
  DateTime? occurredAt,
}) => Transaction(
  id: id,
  userId: 'u-1',
  accountId: 'acc-1',
  amount: amount,
  direction: direction,
  occurredAt: occurredAt ?? DateTime(2026, 12, 22, 15),
  status: status,
  transferGroupId: transferGroupId,
);

void main() {
  late MockTransactionsRepository repository;
  late MockAccountsRepository accountsRepository;

  setUpAll(() {
    registerFallbackValue(MovementDirection.gasto);
  });

  setUp(() {
    repository = MockTransactionsRepository();
    accountsRepository = MockAccountsRepository();
    // Por defecto no hay pendientes; cada prueba ajusta lo que necesita.
    when(() => repository.fetchPendingTransactions())
        .thenAnswer((_) async => []);
  });

  ProviderContainer buildContainer() {
    final container = ProviderContainer(
      overrides: [
        transactionsRepositoryProvider.overrideWithValue(repository),
        accountsRepositoryProvider.overrideWithValue(accountsRepository),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('pendingTransactionsProvider', () {
    test('trae las pendientes agrupadas por transferencia', () async {
      when(() => repository.fetchPendingTransactions()).thenAnswer(
        (_) async => [
          tx(id: 'loose-viejo', occurredAt: DateTime(2026, 12, 22, 15)),
          tx(id: 'loose-nuevo', occurredAt: DateTime(2026, 12, 22, 16)),
          tx(
            id: 'transfer-gasto',
            transferGroupId: 'g1',
            occurredAt: DateTime(2026, 12, 22, 17),
          ),
          tx(
            id: 'transfer-ingreso',
            transferGroupId: 'g1',
            direction: MovementDirection.ingreso,
            occurredAt: DateTime(2026, 12, 22, 17, 1),
          ),
        ],
      );
      final container = buildContainer();

      final pending = await container.read(pendingTransactionsProvider.future);

      expect(pending, hasLength(3));
      expect(pending.first.isTransfer, isTrue);
      expect(pending.first.transferGroupId, 'g1');
      expect(pending.first.transactions, hasLength(2));
      expect(pending.first.movement.id, 'transfer-gasto');
      expect(pending[1].movement.id, 'loose-nuevo');
      expect(pending[2].movement.id, 'loose-viejo');
    });

    test(
      'consulta los pendientes directamente, sin la lista completa',
      () async {
        final container = buildContainer();
        await container.read(pendingTransactionsProvider.future);

        verify(() => repository.fetchPendingTransactions()).called(1);
        verifyNever(() => repository.fetchTransactions());
      },
    );
  });

  group('groupPending', () {
    test('junta las patas de una transferencia y ordena por más reciente', () {
      final items = groupPending([
        tx(id: 'a', occurredAt: DateTime(2026, 12, 22, 10)),
        tx(
          id: 'g-gasto',
          transferGroupId: 'g1',
          occurredAt: DateTime(2026, 12, 22, 12),
        ),
        tx(
          id: 'g-ingreso',
          transferGroupId: 'g1',
          direction: MovementDirection.ingreso,
          occurredAt: DateTime(2026, 12, 22, 12, 1),
        ),
      ]);

      expect(items, hasLength(2));
      expect(items.first.isTransfer, isTrue);
      expect(items.last.movement.id, 'a');
    });
  });

  group('confirmar', () {
    test('un movimiento suelto pasa a confirmado con su categoría', () async {
      when(() => repository.fetchTransactions()).thenAnswer((_) async => []);
      when(
        () => repository.confirmDetectedTransaction(
          id: any(named: 'id'),
          categoryId: any(named: 'categoryId'),
          accountId: any(named: 'accountId'),
        ),
      ).thenAnswer((_) async {});
      final container = buildContainer();
      await container.read(transactionsProvider.future);

      await container
          .read(transactionsProvider.notifier)
          .confirmPending(id: 't1', categoryId: 'c1');

      verify(
        () => repository.confirmDetectedTransaction(
          id: 't1',
          categoryId: 'c1',
          accountId: any(named: 'accountId'),
        ),
      ).called(1);
    });

    test('una transferencia confirma las dos patas a la vez', () async {
      when(() => repository.fetchTransactions()).thenAnswer((_) async => []);
      when(
        () => repository.confirmTransferGroup(
          groupId: any(named: 'groupId'),
          categoryId: any(named: 'categoryId'),
        ),
      ).thenAnswer((_) async {});
      final container = buildContainer();
      await container.read(transactionsProvider.future);

      await container
          .read(transactionsProvider.notifier)
          .confirmPending(groupId: 'g1', categoryId: 'c1');

      verify(
        () => repository.confirmTransferGroup(groupId: 'g1', categoryId: 'c1'),
      ).called(1);
    });

    test('refresca los saldos', () async {
      when(() => repository.fetchTransactions()).thenAnswer((_) async => []);
      when(() => repository.discardDetectedTransaction(any()))
          .thenAnswer((_) async {});
      when(() => accountsRepository.fetchBalances())
          .thenAnswer((_) async => []);
      final container = buildContainer();
      await container.read(transactionsProvider.future);
      await container.read(accountBalancesProvider.future);

      await container
          .read(transactionsProvider.notifier)
          .discardPending(id: 't1');
      await container.read(accountBalancesProvider.future);

      verify(() => accountsRepository.fetchBalances()).called(2);
    });
  });

  group('descartar', () {
    test('un movimiento suelto pasa a descartado', () async {
      when(() => repository.fetchTransactions()).thenAnswer((_) async => []);
      when(() => repository.discardDetectedTransaction(any()))
          .thenAnswer((_) async {});
      final container = buildContainer();
      await container.read(transactionsProvider.future);

      await container
          .read(transactionsProvider.notifier)
          .discardPending(id: 't1');

      verify(() => repository.discardDetectedTransaction('t1')).called(1);
    });

    test('una transferencia descarta las dos patas a la vez', () async {
      when(() => repository.fetchTransactions()).thenAnswer((_) async => []);
      when(() => repository.discardTransferGroup(any()))
          .thenAnswer((_) async {});
      final container = buildContainer();
      await container.read(transactionsProvider.future);

      await container
          .read(transactionsProvider.notifier)
          .discardPending(groupId: 'g1');

      verify(() => repository.discardTransferGroup('g1')).called(1);
    });
  });
}
