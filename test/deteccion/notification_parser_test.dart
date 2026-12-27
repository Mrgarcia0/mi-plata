import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/features/deteccion/domain/captured_notification.dart';
import 'package:mi_plata/features/deteccion/domain/notification_parser.dart';

import 'fixtures/deteccion_fixtures.dart';

void main() {
  const parser = NotificationParser();

  for (final fixture in readerFixtures) {
    test('lee ${fixture.description}', () {
      final movement = parser.parse(fixture.notification);

      expect(movement, isNotNull);
      expect(movement!.kind, fixture.kind);
      expect(movement.direction, fixture.direction);
      expect(movement.amount, fixture.amount);
      expect(movement.merchant, fixture.merchant);
      expect(movement.counterparty, fixture.counterparty);
      expect(movement.last4, fixture.last4);
      expect(movement.destinationApp, fixture.destinationApp);
    });
  }

  test('una notificación sin monto devuelve null', () {
    final notification = CapturedNotification(
      id: 'sin-monto',
      packageName: 'com.banco',
      appLabel: 'Banco',
      title: 'Bienvenido',
      text: 'Tu cuenta está lista para usar.',
      capturedAt: DateTime(2025, 5, 17, 8, 5),
    );

    expect(parser.parse(notification), isNull);
  });

  test('una notificación de Nequi sin monto devuelve null', () {
    final notification = CapturedNotification(
      id: 'nequi-sin-monto',
      packageName: 'com.nequi',
      appLabel: 'Nequi',
      title: 'Te enviaron plata por Bre-B',
      text: 'Entra a tu app y revisa tu saldo.',
      capturedAt: DateTime(2025, 5, 17, 8, 5),
    );

    expect(parser.parse(notification), isNull);
  });
}
