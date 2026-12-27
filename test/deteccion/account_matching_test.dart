import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/cuentas/domain/account_matching.dart';
import 'package:mi_plata/features/deteccion/domain/parsed_movement.dart';

void main() {
  ParsedMovement movement({required String sourceApp, String? last4}) =>
      ParsedMovement(
        kind: MovementKind.compra,
        direction: MovementDirection.gasto,
        amount: 1000,
        sourceApp: sourceApp,
        sourceLabel: 'App',
        postedAt: DateTime(2026, 12, 22, 15),
        confidence: 0.5,
        notificationId: 'n-1',
        last4: last4,
      );

  Account account({
    required String id,
    String? notificationPackage,
    String? last4,
    bool archived = false,
  }) => Account(
    id: id,
    userId: 'u-1',
    name: id,
    kind: AccountKind.ahorros,
    notificationPackage: notificationPackage,
    last4: last4,
    archived: archived,
  );

  test('encuentra la única cuenta con ese paquete', () {
    final accounts = [
      account(id: 'a1', notificationPackage: 'com.nequi'),
      account(id: 'a2', notificationPackage: 'com.nubank'),
    ];

    final found = accountForMovement(
      accounts,
      movement(sourceApp: 'com.nequi'),
    );

    expect(found?.id, 'a1');
  });

  test('con varias cuentas del mismo paquete desempata por el last4', () {
    final accounts = [
      account(id: 'a1', notificationPackage: 'com.nequi', last4: '1111'),
      account(id: 'a2', notificationPackage: 'com.nequi', last4: '2222'),
    ];

    final found = accountForMovement(
      accounts,
      movement(sourceApp: 'com.nequi', last4: '2222'),
    );

    expect(found?.id, 'a2');
  });

  test('sin last4 y con varias cuentas no elige ninguna', () {
    final accounts = [
      account(id: 'a1', notificationPackage: 'com.nequi', last4: '1111'),
      account(id: 'a2', notificationPackage: 'com.nequi', last4: '2222'),
    ];

    final found = accountForMovement(
      accounts,
      movement(sourceApp: 'com.nequi'),
    );

    expect(found, isNull);
  });

  test('sin ninguna cuenta del paquete devuelve null', () {
    final accounts = [account(id: 'a1', notificationPackage: 'com.nubank')];

    final found = accountForMovement(
      accounts,
      movement(sourceApp: 'com.nequi'),
    );

    expect(found, isNull);
  });

  test('no tiene en cuenta las cuentas archivadas', () {
    final accounts = [
      account(id: 'a1', notificationPackage: 'com.nequi', archived: true),
    ];

    final found = accountForMovement(
      accounts,
      movement(sourceApp: 'com.nequi'),
    );

    expect(found, isNull);
  });
}
