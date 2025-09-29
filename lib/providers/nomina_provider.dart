import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/nomina.dart';

class NominaProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Nomina>> getNominas() {
    return _firestore.collection('nominas').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Nomina.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<void> addNomina(Nomina nomina) async {
    await _firestore.collection('nominas').add(nomina.toMap());
    notifyListeners();
  }

  Future<void> updateNomina(String id, Nomina nomina) async {
    await _firestore.collection('nominas').doc(id).update(nomina.toMap());
    notifyListeners();
  }

  Future<void> deleteNomina(String id) async {
    await _firestore.collection('nominas').doc(id).delete();
    notifyListeners();
  }
}
