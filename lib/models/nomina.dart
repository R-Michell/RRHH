class Nomina {
  final String id;
  final String empleadoId; // Referencia al empleado
  final String empleadoNombre;
  final double monto;
  final DateTime fecha;
  final String estado;

  Nomina({
    this.id = '',
    required this.empleadoId,
    required this.empleadoNombre,
    required this.monto,
    required this.fecha,
    required this.estado,
  });

  Map<String, dynamic> toMap() {
    return {
      'empleadoId': empleadoId,
      'empleadoNombre': empleadoNombre,
      'monto': monto,
      'fecha': fecha.toIso8601String(),
      'estado': estado,
    };
  }

  factory Nomina.fromMap(Map<String, dynamic> map, String id) {
    return Nomina(
      id: id,
      empleadoId: map['empleadoId'] ?? '',
      empleadoNombre: map['empleadoNombre'] ?? '',
      monto: (map['monto'] ?? 0).toDouble(),
      fecha: DateTime.tryParse(map['fecha'] ?? '') ?? DateTime.now(),
      estado: map['estado'] ?? 'Pendiente',
    );
  }
}
