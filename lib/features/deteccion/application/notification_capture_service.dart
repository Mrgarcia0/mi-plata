import 'package:flutter/services.dart';
import 'package:mi_plata/features/deteccion/domain/captured_notification.dart';
import 'package:mi_plata/features/deteccion/domain/installed_app.dart';

/// Nombre del canal compartido con el lado nativo de Android.
const String notificationChannelName = 'mi_plata/notifications';

/// Acceso a la captura de notificaciones del lado nativo (Android).
///
/// Es una interfaz para poder reemplazarla por un doble en las pruebas.
abstract interface class NotificationCaptureService {
  /// Si la app ya tiene permiso de acceso a las notificaciones.
  Future<bool> isPermissionGranted();

  /// Abre el ajuste de Android para conceder el permiso.
  Future<void> openPermissionSettings();

  /// Las apps instaladas que se pueden abrir, ordenadas por nombre.
  Future<List<InstalledApp>> getLaunchableApps();

  /// Los paquetes que el usuario eligió leer.
  Future<List<String>> getAllowedPackages();

  /// Reemplaza la lista de paquetes permitidos.
  Future<void> setAllowedPackages(List<String> packages);

  /// Las notificaciones capturadas, la más reciente primero.
  Future<List<CapturedNotification>> getCaptured();

  /// Borra todo lo capturado.
  Future<void> clearCaptured();
}

/// Implementación real: habla con Android por el MethodChannel
/// `mi_plata/notifications`.
class MethodChannelNotificationCaptureService
    implements NotificationCaptureService {
  new({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(notificationChannelName);

  final MethodChannel _channel;

  @override
  Future<bool> isPermissionGranted() async {
    final granted = await _channel.invokeMethod<bool>('isPermissionGranted');
    return granted ?? false;
  }

  @override
  Future<void> openPermissionSettings() =>
      _channel.invokeMethod<void>('openPermissionSettings');

  @override
  Future<List<InstalledApp>> getLaunchableApps() async {
    final raw =
        await _channel.invokeListMethod<Object?>('getLaunchableApps') ??
        const <Object?>[];
    return raw
        .whereType<Map<Object?, Object?>>()
        .map(InstalledApp.fromMap)
        .toList();
  }

  @override
  Future<List<String>> getAllowedPackages() async {
    final raw =
        await _channel.invokeListMethod<String>('getAllowedPackages') ??
        const <String>[];
    return raw;
  }

  @override
  Future<void> setAllowedPackages(List<String> packages) =>
      _channel.invokeMethod<void>('setAllowedPackages', {'packages': packages});

  @override
  Future<List<CapturedNotification>> getCaptured() async {
    final raw =
        await _channel.invokeListMethod<Object?>('getCaptured') ??
        const <Object?>[];
    return raw
        .whereType<Map<Object?, Object?>>()
        .map(CapturedNotification.fromMap)
        .toList();
  }

  @override
  Future<void> clearCaptured() => _channel.invokeMethod<void>('clearCaptured');
}
