import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/features/cuentas/application/accounts_repository.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/deteccion/domain/parsed_movement.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/supabase_test_support.dart';

void main() {
  late MockSupabaseGateway gateway;
  late SupabaseAccountsRepository repository;

  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  setUp(() {
    gateway = MockSupabaseGateway();
    repository = SupabaseAccountsRepository(gateway);
  });

  group('fetchAccounts', () {
    test('pide solo las cuentas no borradas y las mapea', () async {
      when(
        () => gateway.select(
          'accounts',
          onlyNotDeleted: true,
          orderBy: 'created_at',
          ascending: true,
        ),
      ).thenAnswer(
        (_) async => [
          accountRow(id: 'a1', name: 'Efectivo', kind: 'efectivo'),
          accountRow(id: 'a2', name: 'Ahorros'),
        ],
      );

      final accounts = await repository.fetchAccounts();

      expect(accounts.map((account) => account.name), ['Efectivo', 'Ahorros']);
      expect(accounts.first.kind, AccountKind.efectivo);
      expect(accounts.last.kind, AccountKind.ahorros);
      verify(
        () => gateway.select(
          'accounts',
          onlyNotDeleted: true,
          orderBy: 'created_at',
          ascending: true,
        ),
      ).called(1);
    });

    test(
      'traduce un error de Supabase a un DataException en español',
      () async {
        when(
          () => gateway.select(
            'accounts',
            onlyNotDeleted: true,
            orderBy: 'created_at',
            ascending: true,
          ),
        ).thenThrow(const PostgrestException(message: 'boom'));

        expect(
          repository.fetchAccounts,
          throwsA(
            isA<DataException>().having(
              (error) => error.message,
              'message',
              isNotEmpty,
            ),
          ),
        );
      },
    );
  });

  group('fetchBalances', () {
    test('lee la vista account_balances y la mapea', () async {
      when(
        () => gateway.select(
          'account_balances',
          orderBy: 'name',
          ascending: true,
        ),
      ).thenAnswer(
        (_) async => [accountBalanceRow(accountId: 'a1', balance: 12500)],
      );

      final balances = await repository.fetchBalances();

      expect(balances.single.accountId, 'a1');
      expect(balances.single.balance, 12500);
      verify(
        () => gateway.select(
          'account_balances',
          orderBy: 'name',
          ascending: true,
        ),
      ).called(1);
    });
  });

  group('createAccount', () {
    test('inserta la fila con el tipo y el saldo inicial', () async {
      when(() => gateway.insertSingle('accounts', any())).thenAnswer(
        (_) async => accountRow(id: 'a9', name: 'Nueva', kind: 'efectivo'),
      );

      final account = await repository.createAccount(
        name: 'Nueva',
        kind: AccountKind.efectivo,
        openingBalance: 5000,
      );

      expect(account.id, 'a9');

      final values =
          verify(() => gateway.insertSingle('accounts', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values['name'], 'Nueva');
      expect(values['kind'], 'efectivo');
      expect(values['opening_balance'], 5000);
      expect(values['institution'], isNull);
      expect(values['last4'], isNull);
    });
  });

  group('updateAccount', () {
    test('actualiza por id y devuelve la fila', () async {
      when(() => gateway.updateSingle('accounts', 'a1', any()))
          .thenAnswer((_) async => accountRow(id: 'a1', name: 'Editada'));

      final account = await repository.updateAccount(
        id: 'a1',
        name: 'Editada',
        kind: AccountKind.ahorros,
        openingBalance: 0,
      );

      expect(account.name, 'Editada');

      final values =
          verify(() => gateway.updateSingle('accounts', 'a1', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values['kind'], 'ahorros');
    });
  });

  group('archiveAccount', () {
    test('archiva la cuenta, no la borra', () async {
      when(() => gateway.updateById('accounts', 'a1', any()))
          .thenAnswer((_) async {});

      await repository.archiveAccount('a1');

      final values =
          verify(() => gateway.updateById('accounts', 'a1', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values, {'archived': true});
    });
  });

  group('setNotificationPackage', () {
    test('guarda el paquete de la app en la cuenta', () async {
      when(() => gateway.updateById('accounts', 'a1', any()))
          .thenAnswer((_) async {});

      await repository.setNotificationPackage('a1', 'com.nequi');

      final values =
          verify(() => gateway.updateById('accounts', 'a1', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values, {'notification_package': 'com.nequi'});
    });

    test('con null lo quita', () async {
      when(() => gateway.updateById('accounts', 'a1', any()))
          .thenAnswer((_) async {});

      await repository.setNotificationPackage('a1', null);

      final values =
          verify(() => gateway.updateById('accounts', 'a1', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values, {'notification_package': null});
    });
  });

  group('findAccountForMovement', () {
    test('encuentra la cuenta por el paquete de la notificación', () async {
      when(
        () => gateway.select(
          'accounts',
          onlyNotDeleted: true,
          orderBy: 'created_at',
          ascending: true,
        ),
      ).thenAnswer(
        (_) async => [
          accountRow(id: 'a1', notificationPackage: 'com.nequi'),
          accountRow(id: 'a2', notificationPackage: 'com.nubank'),
        ],
      );

      final account = await repository.findAccountForMovement(
        ParsedMovement(
          kind: MovementKind.compra,
          direction: MovementDirection.gasto,
          amount: 1000,
          sourceApp: 'com.nubank',
          sourceLabel: 'Nubank',
          postedAt: DateTime(2026, 12, 22, 15),
          confidence: 0.5,
          notificationId: 'n-1',
        ),
      );

      expect(account?.id, 'a2');
    });
  });
}
