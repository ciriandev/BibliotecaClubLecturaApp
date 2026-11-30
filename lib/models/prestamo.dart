import 'libro.dart';
import 'usuario.dart';

/// Préstamo de un libro a un usuario (`/api/prestamos`).
///
/// Al consultar, la API incluye el [libro] y el [usuario] anidados.
class Prestamo {
  final int? prestadosId;
  final int librosId;
  final int usuariosId;
  final DateTime fechaPrestamo;
  final DateTime? fechaDevolucion;
  final String estado;
  final Libro? libro;
  final Usuario? usuario;

  const Prestamo({
    this.prestadosId,
    required this.librosId,
    required this.usuariosId,
    required this.fechaPrestamo,
    this.fechaDevolucion,
    this.estado = 'Prestado',
    this.libro,
    this.usuario,
  });

  bool get devuelto => estado.toLowerCase() == 'devuelto';

  factory Prestamo.fromJson(Map<String, dynamic> json) {
    return Prestamo(
      prestadosId: json['prestadosId'],
      librosId: json['librosId'],
      usuariosId: json['usuariosId'],
      fechaPrestamo: DateTime.parse(json['fechaPrestamo']),
      fechaDevolucion: json['fechaDevolucion'] == null
          ? null
          : DateTime.parse(json['fechaDevolucion']),
      estado: json['estado'] ?? 'Prestado',
      libro: json['libro'] == null ? null : Libro.fromJson(json['libro']),
      usuario:
          json['usuario'] == null ? null : Usuario.fromJson(json['usuario']),
    );
  }

  /// Cuerpo que espera `PrestamoDTO` en la API.
  Map<String, dynamic> toJson() {
    return {
      'librosId': librosId,
      'usuariosId': usuariosId,
      'fechaPrestamo': fechaPrestamo.toIso8601String(),
      'fechaDevolucion': fechaDevolucion?.toIso8601String(),
      'estado': estado,
    };
  }
}
