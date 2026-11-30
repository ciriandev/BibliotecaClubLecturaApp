import 'package:flutter/material.dart';

import '../models/libro.dart';

/// Controladores y campos de formulario compartidos por el alta y la
/// edición de libros.
class LibroCampos {
  final titulo = TextEditingController();
  final autor = TextEditingController();
  final isbn = TextEditingController();
  final cantidad = TextEditingController();

  LibroCampos();

  LibroCampos.desde(Libro libro) {
    titulo.text = libro.titulo;
    autor.text = libro.autor;
    isbn.text = libro.isbn;
    cantidad.text = libro.cantidad.toString();
  }

  Libro toLibro({int? id}) => Libro(
        librosId: id,
        titulo: titulo.text.trim(),
        autor: autor.text.trim(),
        isbn: isbn.text.trim(),
        cantidad: int.parse(cantidad.text.trim()),
      );

  void dispose() {
    titulo.dispose();
    autor.dispose();
    isbn.dispose();
    cantidad.dispose();
  }

  static String? _obligatorio(String? v, String campo) =>
      (v == null || v.trim().isEmpty) ? 'Indica $campo' : null;

  Widget build() {
    const separador = SizedBox(height: 12);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextFormField(
          controller: titulo,
          decoration: const InputDecoration(
              labelText: 'Título', prefixIcon: Icon(Icons.title_rounded)),
          validator: (v) => _obligatorio(v, 'el título'),
        ),
        separador,
        TextFormField(
          controller: autor,
          decoration: const InputDecoration(
              labelText: 'Autor', prefixIcon: Icon(Icons.person_outline)),
          validator: (v) => _obligatorio(v, 'el autor'),
        ),
        separador,
        TextFormField(
          controller: isbn,
          decoration: const InputDecoration(
              labelText: 'ISBN', prefixIcon: Icon(Icons.qr_code_2_rounded)),
          validator: (v) => _obligatorio(v, 'el ISBN'),
        ),
        separador,
        TextFormField(
          controller: cantidad,
          decoration: const InputDecoration(
              labelText: 'Ejemplares',
              prefixIcon: Icon(Icons.inventory_2_outlined)),
          keyboardType: TextInputType.number,
          validator: (v) {
            final n = int.tryParse(v?.trim() ?? '');
            return (n == null || n < 0) ? 'Indica un número válido' : null;
          },
        ),
      ],
    );
  }
}
