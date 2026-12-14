import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../services/usuarios_service.dart';
import '../widget/comunes.dart';

class UsuariosScreen extends StatefulWidget {
  const UsuariosScreen({super.key});

  @override
  State<UsuariosScreen> createState() => _UsuariosScreenState();
}

class _UsuariosScreenState extends State<UsuariosScreen> {
  late Future<List<Usuario>> _futureUsuarios;

  @override
  void initState() {
    super.initState();
    _futureUsuarios = UsuarioService().fetchUsuarios();
  }

  void _refrescar() {
    setState(() {
      _futureUsuarios = UsuarioService().fetchUsuarios();
    });
  }

  Future<void> _abrirAlta() async {
    final agregado = await showDialog<bool>(
      context: context,
      builder: (_) => const AlertDialog(
        title: Text('Nuevo usuario'),
        content: AddUserForm(),
      ),
    );
    if (agregado == true) {
      _refrescar();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Usuario agregado')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Usuarios')),
      body: FutureBuilder<List<Usuario>>(
        future: _futureUsuarios,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return EstadoVista.error(onReintentar: _refrescar);
          }
          final usuarios = snapshot.data ?? [];
          if (usuarios.isEmpty) {
            return const EstadoVista(
              icono: Icons.people_outline_rounded,
              titulo: 'Aún no hay usuarios',
              mensaje: 'Da de alta a los socios del club con «Añadir usuario».',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => _refrescar(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: usuarios.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _UsuarioCard(usuario: usuarios[i]),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirAlta,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Añadir usuario'),
      ),
    );
  }
}

class _UsuarioCard extends StatelessWidget {
  final Usuario usuario;

  const _UsuarioCard({required this.usuario});

  String get _iniciales {
    String primera(String s) => s.isEmpty ? '' : s[0].toUpperCase();
    return primera(usuario.nombre) + primera(usuario.apellido);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // Alterna colores de avatar para que la lista no sea monótona
    final colores = [
      (scheme.primaryContainer, scheme.onPrimaryContainer),
      (scheme.secondaryContainer, scheme.onSecondaryContainer),
      (scheme.tertiaryContainer, scheme.onTertiaryContainer),
    ];
    final (fondo, color) = colores[usuario.usuariosid % colores.length];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: fondo,
              child: Text(_iniciales,
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.w700, fontSize: 18)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${usuario.nombre} ${usuario.apellido}',
                      style: text.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  _Contacto(
                      icono: Icons.mail_outline_rounded, texto: usuario.email),
                  const SizedBox(height: 2),
                  _Contacto(
                      icono: Icons.phone_outlined, texto: usuario.telefono),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Contacto extends StatelessWidget {
  final IconData icono;
  final String texto;

  const _Contacto({required this.icono, required this.texto});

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
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

/// Formulario de alta de usuario. Cierra el diálogo con `true` si se guarda.
class AddUserForm extends StatefulWidget {
  const AddUserForm({super.key});

  @override
  State<AddUserForm> createState() => _AddUserFormState();
}

class _AddUserFormState extends State<AddUserForm> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefonoController = TextEditingController();
  bool _guardando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final nuevo = Usuario(
      usuariosid: 0, // lo genera el backend
      nombre: _nombreController.text.trim(),
      apellido: _apellidoController.text.trim(),
      email: _emailController.text.trim(),
      telefono: _telefonoController.text.trim(),
    );

    setState(() => _guardando = true);
    try {
      await UsuarioService().addUsuario(nuevo);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo añadir el usuario.')),
      );
    }
  }

  static String? _obligatorio(String? v, String campo) =>
      (v == null || v.trim().isEmpty) ? 'Indica $campo' : null;

  @override
  Widget build(BuildContext context) {
    const separador = SizedBox(height: 12);
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nombreController,
              decoration: const InputDecoration(labelText: 'Nombre'),
              validator: (v) => _obligatorio(v, 'el nombre'),
            ),
            separador,
            TextFormField(
              controller: _apellidoController,
              decoration: const InputDecoration(labelText: 'Apellido'),
              validator: (v) => _obligatorio(v, 'el apellido'),
            ),
            separador,
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: (v) =>
                  (v == null || !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v))
                      ? 'Indica un email válido'
                      : null,
            ),
            separador,
            TextFormField(
              controller: _telefonoController,
              decoration: const InputDecoration(labelText: 'Teléfono'),
              keyboardType: TextInputType.phone,
              validator: (v) => _obligatorio(v, 'el teléfono'),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _guardando ? null : _guardar,
              child: const Text('Añadir usuario'),
            ),
          ],
        ),
      ),
    );
  }
}
