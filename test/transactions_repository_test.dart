import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/features/movimientos/application/transactions_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/supabase_test_support.dart';

void main() {
  late MockSupabaseGateway gateway;
  late SupabaseTransactionsRepository repository;

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
    registerFallbackValue(<Map<String, dynamic>>[]);
  });

  setUp(() {
    gateway = MockSupabaseGateway();
    repository = SupabaseTransactionsRepository(gateway);
  });

  group('fetchTransactions', () {
    test('pide solo los no borrados y los mapea', () async {
      when(
        () => gateway.select(
          'transactions',
          onlyNotDeleted: true,
          orderBy: 'occurred_at',
        ),
      ).thenAnswer((_) async => [transactionRow(id: 't1', amount: 3000)]);

      final transactions = await repository.fetchTransactions();

      expect(transactions.single.id, 't1');
      expect(transactions.single.amount, 3000);
      expect(transactions.single.direction, MovementDirection.gasto);
      verify(
        () => gateway.select(
          'transactions',
          onlyNotDeleted: true,
          orderBy: 'occurred_at',
        ),
      ).called(1);
    });

    test('respeta el límite cuando se pide', () async {
      when(
        () => gateway.select(
          'transactions',
          onlyNotDeleted: true,
          orderBy: 'occurred_at',
          limit: 5,
        ),
      ).thenAnswer((_) async => []);

      await repository.fetchTransactions(limit: 5);

      verify(
        () => gateway.select(
          'transactions',
          onlyNotDeleted: true,
          orderBy: 'occurred_at',
          limit: 5,
        ),
      ).called(1);
    });

    test(
      'traduce un error de Supabase a un DataException en español',
      () async {
        when(
          () => gateway.select(
            'transactions',
            onlyNotDeleted: true,
            orderBy: 'occurred_at',
          ),
        ).thenThrow(const PostgrestException(message: 'boom'));

        expect(repository.fetchTransactions, throwsA(isA<DataException>()));
      },
    );
  });

  group('createTransaction', () {
    test('guarda como manual y confirmado, con la fecha en UTC', () async {
      when(() => gateway.insertSingle('transactions', any()))
          .thenAnswer((_) async => transactionRow(id: 't1'));
      final occurredAt = DateTime.utc(2026, 12, 22, 15, 30);

      await repository.createTransaction(
        accountId: 'a1',
        amount: 8000,
        direction: MovementDirection.gasto,
        occurredAt: occurredAt,
        categoryId: 'c1',
        note: 'Almuerzo',
      );

      final values =
          verify(() => gateway.insertSingle('transactions', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values['account_id'], 'a1');
      expect(values['category_id'], 'c1');
      expect(values['amount'], 8000);
      expect(values['direction'], 'gasto');
      expect(values['occurred_at'], occurredAt.toIso8601String());
      expect(values['note'], 'Almuerzo');
      expect(values['source'], 'manual');
      expect(values['status'], 'confirmado');
    });

    test('un ingreso guarda la dirección correcta', () async {
      when(
        () => gateway.insertSingle('transactions', any()),
      ).thenAnswer((_) async => transactionRow(id: 't2', direction: 'ingreso'));

      await repository.createTransaction(
        accountId: 'a1',
        amount: 8000,
        direction: MovementDirection.ingreso,
        occurredAt: DateTime.utc(2026, 12, 22),
      );

      final values =
          verify(() => gateway.insertSingle('transactions', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values['direction'], 'ingreso');
    });
  });

  group('updateTransaction', () {
    test('actualiza por id sin tocar source ni status', () async {
      when(() => gateway.updateSingle('transactions', 't1', any()))
          .thenAnswer((_) async => transactionRow(id: 't1'));

      await repository.updateTransaction(
        id: 't1',
        accountId: 'a1',
        amount: 9000,
        direction: MovementDirection.gasto,
        occurredAt: DateTime.utc(2026, 12, 22),
      );

      final values =
          verify(() => gateway.updateSingle('transactions', 't1', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values['amount'], 9000);
      expect(values.containsKey('source'), isFalse);
      expect(values.containsKey('status'), isFalse);
    });
  });

  group('deleteTransaction', () {
    test('hace borrado suave: guarda deleted_at, nunca borra', () async {
      when(() => gateway.updateById('transactions', 't1', any()))
          .thenAnswer((_) async {});

      await repository.deleteTransaction('t1');

      final values =
          verify(() => gateway.updateById('transactions', 't1', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values.keys, contains('deleted_at'));
      expect(values['deleted_at'], isA<String>());
    });
  });

  group('restoreTransaction', () {
    test('vuelve a dejar deleted_at en null', () async {
      when(() => gateway.updateById('transactions', 't1', any()))
          .thenAnswer((_) async {});

      await repository.restoreTransaction('t1');

      final values =
          verify(() => gateway.updateById('transactions', 't1', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values, {'deleted_at': null});
    });
  });

  group('upsertDetectedTransaction', () {
    test('hace upsert ignorando duplicados y sin títulos ni textos', () async {
      when(
        () => gateway.upsert(
          'transactions',
          any(),
          onConflict: 'user_id,external_ref',
          ignoreDuplicates: true,
        ),
      ).thenAnswer((_) async {});
      final occurredAt = DateTime.utc(2026, 12, 22, 15, 6);

      await repository.upsertDetectedTransaction(
        accountId: 'a1',
        amount: 2000,
        direction: MovementDirection.gasto,
        occurredAt: occurredAt,
        externalRef: 'nequi-enviada',
        merchant: 'Tienda',
        cardLast4: '1234',
        transferGroupId: 'grp-1',
      );

      final rows =
          verify(
                () => gateway.upsert(
                  'transactions',
                  captureAny(),
                  onConflict: 'user_id,external_ref',
                  ignoreDuplicates: true,
                ),
              ).captured.single
              as List<Map<String, dynamic>>;
      final row = rows.single;
      expect(row['account_id'], 'a1');
      expect(row['amount'], 2000);
      expect(row['direction'], 'gasto');
      expect(row['occurred_at'], occurredAt.toIso8601String());
      expect(row['merchant'], 'Tienda');
      expect(row['source'], 'notificacion');
      expect(row['status'], 'pendiente');
      expect(row['external_ref'], 'nequi-enviada');
      expect(row['card_last4'], '1234');
      expect(row['transfer_group_id'], 'grp-1');
      // Privacidad: nunca van el texto ni el título de la notificación.
      expect(row.keys, isNot(contains('note')));
      expect(row.keys, isNot(contains('title')));
      expect(row.keys, isNot(contains('text')));
    });
  });

  group('confirmDetectedTransaction', () {
    test('pasa a confirmado con la categoría y la cuenta que vengan', () async {
      when(() => gateway.updateById('transactions', 't1', any()))
          .thenAnswer((_) async {});

      await repository.confirmDetectedTransaction(
        id: 't1',
        categoryId: 'c1',
        accountId: 'a2',
      );

      final values =
          verify(() => gateway.updateById('transactions', 't1', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values, {
        'status': 'confirmado',
        'category_id': 'c1',
        'account_id': 'a2',
      });
    });

    test('sin categoría ni cuenta solo cambia el estado', () async {
      when(() => gateway.updateById('transactions', 't1', any()))
          .thenAnswer((_) async {});

      await repository.confirmDetectedTransaction(id: 't1');

      final values =
          verify(() => gateway.updateById('transactions', 't1', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values, {'status': 'confirmado'});
    });
  });

  group('discardDetectedTransaction', () {
    test('pasa a descartado', () async {
      when(() => gateway.updateById('transactions', 't1', any()))
          .thenAnswer((_) async {});

      await repository.discardDetectedTransaction('t1');

      final values =
          verify(() => gateway.updateById('transactions', 't1', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values, {'status': 'descartado'});
    });
  });

  group('confirmTransferGroup', () {
    test('confirma las dos patas del grupo', () async {
      when(
        () => gateway.updateWhere(
          'transactions',
          'transfer_group_id',
          'g1',
          any(),
        ),
      ).thenAnswer((_) async {});

      await repository.confirmTransferGroup(groupId: 'g1', categoryId: 'c1');

      final values =
          verify(
                () => gateway.updateWhere(
                  'transactions',
                  'transfer_group_id',
                  'g1',
                  captureAny(),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(values, {'status': 'confirmado', 'category_id': 'c1'});
    });
  });

  group('discardTransferGroup', () {
    test('descarta las dos patas del grupo', () async {
      when(
        () => gateway.updateWhere(
          'transactions',
          'transfer_group_id',
          'g1',
          any(),
        ),
      ).thenAnswer((_) async {});

      await repository.discardTransferGroup('g1');

      final values =
          verify(
                () => gateway.updateWhere(
                  'transactions',
                  'transfer_group_id',
                  'g1',
                  captureAny(),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(values, {'status': 'descartado'});
    });
  });
}
