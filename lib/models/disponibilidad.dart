/// Ejemplares de un libro según la API (`/api/libros/{id}/disponibilidad`).
class Disponibilidad {
  final int librosId;
  final int total;
  final int prestados;
  final int disponibles;

  const Disponibilidad({
    required this.librosId,
    required this.total,
    required this.prestados,
    required this.disponibles,
  });

  /// No queda ningún ejemplar libre para prestar.
  bool get agotado => disponibles <= 0;

  factory Disponibilidad.fromJson(Map<String, dynamic> json) {
    return Disponibilidad(
      librosId: json['librosId'],
      total: json['total'],
      prestados: json['prestados'],
      disponibles: json['disponibles'],
    );
  }
}
