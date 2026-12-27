import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mi_plata/features/deteccion/application/detection_providers.dart';

/// Dispara la detección cada vez que la app vuelve al primer plano.
///
/// Se envuelve la app entera con este widget en `main()`. No dibuja nada: solo
/// escucha el ciclo de vida. El disparo "al iniciar sesión" lo registra el
/// [detectionRunnerProvider] al crearse.
class DetectionLifecycle extends ConsumerStatefulWidget {
  /// Crea el observador que envuelve a [child].
  const new({required this.child, super.key});

  /// El widget de adentro (la app).
  final Widget child;

  @override
  ConsumerState<DetectionLifecycle> createState() => _DetectionLifecycleState();
}

class _DetectionLifecycleState extends ConsumerState<DetectionLifecycle>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_runAndNotify());
    }
  }

  /// Hace una pasada al volver al primer plano y avisa si hubo movimientos
  /// nuevos.
  Future<void> _runAndNotify() async {
    final summary = await ref.read(detectionRunnerProvider).run();
    if (summary != null && summary.created > 0) {
      ref.read(newDetectionsCountProvider.notifier).report(summary.created);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Crear el runner registra el disparo "al iniciar sesión".
    ref.watch(detectionRunnerProvider);
    return widget.child;
  }
}
