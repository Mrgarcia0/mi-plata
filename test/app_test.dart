import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/app.dart';

void main() {
  testWidgets('the app boots and shows the 4 tabs', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MiPlataApp()));
    await tester.pumpAndSettle();

    expect(find.text('Inicio'), findsWidgets);
    expect(find.text('Movimientos'), findsWidgets);
    expect(find.text('Metas'), findsWidgets);
    expect(find.text('Mi app'), findsWidgets);
  });

  testWidgets('the Mi app selector changes the theme mode', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MiPlataApp()));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );

    await tester.tap(find.text('Mi app'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Oscuro'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    await tester.tap(find.text('Claro'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
  });
}
