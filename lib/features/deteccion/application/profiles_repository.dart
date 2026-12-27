import 'package:mi_plata/core/data/supabase_gateway.dart';
import 'package:mi_plata/core/errors/data_exception.dart';

/// Lee datos del perfil del usuario.
///
/// Se abstrae para poder simularlo en las pruebas sin llamar a Supabase.
abstract interface class ProfilesRepository {
  /// El `display_name` del usuario, o `null` si todavía no lo puso.
  Future<String?> fetchDisplayName();
}

/// Implementación real sobre Supabase.
class SupabaseProfilesRepository implements ProfilesRepository {
  new(this._gateway);

  final SupabaseGateway _gateway;

  static const String _table = 'profiles';
  static const String _nameColumn = 'display_name';

  @override
  Future<String?> fetchDisplayName() async {
    try {
      // La seguridad a nivel de fila ya limita el resultado al usuario actual.
      final rows = await _gateway.select(
        _table,
        orderBy: 'created_at',
        ascending: true,
        limit: 1,
      );
      if (rows.isEmpty) {
        return null;
      }
      return rows.first[_nameColumn] as String?;
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }
}
