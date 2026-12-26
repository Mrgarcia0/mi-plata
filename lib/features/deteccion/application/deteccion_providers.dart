import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mi_plata/features/deteccion/application/notification_capture_service.dart';
import 'package:mi_plata/features/deteccion/domain/captured_notification.dart';
import 'package:mi_plata/features/deteccion/domain/installed_app.dart';

/// Acceso a la captura de notificaciones. En las pruebas se sobreescribe con
/// un doble para no tocar el MethodChannel.
final notificationCaptureServiceProvider = Provider<NotificationCaptureService>(
  (ref) => MethodChannelNotificationCaptureService(),
);

/// Si la app ya tiene permiso de acceso a las notificaciones.
class NotificationPermissionController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() =>
      ref.watch(notificationCaptureServiceProvider).isPermissionGranted();

  /// Vuelve a preguntar el permiso (por ejemplo, al volver de los ajustes de
  /// Android).
  Future<void> refresh() async {
    state = AsyncData(
      await ref.read(notificationCaptureServiceProvider).isPermissionGranted(),
    );
  }
}

/// Si la app tiene permiso de acceso a las notificaciones.
final notificationPermissionProvider =
    AsyncNotifierProvider<NotificationPermissionController, bool>(
      NotificationPermissionController.new,
    );

/// Las apps instaladas que se pueden abrir (bancos y billeteras).
final launchableAppsProvider = FutureProvider<List<InstalledApp>>(
  (ref) => ref.watch(notificationCaptureServiceProvider).getLaunchableApps(),
);

/// Los paquetes que el usuario eligió leer.
class AllowedPackagesController extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final packages = await ref
        .watch(notificationCaptureServiceProvider)
        .getAllowedPackages();
    return packages.toSet();
  }

  /// Prende o apaga una app de la lista de las que se leen.
  Future<void> toggle(String packageName, {required bool allowed}) async {
    final next = {...state.value ?? const <String>{}};
    if (allowed) {
      next.add(packageName);
    } else {
      next.remove(packageName);
    }
    state = AsyncData(next);
    await ref
        .read(notificationCaptureServiceProvider)
        .setAllowedPackages(next.toList());
  }

  /// Vuelve a leer la lista guardada.
  Future<void> refresh() async {
    final packages = await ref
        .read(notificationCaptureServiceProvider)
        .getAllowedPackages();
    state = AsyncData(packages.toSet());
  }
}

/// Los paquetes que el usuario eligió leer.
final allowedPackagesProvider =
    AsyncNotifierProvider<AllowedPackagesController, Set<String>>(
      AllowedPackagesController.new,
    );

/// Las notificaciones capturadas, la más reciente primero.
class CapturedNotificationsController
    extends AsyncNotifier<List<CapturedNotification>> {
  @override
  Future<List<CapturedNotification>> build() =>
      ref.watch(notificationCaptureServiceProvider).getCaptured();

  /// Vuelve a leer lo capturado.
  Future<void> refresh() async {
    state = AsyncData(
      await ref.read(notificationCaptureServiceProvider).getCaptured(),
    );
  }

  /// Borra todo lo capturado.
  Future<void> clear() async {
    await ref.read(notificationCaptureServiceProvider).clearCaptured();
    state = const AsyncData(<CapturedNotification>[]);
  }
}

/// Las notificaciones capturadas.
final capturedNotificationsProvider =
    AsyncNotifierProvider<
      CapturedNotificationsController,
      List<CapturedNotification>
    >(CapturedNotificationsController.new);
