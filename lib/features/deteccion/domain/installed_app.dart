import 'package:freezed_annotation/freezed_annotation.dart';

part 'installed_app.freezed.dart';

/// Una app instalada que se puede abrir (un banco o una billetera, por
/// ejemplo).
///
/// Se listan las apps con actividad de lanzamiento. No se usa el permiso
/// restringido QUERY_ALL_PACKAGES: el manifiesto declara un bloque `<queries>`
/// con la intención MAIN/LAUNCHER.
@freezed
abstract class InstalledApp with _$InstalledApp {
  const factory({required String packageName, required String label}) =
      _InstalledApp;

  /// Arma una app con el mapa que manda el lado nativo.
  factory fromMap(Map<Object?, Object?> map) => InstalledApp(
    packageName: map['packageName']! as String,
    label: map['label']! as String,
  );
}
