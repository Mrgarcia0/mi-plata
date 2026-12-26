import 'package:mi_plata/core/data/supabase_gateway.dart';
import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/features/categorias/domain/category.dart';

/// Acceso a las categorías del usuario.
///
/// Se abstrae para poder simularlo en las pruebas sin llamar a Supabase.
abstract interface class CategoriesRepository {
  /// Las categorías del usuario que no se han borrado.
  Future<List<Category>> fetchCategories();
}

/// Implementación real sobre Supabase.
class SupabaseCategoriesRepository implements CategoriesRepository {
  new(this._gateway);

  final SupabaseGateway _gateway;

  static const String _table = 'categories';

  @override
  Future<List<Category>> fetchCategories() async {
    try {
      final rows = await _gateway.select(
        _table,
        onlyNotDeleted: true,
        orderBy: 'name',
        ascending: true,
      );
      return rows.map(Category.fromJson).toList();
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }
}
