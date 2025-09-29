// lib/providers/contrato_provider.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/contrato.dart';

class ContratoProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Contrato> _contratos = [];
  List<Contrato> get contratos => _contratos;

  Future<void> fetchContratos() async {
    final snapshot = await _firestore.collection('contratos').get();
    _contratos = snapshot.docs
        .map((doc) => Contrato.fromMap(doc.data(), doc.id))
        .toList();
    notifyListeners();
  }

  Future<void> addContrato(Contrato contrato) async {
    final docRef = _firestore.collection('contratos').doc();
    final newContrato = contrato.toMap();
    newContrato['id'] = docRef.id;

    await docRef.set(newContrato);
    _contratos.add(Contrato.fromMap(newContrato, docRef.id));
    notifyListeners();
  }

  Future<void> updateContrato(String id, Contrato contrato) async {
    await _firestore.collection('contratos').doc(id).update(contrato.toMap());
    final index = _contratos.indexWhere((c) => c.id == id);
    if (index != -1) {
      _contratos[index] = contrato;
      notifyListeners();
    }
  }

  Future<void> deleteContrato(String id) async {
    await _firestore.collection('contratos').doc(id).delete();
    _contratos.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}
