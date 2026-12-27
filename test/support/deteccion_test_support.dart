import 'package:mi_plata/features/cuentas/application/accounts_repository.dart';
import 'package:mi_plata/features/deteccion/application/notification_capture_service.dart';
import 'package:mi_plata/features/deteccion/application/profiles_repository.dart';
import 'package:mi_plata/features/deteccion/domain/captured_notification.dart';
import 'package:mi_plata/features/deteccion/domain/installed_app.dart';
import 'package:mi_plata/features/movimientos/application/transactions_repository.dart';
import 'package:mocktail/mocktail.dart';

/// Servicio simulado de captura de notificaciones, en memoria.
///
/// Reemplaza al MethodChannel: nada de esto toca el lado nativo de Android.
class FakeNotificationCaptureService implements NotificationCaptureService {
  new({
    this.permissionGranted = false,
    List<String> allowed = const [],
    List<CapturedNotification> captured = const [],
    List<InstalledApp> apps = const [],
  }) : allowed = [...allowed],
       captured = [...captured],
       apps = [...apps];

  /// Lo que responde [isPermissionGranted].
  bool permissionGranted;

  /// Paquetes permitidos guardados.
  List<String> allowed;

  /// Notificaciones capturadas guardadas.
  List<CapturedNotification> captured;

  /// Apps instaladas que devuelve [getLaunchableApps].
  List<InstalledApp> apps;

  /// Si se llamó a [openPermissionSettings].
  bool settingsOpened = false;

  @override
  Future<bool> isPermissionGranted() async => permissionGranted;

  @override
  Future<void> openPermissionSettings() async => settingsOpened = true;

  @override
  Future<List<InstalledApp>> getLaunchableApps() async => apps;

  @override
  Future<List<String>> getAllowedPackages() async => allowed;

  @override
  Future<void> setAllowedPackages(List<String> packages) async =>
      allowed = [...packages];

  @override
  Future<List<CapturedNotification>> getCaptured() async => captured;

  @override
  Future<void> clearCaptured() async => captured = [];
}

/// Doble de prueba del repositorio de cuentas. No toca la red.
class MockAccountsRepository extends Mock implements AccountsRepository;

/// Doble de prueba del repositorio de movimientos. No toca la red.
class MockTransactionsRepository extends Mock implements TransactionsRepository;

/// Doble de prueba del repositorio de perfiles. No toca la red.
class MockProfilesRepository extends Mock implements ProfilesRepository;
