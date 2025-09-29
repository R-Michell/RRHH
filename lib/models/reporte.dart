class Reporte {
  final String id;
  final String titulo;
  final String descripcion;
  final DateTime fecha;

  Reporte({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.fecha,
  });

  // Para convertir de Firestore a objeto
  factory Reporte.fromMap(Map<String, dynamic> data, String documentId) {
    return Reporte(
      id: documentId,
      titulo: data['titulo'] ?? '',
      descripcion: data['descripcion'] ?? '',
      fecha: (data['fecha'] as Timestamp).toDate(),
    );
  }

  // Para guardar en Firestore
  Map<String, dynamic> toMap() {
    return {
      'titulo': titulo,
      'descripcion': descripcion,
      'fecha': fecha,
    };
  }
}
