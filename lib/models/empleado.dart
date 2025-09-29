// lib/models/empleado.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Empleado {
  final String? id;
  final String nombre;
  final String? apellido;
  final String? ci;
  final String? telefono;
  final String? email;
  final String? direccion;
  final String cargo;
  final String? departamento;
  final String? estado; // "Activo" / "Inactivo"
  final DateTime fechaIngreso;
  final bool activo;

  Empleado({
    this.id,
    required this.nombre,
    this.apellido,
    this.ci,
    this.telefono,
    this.email,
    this.direccion,
    required this.cargo,
    this.departamento,
    this.estado,
    DateTime? fechaIngreso,
    this.activo = true,
  }) : fechaIngreso = fechaIngreso ?? DateTime.now();

  // Serializar para Firestore
  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'apellido': apellido,
      'ci': ci,
      'telefono': telefono,
      'email': email,
      'direccion': direccion,
      'cargo': cargo,
      'departamento': departamento,
      'estado': estado,
      'fechaIngreso': Timestamp.fromDate(fechaIngreso),
      'activo': activo,
    };
  }

  // Deserializar desde Firestore (manejando Timestamp, String, DateTime)
  factory Empleado.fromMap(Map<String, dynamic> map, String id) {
    DateTime _parseDate(dynamic v) {
      if (v == null) return DateTime.now();
      if (v is Timestamp) return v.toDate();
      if (v is DateTime) return v;
      if (v is String) {
        final parsed = DateTime.tryParse(v);
        return parsed ?? DateTime.now();
      }
      if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
      return DateTime.now();
    }

    return Empleado(
      id: id,
      nombre: (map['nombre'] ?? '') as String,
      apellido: map['apellido'] as String?,
      ci: map['ci'] as String?,
      telefono: map['telefono'] as String?,
      email: map['email'] as String?,
      direccion: map['direccion'] as String?,
      cargo: (map['cargo'] ?? '') as String,
      departamento: map['departamento'] as String?,
      estado: map['estado'] as String?,
      fechaIngreso: _parseDate(map['fechaIngreso']),
      activo: (map['activo'] ?? true) as bool,
    );
  }

  Empleado copyWith({
    String? id,
    String? nombre,
    String? apellido,
    String? ci,
    String? telefono,
    String? email,
    String? direccion,
    String? cargo,
    String? departamento,
    String? estado,
    DateTime? fechaIngreso,
    bool? activo,
  }) {
    return Empleado(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      apellido: apellido ?? this.apellido,
      ci: ci ?? this.ci,
      telefono: telefono ?? this.telefono,
      email: email ?? this.email,
      direccion: direccion ?? this.direccion,
      cargo: cargo ?? this.cargo,
      departamento: departamento ?? this.departamento,
      estado: estado ?? this.estado,
      fechaIngreso: fechaIngreso ?? this.fechaIngreso,
      activo: activo ?? this.activo,
    );
  }

  String get nombreCompleto {
    if ((apellido ?? '').trim().isEmpty) return nombre;
    return '$nombre ${apellido ?? ''}';
  }
}
