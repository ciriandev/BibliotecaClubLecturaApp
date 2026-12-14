import 'package:flutter/material.dart';

import '../models/disponibilidad.dart';
import '../models/libro.dart';
import '../services/libro_service.dart';
import '../widget/add_libro_form.dart';
import '../widget/comunes.dart';
import 'libro_detalle_screen.dart';

class LibrosScreen extends StatefulWidget {
  const LibrosScreen({super.key});

  @override
  State<LibrosScreen> createState() => _LibrosScreenState();
}

class _LibrosScreenState extends State<LibrosScreen> {
  late Future<List<LibroConStock>> _futureLibros;

  @override
  void initState() {
    super.initState();
    _futureLibros = LibroService().fetchLibrosConStock();
  }

  void _refrescar() {
    setState(() {
      _futureLibros = LibroService().fetchLibrosConStock();
    });
  }

  Future<void> _abrirAlta() async {
    final agregado = await showDialog<bool>(
      context: context,
      builder: (_) => const Dialog(child: AddBookForm()),
    );
    if (agregado == true) _refrescar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Libros')),
      body: FutureBuilder<List<LibroConStock>>(
        future: _futureLibros,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return EstadoVista.error(onReintentar: _refrescar);
          }
          final libros = snapshot.data ?? [];
          if (libros.isEmpty) {
            return const EstadoVista(
              icono: Icons.auto_stories_outlined,
              titulo: 'Aún no hay libros',
              mensaje: 'Pulsa «Añadir libro» para empezar el catálogo.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => _refrescar(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: libros.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) => _LibroCard(
                libro: libros[index].libro,
                disponibilidad: libros[index].disponibilidad,
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          LibroDetalleScreen(libro: libros[index].libro),
                    ),
                  );
                  _refrescar();
                },
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirAlta,
        icon: const Icon(Icons.add),
        label: const Text('Añadir libro'),
      ),
    );
  }
}

class _LibroCard extends StatelessWidget {
  final Libro libro;
  final Disponibilidad disponibilidad;
  final VoidCallback onTap;

  const _LibroCard({
    required this.libro,
    required this.disponibilidad,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Hero(
                tag: 'portada-${libro.librosId}',
                child: PortadaLibro(isbn: libro.isbn),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      libro.titulo,
                      style: text.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      libro.autor,
                      style: text.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    EjemplaresChip(disponibilidad: disponibilidad),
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
