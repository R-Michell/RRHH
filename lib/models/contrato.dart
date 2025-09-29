// lib/models/contrato.dart
class Contrato {
  final String id;
  final String empleadoId; // Referencia al empleado
  final String tipo; // Ejemplo: Indefinido, Temporal
  final String fechaInicio;
  final String fechaFin;
  final String estado;

  Contrato({
    required this.id,
    required this.empleadoId,
    required this.tipo,
    required this.fechaInicio,
    required this.fechaFin,
    required this.estado,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'empleadoId': empleadoId,
      'tipo': tipo,
      'fechaInicio': fechaInicio,
      'fechaFin': fechaFin,
      'estado': estado,
    };
  }

  factory Contrato.fromMap(Map<String, dynamic> map, String docId) {
    return Contrato(
      id: docId,
      empleadoId: map['empleadoId'] ?? '',
      tipo: map['tipo'] ?? '',
      fechaInicio: map['fechaInicio'] ?? '',
      fechaFin: map['fechaFin'] ?? '',
      estado: map['estado'] ?? 'Activo',
    );
  }
}
