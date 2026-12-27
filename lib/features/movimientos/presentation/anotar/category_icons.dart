import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/features/categorias/domain/category.dart';

/// Los 6 íconos que se pueden elegir para un atajo.
const Map<String, IconData> shortcutIconOptions = {
  'comida': Icons.restaurant,
  'mercado': Icons.shopping_cart,
  'transporte': Icons.directions_bus,
  'cafe': Icons.local_cafe,
  'regalo': Icons.card_giftcard,
  'otros': Icons.more_horiz,
};

/// Ícono de Material que corresponde al nombre de una categoría.
///
/// Si el nombre no está en la lista, devuelve un ícono genérico.
IconData iconForCategoryName(String name) {
  return switch (name.trim().toLowerCase()) {
    'comida' => Icons.restaurant,
    'mercado' => Icons.shopping_cart,
    'transporte' => Icons.directions_bus,
    'hogar' => Icons.home,
    'servicios' => Icons.receipt_long,
    'salidas' => Icons.celebration,
    'salud' => Icons.favorite,
    'sueldo' => Icons.payments,
    'transferencia' => Icons.swap_horiz,
    'ventas' => Icons.storefront,
    'otros' => Icons.more_horiz,
    _ => Icons.label_outline,
  };
}

/// Ordena las categorías para el registro: alfabético y "Otros" al final.
List<Category> orderCategoriesForPicker(List<Category> categories) {
  return [...categories]..sort((a, b) {
    final aName = a.name.toLowerCase();
    final bName = b.name.toLowerCase();
    final aOthers = aName == 'otros';
    final bOthers = bName == 'otros';
    if (aOthers != bOthers) {
      return aOthers ? 1 : -1;
    }
    return aName.compareTo(bName);
  });
}
