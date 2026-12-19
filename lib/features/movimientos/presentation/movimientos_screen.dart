import 'package:material_ui/material_ui.dart';

/// Movements screen. For now it is just a sample placeholder.
class MovimientosScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Movimientos')),
      body: const Center(child: Text('Aquí verás tus movimientos.')),
    );
  }
}
