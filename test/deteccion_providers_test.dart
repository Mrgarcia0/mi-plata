import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/features/deteccion/application/deteccion_providers.dart';
import 'package:mi_plata/features/deteccion/domain/captured_notification.dart';
import 'package:mi_plata/features/deteccion/domain/installed_app.dart';

import 'support/deteccion_test_support.dart';

void main() {
  ProviderContainer containerWith(FakeNotificationCaptureService service) {
    final container = ProviderContainer(
      overrides: [
        notificationCaptureServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('el permiso se lee del servicio', () async {
    final container = containerWith(
      FakeNotificationCaptureService(permissionGranted: true),
    );

    expect(await container.read(notificationPermissionProvider.future), isTrue);
  });

  test('prender una app la deja elegida y la guarda', () async {
    final service = FakeNotificationCaptureService();
    final container = containerWith(service);

    await container.read(allowedPackagesProvider.future);
    await container
        .read(allowedPackagesProvider.notifier)
        .toggle('com.nequi', allowed: true);

    expect(container.read(allowedPackagesProvider).value, {'com.nequi'});
    expect(service.allowed, ['com.nequi']);
  });

  test('apagar una app la saca de las elegidas', () async {
    final service = FakeNotificationCaptureService(allowed: ['com.nequi']);
    final container = containerWith(service);

    await container.read(allowedPackagesProvider.future);
    await container
        .read(allowedPackagesProvider.notifier)
        .toggle('com.nequi', allowed: false);

    expect(container.read(allowedPackagesProvider).value, isEmpty);
    expect(service.allowed, isEmpty);
  });

  test('borrar todo deja la lista de capturadas vacía', () async {
    final service = FakeNotificationCaptureService(
      captured: [
        CapturedNotification(
          id: 'n1',
          packageName: 'com.nequi',
          appLabel: 'Nequi',
          title: 'Compraste',
          text: 'Pagaste 50.000',
          capturedAt: DateTime(2025, 5, 17, 8, 5),
        ),
      ],
    );
    final container = containerWith(service);

    expect(
      await container.read(capturedNotificationsProvider.future),
      hasLength(1),
    );

    await container.read(capturedNotificationsProvider.notifier).clear();

    expect(container.read(capturedNotificationsProvider).value, isEmpty);
    expect(service.captured, isEmpty);
  });

  test('las apps instaladas se piden al servicio', () async {
    final container = containerWith(
      FakeNotificationCaptureService(
        apps: const [InstalledApp(packageName: 'com.nequi', label: 'Nequi')],
      ),
    );

    final apps = await container.read(launchableAppsProvider.future);

    expect(apps.single.label, 'Nequi');
  });
}
