import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/empleado.dart';

class EmpleadoProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Empleado>> getEmpleados() {
    return _firestore.collection('empleados').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Empleado.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<void> addEmpleado(Empleado empleado) async {
    await _firestore.collection('empleados').add(empleado.toMap());
    notifyListeners();
  }

  Future<void> updateEmpleado(String id, Empleado empleado) async {
    await _firestore.collection('empleados').doc(id).update(empleado.toMap());
    notifyListeners();
  }

  Future<void> deleteEmpleado(String id) async {
    await _firestore.collection('empleados').doc(id).delete();
    notifyListeners();
  }
}

