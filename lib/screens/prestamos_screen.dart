import 'package:flutter/material.dart';

import '../models/prestamo.dart';
import '../services/prestamo_service.dart';
import '../widget/comunes.dart';
import 'nuevo_prestamo_screen.dart';

enum _Filtro { todos, activos, devueltos }

class PrestamosScreen extends StatefulWidget {
  const PrestamosScreen({super.key});

  @override
  State<PrestamosScreen> createState() => _PrestamosScreenState();
}

class _PrestamosScreenState extends State<PrestamosScreen> {
  late Future<List<Prestamo>> _futurePrestamos;
  _Filtro _filtro = _Filtro.todos;

  @override
  void initState() {
    super.initState();
    _futurePrestamos = PrestamoService().fetchPrestamos();
  }

  void _refrescar() {
    setState(() {
      _futurePrestamos = PrestamoService().fetchPrestamos();
    });
  }

  Future<void> _nuevoPrestamo() async {
    final creado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const NuevoPrestamoScreen()),
    );
    if (creado == true) {
      _refrescar();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Préstamo registrado')),
      );
    }
  }

  Future<void> _devolver(Prestamo prestamo) async {
    final titulo = prestamo.libro?.titulo ?? 'el libro';
    try {
      await PrestamoService().devolverPrestamo(prestamo);
      if (!mounted) return;
      _refrescar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('«$titulo» devuelto: el ejemplar vuelve a estar libre')),
      );
    } catch (e) {
      if (!mounted) return;
      mostrarError(context, e, 'No se pudo devolver el préstamo.');
    }
  }

  List<Prestamo> _filtrar(List<Prestamo> prestamos) {
    final lista = switch (_filtro) {
      _Filtro.todos => [...prestamos],
      _Filtro.activos => prestamos.where((p) => !p.devuelto).toList(),
      _Filtro.devueltos => prestamos.where((p) => p.devuelto).toList(),
    };
    // Los más recientes primero
    lista.sort((a, b) => b.fechaPrestamo.compareTo(a.fechaPrestamo));
    return lista;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Préstamos')),
      body: FutureBuilder<List<Prestamo>>(
        future: _futurePrestamos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return EstadoVista.error(onReintentar: _refrescar);
          }
          final todos = snapshot.data ?? [];
          if (todos.isEmpty) {
            return const EstadoVista(
              icono: Icons.swap_horiz_rounded,
              titulo: 'Sin préstamos todavía',
              mensaje: 'Registra el primero con «Nuevo préstamo».',
            );
          }
          final activos = todos.where((p) => !p.devuelto).length;
          final visibles = _filtrar(todos);

          return RefreshIndicator(
            onRefresh: () async => _refrescar(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              children: [
                _Resumen(activos: activos, devueltos: todos.length - activos),
                const SizedBox(height: 16),
                SegmentedButton<_Filtro>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: _Filtro.todos, label: Text('Todos')),
                    ButtonSegment(
                        value: _Filtro.activos, label: Text('Activos')),
                    ButtonSegment(
                        value: _Filtro.devueltos, label: Text('Devueltos')),
                  ],
                  selected: {_filtro},
                  onSelectionChanged: (s) => setState(() => _filtro = s.first),
                ),
                const SizedBox(height: 16),
                if (visibles.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 32),
                    child: EstadoVista(
                      icono: Icons.filter_list_off_rounded,
                      titulo: 'Nada por aquí',
                      mensaje: 'No hay préstamos con este filtro.',
                    ),
                  ),
                for (final p in visibles) ...[
                  _PrestamoCard(
                    prestamo: p,
                    onDevolver: () => _devolver(p),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _nuevoPrestamo,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo préstamo'),
      ),
    );
  }
}

class _Resumen extends StatelessWidget {
  final int activos;
  final int devueltos;

  const _Resumen({required this.activos, required this.devueltos});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: _ResumenDato(
            valor: activos,
            etiqueta: 'En préstamo',
            fondo: scheme.tertiaryContainer,
            color: scheme.onTertiaryContainer,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ResumenDato(
            valor: devueltos,
            etiqueta: 'Devueltos',
            fondo: scheme.primaryContainer,
            color: scheme.onPrimaryContainer,
          ),
        ),
      ],
    );
  }
}

class _ResumenDato extends StatelessWidget {
  final int valor;
  final String etiqueta;
  final Color fondo;
  final Color color;

  const _ResumenDato({
    required this.valor,
    required this.etiqueta,
    required this.fondo,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$valor',
              style: text.headlineMedium
                  ?.copyWith(color: color, fontWeight: FontWeight.w800)),
          Text(etiqueta, style: text.bodyMedium?.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _PrestamoCard extends StatelessWidget {
  final Prestamo prestamo;
  final VoidCallback onDevolver;

  const _PrestamoCard({required this.prestamo, required this.onDevolver});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final libro = prestamo.libro;
    final usuario = prestamo.usuario;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PortadaLibro(isbn: libro?.isbn ?? '', width: 52, height: 78),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          libro?.titulo ?? 'Libro #${prestamo.librosId}',
                          style: text.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _EstadoChip(devuelto: prestamo.devuelto),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _Linea(
                    icono: Icons.person_outline_rounded,
                    texto: usuario != null
                        ? '${usuario.nombre} ${usuario.apellido}'
                        : 'Usuario #${prestamo.usuariosId}',
                  ),
                  const SizedBox(height: 2),
                  _Linea(
                    icono: Icons.event_outlined,
                    texto: prestamo.fechaDevolucion != null
                        ? '${formatearFecha(prestamo.fechaPrestamo)}  →  '
                            '${formatearFecha(prestamo.fechaDevolucion!)}'
                        : 'Desde el ${formatearFecha(prestamo.fechaPrestamo)}',
                    color: scheme.onSurfaceVariant,
                  ),
                  if (!prestamo.devuelto)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: onDevolver,
                        icon: const Icon(Icons.assignment_return_outlined),
                        label: const Text('Marcar como devuelto'),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Linea extends StatelessWidget {
  final IconData icono;
  final String texto;
  final Color? color;

  const _Linea({required this.icono, required this.texto, this.color});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icono, size: 16, color: scheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            texto,
            style:
                Theme.of(context).textTheme.bodyMedium?.copyWith(color: color),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _EstadoChip extends StatelessWidget {
  final bool devuelto;

  const _EstadoChip({required this.devuelto});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fondo = devuelto ? scheme.primaryContainer : scheme.tertiaryContainer;
    final color =
        devuelto ? scheme.onPrimaryContainer : scheme.onTertiaryContainer;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        devuelto ? 'Devuelto' : 'Prestado',
        style:
            TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
