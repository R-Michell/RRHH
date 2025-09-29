import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/reporte.dart';

class ReporteProvider extends ChangeNotifier {
  final CollectionReference _reportesRef =
      FirebaseFirestore.instance.collection('reportes');

  Stream<List<Reporte>> getReportes() {
    return _reportesRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Reporte.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Future<void> addReporte(Reporte reporte) async {
    await _reportesRef.add(reporte.toMap());
  }

  Future<void> deleteReporte(String id) async {
    await _reportesRef.doc(id).delete();
  }

  Future<void> updateReporte(Reporte reporte) async {
    await _reportesRef.doc(reporte.id).update(reporte.toMap());
  }
}
