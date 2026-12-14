import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const BibliotecaApp());
}

class BibliotecaApp extends StatelessWidget {
  const BibliotecaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Biblioteca Club de Lectura',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Sin barras de scroll de escritorio (en la versión web aparecían)
      scrollBehavior:
          const MaterialScrollBehavior().copyWith(scrollbars: false),
      home: const HomeScreen(),
    );
  }
}
