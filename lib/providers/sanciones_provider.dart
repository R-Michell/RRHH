// lib/providers/sanciones_provider.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/sancion.dart';

class SancionProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Sancion>> getSanciones() {
    return _firestore.collection('sanciones').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Sancion.fromMap(doc.id, doc.data()))
          .toList();
    });
  }  // Cierre agregado aquí si faltaba.

  Future<void> addSancion(Sancion sancion) async {
    await _firestore.collection('sanciones').add(sancion.toMap());
  }

  Future<void> deleteSancion(String id) async {
    await _firestore.collection('sanciones').doc(id).delete();
  }
}