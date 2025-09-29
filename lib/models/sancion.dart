class Sancion {
  String id;
  String empleadoId;
  String empleadoNombre;
  String descripcion;
  DateTime fecha;
  String tipo;

  Sancion({
    required this.id,
    required this.empleadoId,
    required this.empleadoNombre,
    required this.descripcion,
    required this.fecha,
    required this.tipo,
  });

  Map<String, dynamic> toMap() {
    return {
      'empleadoId': empleadoId,
      'empleadoNombre': empleadoNombre,
      'descripcion': descripcion,
      'fecha': fecha.toIso8601String(),
      'tipo': tipo,
    };
  }

  factory Sancion.fromMap(String id, Map<String, dynamic> map) {
    return Sancion(
      id: id,
      empleadoId: map['empleadoId'] ?? '',
      empleadoNombre: map['empleadoNombre'] ?? '',
      descripcion: map['descripcion'] ?? '',
      fecha: DateTime.parse(map['fecha']),
      tipo: map['tipo'] ?? 'Leve',
    );
  }
}