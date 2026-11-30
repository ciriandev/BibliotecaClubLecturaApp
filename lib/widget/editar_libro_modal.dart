import 'package:flutter/material.dart';

import '../models/libro.dart';
import '../services/libro_service.dart';
import 'libro_campos.dart';

/// Diálogo para editar un libro. Devuelve el [Libro] actualizado al cerrarse
/// con éxito, o `null` si se cancela.
class EditarLibroModal extends StatefulWidget {
  final Libro libro;

  const EditarLibroModal({super.key, required this.libro});

  @override
  State<EditarLibroModal> createState() => _EditarLibroModalState();
}

class _EditarLibroModalState extends State<EditarLibroModal> {
  final _formKey = GlobalKey<FormState>();
  late final LibroCampos _campos = LibroCampos.desde(widget.libro);
  bool _guardando = false;

  @override
  void dispose() {
    _campos.dispose();
    super.dispose();
  }

  Future<void> _actualizar() async {
    if (!_formKey.currentState!.validate()) return;

    final actualizado = _campos.toLibro(id: widget.libro.librosId);
    setState(() => _guardando = true);
    try {
      await LibroService().updateLibro(actualizado);
      if (!mounted) return;
      Navigator.of(context).pop(actualizado);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo actualizar el libro.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar libro'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(child: _campos.build()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _guardando ? null : _actualizar,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
