import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_theme.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';

/// Cuadro con la inicial de la app, del color principal.
///
/// Se usa en el encabezado de Inicio (36 px) y en la vista previa de "Mi app"
/// (56 px). El radio acompaña el tamaño para que el cuadro no se vea deforme.
class AppBadge extends StatelessWidget {
  const new({this.size = 36, super.key});

  /// Lado del cuadro.
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = size <= 40 ? AppRadius.badge : AppRadius.card;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tokens.accent,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Text(
        appInitial,
        style: TextStyle(
          fontFamily: appFontFamily,
          fontSize: size * 0.45,
          fontWeight: FontWeight.w700,
          color: tokens.onAccent,
        ),
      ),
    );
  }
}
