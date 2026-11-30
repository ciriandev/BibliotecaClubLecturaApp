import 'package:flutter/material.dart';

import 'libros_screen.dart';
import 'prestamos_screen.dart';
import 'usuarios_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          children: [
            // Cabecera
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [scheme.primary, scheme.tertiary],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.onPrimary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.local_library_rounded,
                        color: scheme.onPrimary, size: 32),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Biblioteca\nClub de Lectura',
                    style: text.headlineMedium?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Gestiona el catálogo, los socios y los préstamos del club.',
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onPrimary.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text('¿Qué quieres consultar?',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            _SeccionCard(
              icono: Icons.auto_stories_rounded,
              titulo: 'Libros',
              descripcion: 'Catálogo, portadas y ejemplares',
              color: scheme.primaryContainer,
              colorIcono: scheme.onPrimaryContainer,
              destino: const LibrosScreen(),
            ),
            const SizedBox(height: 12),
            _SeccionCard(
              icono: Icons.people_alt_rounded,
              titulo: 'Usuarios',
              descripcion: 'Socios del club y sus datos de contacto',
              color: scheme.secondaryContainer,
              colorIcono: scheme.onSecondaryContainer,
              destino: const UsuariosScreen(),
            ),
            const SizedBox(height: 12),
            _SeccionCard(
              icono: Icons.swap_horiz_rounded,
              titulo: 'Préstamos',
              descripcion: 'Quién tiene cada libro y desde cuándo',
              color: scheme.tertiaryContainer,
              colorIcono: scheme.onTertiaryContainer,
              destino: const PrestamosScreen(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeccionCard extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String descripcion;
  final Color color;
  final Color colorIcono;
  final Widget destino;

  const _SeccionCard({
    required this.icono,
    required this.titulo,
    required this.descripcion,
    required this.color,
    required this.colorIcono,
    required this.destino,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => destino),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icono, color: colorIcono, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo,
                        style: text.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(descripcion,
                        style: text.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
