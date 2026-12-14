import 'package:flutter/material.dart';

import '../models/disponibilidad.dart';
import '../models/libro.dart';
import '../services/libro_service.dart';
import '../widget/comunes.dart';
import '../widget/editar_libro_modal.dart';

class LibroDetalleScreen extends StatefulWidget {
  final Libro libro;

  const LibroDetalleScreen({super.key, required this.libro});

  @override
  State<LibroDetalleScreen> createState() => _LibroDetalleScreenState();
}

class _LibroDetalleScreenState extends State<LibroDetalleScreen> {
  late Libro _libro = widget.libro;
  late Future<Disponibilidad> _disponibilidad = _cargarDisponibilidad();

  Future<Disponibilidad> _cargarDisponibilidad() =>
      LibroService().fetchDisponibilidad(_libro.librosId!);

  Future<void> _editar() async {
    final actualizado = await showDialog<Libro>(
      context: context,
      builder: (_) => EditarLibroModal(libro: _libro),
    );
    if (actualizado != null) {
      setState(() {
        _libro = actualizado;
        _disponibilidad = _cargarDisponibilidad();
      });
    }
  }

  Future<void> _eliminar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded),
        title: const Text('¿Eliminar libro?'),
        content: Text('Se eliminará «${_libro.titulo}» del catálogo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;

    try {
      await LibroService().deleteLibro(_libro.librosId);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      mostrarError(context, e, 'No se pudo eliminar el libro.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: scheme.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        title: const Text('Detalle'),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Cabecera con la portada
          Container(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Hero(
                    tag: 'portada-${_libro.librosId}',
                    child: PortadaLibro(
                      isbn: _libro.isbn,
                      width: 150,
                      height: 225,
                      radius: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  _libro.titulo,
                  textAlign: TextAlign.center,
                  style: text.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _libro.autor,
                  textAlign: TextAlign.center,
                  style: text.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _DatoCard(
                        icono: Icons.qr_code_2_rounded,
                        etiqueta: 'ISBN',
                        valor: _libro.isbn,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FutureBuilder<Disponibilidad>(
                        future: _disponibilidad,
                        builder: (context, snapshot) => _DatoCard(
                          icono: Icons.inventory_2_outlined,
                          etiqueta: 'Disponibles',
                          valor: snapshot.hasData
                              ? '${snapshot.data!.disponibles} de ${snapshot.data!.total}'
                              : '${_libro.cantidad}',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _editar,
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Editar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _eliminar,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: scheme.error,
                          side: BorderSide(color: scheme.error),
                        ),
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Eliminar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DatoCard extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final String valor;

  const _DatoCard({
    required this.icono,
    required this.etiqueta,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icono, color: scheme.primary),
            const SizedBox(height: 10),
            Text(etiqueta,
                style:
                    text.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 2),
            Text(valor,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
