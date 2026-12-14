import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/disponibilidad.dart';
import '../models/libro.dart';
import 'api_exception.dart';

/// Un libro junto a sus ejemplares disponibles.
typedef LibroConStock = ({Libro libro, Disponibilidad disponibilidad});

class LibroService {
  final String baseUrl = ApiConfig.baseUrl;
  final http.Client _client;

  /// [client] permite sustituir la conexión real en los tests.
  LibroService({http.Client? client}) : _client = client ?? http.Client();

  static const _json = {'Content-Type': 'application/json; charset=UTF-8'};

  Future<List<Libro>> fetchLibros() async {
    final response = await _client.get(Uri.parse('$baseUrl/libros'));

    if (response.statusCode != 200) {
      throw ApiException.desde(response, 'No se pudieron cargar los libros.');
    }
    final List jsonResponse = json.decode(utf8.decode(response.bodyBytes));
    return jsonResponse.map((data) => Libro.fromJson(data)).toList();
  }

  /// Ejemplares totales, prestados y disponibles de un libro.
  Future<Disponibilidad> fetchDisponibilidad(int librosId) async {
    final response = await _client
        .get(Uri.parse('$baseUrl/libros/$librosId/disponibilidad'));

    if (response.statusCode != 200) {
      throw ApiException.desde(
          response, 'No se pudo consultar la disponibilidad.');
    }
    return Disponibilidad.fromJson(
        json.decode(utf8.decode(response.bodyBytes)));
  }

  /// Todos los libros con su disponibilidad. Las consultas de disponibilidad
  /// se lanzan a la vez (en paralelo) para no esperar una detrás de otra.
  Future<List<LibroConStock>> fetchLibrosConStock() async {
    final libros = await fetchLibros();
    final disponibilidades =
        await Future.wait(libros.map((l) => fetchDisponibilidad(l.librosId!)));
    return [
      for (var i = 0; i < libros.length; i++)
        (libro: libros[i], disponibilidad: disponibilidades[i]),
    ];
  }

  Future<void> addLibro(Libro libro) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/libros'),
      headers: _json,
      body: jsonEncode(libro.toJson()),
    );

    if (response.statusCode != 201) {
      throw ApiException.desde(response, 'No se pudo añadir el libro.');
    }
  }

  Future<void> updateLibro(Libro libro) async {
    final response = await _client.put(
      Uri.parse('$baseUrl/libros/${libro.librosId}'),
      headers: _json,
      body: jsonEncode(libro.toJson()),
    );

    if (response.statusCode != 204) {
      throw ApiException.desde(response, 'No se pudo actualizar el libro.');
    }
  }

  Future<void> deleteLibro(int? id) async {
    if (id == null) {
      throw ArgumentError('El ID del libro no puede ser null.');
    }

    final response = await _client.delete(Uri.parse('$baseUrl/libros/$id'));

    if (response.statusCode != 204) {
      throw ApiException.desde(response, 'No se pudo eliminar el libro.');
    }
  }
}
