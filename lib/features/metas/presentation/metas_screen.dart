import 'package:material_ui/material_ui.dart';

/// Goals screen. For now it is just a sample placeholder.
class MetasScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Metas')),
      body: const Center(child: Text('Aquí verás tus metas de ahorro.')),
    );
  }
}
