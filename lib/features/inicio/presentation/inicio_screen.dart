import 'package:material_ui/material_ui.dart';

/// Home screen (summary). For now it is just a sample placeholder.
class InicioScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inicio')),
      body: const Center(child: Text('Aquí verás el resumen de tu plata.')),
    );
  }
}
