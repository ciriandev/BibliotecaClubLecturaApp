import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/prestamo.dart';
import 'api_exception.dart';

class PrestamoService {
  final String baseUrl = ApiConfig.baseUrl;
  final http.Client _client;

  /// [client] permite sustituir la conexión real en los tests.
  PrestamoService({http.Client? client}) : _client = client ?? http.Client();

  static const _json = {'Content-Type': 'application/json; charset=UTF-8'};

  Future<List<Prestamo>> fetchPrestamos() async {
    final response = await _client.get(Uri.parse('$baseUrl/prestamos'));

    if (response.statusCode != 200) {
      throw ApiException.desde(
          response, 'No se pudieron cargar los préstamos.');
    }
    final List jsonResponse = json.decode(utf8.decode(response.bodyBytes));
    return jsonResponse.map((data) => Prestamo.fromJson(data)).toList();
  }

  /// Registra un préstamo. Si no quedan ejemplares la API responde 409 y se
  /// lanza una [ApiException] con su mensaje.
  Future<void> addPrestamo(Prestamo prestamo) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/prestamos'),
      headers: _json,
      body: jsonEncode(prestamo.toJson()),
    );

    if (response.statusCode != 201) {
      throw ApiException.desde(response, 'No se pudo registrar el préstamo.');
    }
  }

  /// Marca el préstamo como devuelto, lo que libera su ejemplar.
  Future<void> devolverPrestamo(Prestamo prestamo, {DateTime? fecha}) async {
    final hoy = fecha ?? DateTime.now();
    final devuelto = Prestamo(
      prestadosId: prestamo.prestadosId,
      librosId: prestamo.librosId,
      usuariosId: prestamo.usuariosId,
      fechaPrestamo: prestamo.fechaPrestamo,
      fechaDevolucion: DateTime(hoy.year, hoy.month, hoy.day),
      estado: 'Devuelto',
    );

    final response = await _client.put(
      Uri.parse('$baseUrl/prestamos/${prestamo.prestadosId}'),
      headers: _json,
      body: jsonEncode(devuelto.toJson()),
    );

    if (response.statusCode != 204) {
      throw ApiException.desde(response, 'No se pudo devolver el préstamo.');
    }
  }
}
