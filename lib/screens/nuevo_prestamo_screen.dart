import 'package:flutter/material.dart';

import '../models/prestamo.dart';
import '../models/usuario.dart';
import '../services/libro_service.dart';
import '../services/prestamo_service.dart';
import '../services/usuarios_service.dart';
import '../widget/comunes.dart';

/// Formulario para registrar un préstamo. Devuelve `true` si se guarda.
class NuevoPrestamoScreen extends StatefulWidget {
  const NuevoPrestamoScreen({super.key});

  @override
  State<NuevoPrestamoScreen> createState() => _NuevoPrestamoScreenState();
}

class _NuevoPrestamoScreenState extends State<NuevoPrestamoScreen> {
  final _formKey = GlobalKey<FormState>();
  late Future<(List<LibroConStock>, List<Usuario>)> _datos;

  int? _libroId;
  int? _usuarioId;
  DateTime _fecha = DateTime.now();
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    setState(() {
      _datos = (
        LibroService().fetchLibrosConStock(),
        UsuarioService().fetchUsuarios(),
      ).wait;
    });
  }

  Future<void> _elegirFecha() async {
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (elegida != null) setState(() => _fecha = elegida);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);
    try {
      await PrestamoService().addPrestamo(Prestamo(
        librosId: _libroId!,
        usuariosId: _usuarioId!,
        fechaPrestamo: DateTime(_fecha.year, _fecha.month, _fecha.day),
        estado: 'Prestado',
      ));
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      // Si no quedan ejemplares, la API responde 409 con el motivo
      mostrarError(context, e, 'No se pudo registrar el préstamo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo préstamo')),
      body: FutureBuilder<(List<LibroConStock>, List<Usuario>)>(
        future: _datos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return EstadoVista.error(onReintentar: _cargar);
          }
          final (libros, usuarios) = snapshot.data!;

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                DropdownButtonFormField<int>(
                  value: _libroId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Libro',
                    prefixIcon: Icon(Icons.auto_stories_outlined),
                  ),
                  items: [
                    for (final (:libro, :disponibilidad) in libros)
                      DropdownMenuItem(
                        value: libro.librosId,
                        enabled: !disponibilidad.agotado,
                        child: Text(
                          '${libro.titulo} · '
                          '${EjemplaresChip.texto(disponibilidad).toLowerCase()}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _libroId = v),
                  validator: (v) => v == null ? 'Elige un libro' : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  value: _usuarioId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Usuario',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  items: [
                    for (final u in usuarios)
                      DropdownMenuItem(
                        value: u.usuariosid,
                        child: Text('${u.nombre} ${u.apellido}'),
                      ),
                  ],
                  onChanged: (v) => setState(() => _usuarioId = v),
                  validator: (v) => v == null ? 'Elige un usuario' : null,
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _elegirFecha,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Fecha del préstamo',
                      prefixIcon: Icon(Icons.event_outlined),
                    ),
                    child: Text(formatearFecha(_fecha)),
                  ),
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: _guardando ? null : _guardar,
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52)),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Registrar préstamo'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
