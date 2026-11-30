import 'package:flutter/material.dart';

import '../services/libro_service.dart';
import 'libro_campos.dart';

/// Formulario de alta de libro. Cierra el diálogo con `true` si se guarda.
class AddBookForm extends StatefulWidget {
  const AddBookForm({super.key});

  @override
  State<AddBookForm> createState() => _AddBookFormState();
}

class _AddBookFormState extends State<AddBookForm> {
  final _formKey = GlobalKey<FormState>();
  final _campos = LibroCampos();
  bool _guardando = false;

  @override
  void dispose() {
    _campos.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);
    try {
      await LibroService().addLibro(_campos.toLibro());
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo añadir el libro.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Nuevo libro',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 20),
              _campos.build(),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _guardando ? null : _guardar,
                icon: const Icon(Icons.add),
                label: const Text('Añadir libro'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
