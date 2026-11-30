import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bibliotecaclublecturaapp/screens/home_screen.dart';
import 'package:bibliotecaclublecturaapp/theme/app_theme.dart';

void main() {
  testWidgets('La pantalla de inicio muestra las tres secciones',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
    );

    expect(find.text('Libros'), findsOneWidget);
    expect(find.text('Usuarios'), findsOneWidget);
    expect(find.text('Préstamos'), findsOneWidget);
  });
}
