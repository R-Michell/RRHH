// lib/pages/contrataciones_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ContratacionesPage extends StatefulWidget {
  const ContratacionesPage({super.key});

  @override
  State<ContratacionesPage> createState() => _ContratacionesPageState();
}

class _ContratacionesPageState extends State<ContratacionesPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // === KPIs con Firestore ===
  int contratosActivos(List<Map<String, dynamic>> contratos) {
    final ahora = DateTime.now();
    return contratos
        .where((c) =>
            (c["fechaInicio"] as DateTime).isBefore(ahora) &&
            (c["fechaFin"] as DateTime).isAfter(ahora))
        .length;
  }

  int contratosVencidos(List<Map<String, dynamic>> contratos) {
    final ahora = DateTime.now();
    return contratos
        .where((c) => (c["fechaFin"] as DateTime).isBefore(ahora))
        .length;
  }

  int contratosPorVencer(List<Map<String, dynamic>> contratos) {
    final ahora = DateTime.now();
    return contratos.where((c) {
      final diasRestantes =
          (c["fechaFin"] as DateTime).difference(ahora).inDays;
      return diasRestantes > 0 && diasRestantes <= 30;
    }).length;
  }

  // === Guardar contrato ===
  Future<void> _guardarContrato(Map<String, dynamic> contrato,
      {String? id}) async {
    final data = {
      "empleado": contrato["empleado"],
      "cargo": contrato["cargo"],
      "salario": contrato["salario"],
      "fechaInicio": contrato["fechaInicio"],
      "fechaFin": contrato["fechaFin"],
    };

    if (id == null) {
      await _firestore.collection("contratos").add(data);
    } else {
      await _firestore.collection("contratos").doc(id).update(data);
    }
  }

  // === Eliminar contrato ===
  Future<void> _eliminarContrato(String id) async {
    await _firestore.collection("contratos").doc(id).delete();
  }

  void _mostrarFormulario(
      {Map<String, dynamic>? contratoExistente, String? id}) {
    final empleadoCtrl =
        TextEditingController(text: contratoExistente?["empleado"] ?? "");
    final cargoCtrl =
        TextEditingController(text: contratoExistente?["cargo"] ?? "");
    final salarioCtrl =
        TextEditingController(text: contratoExistente?["salario"]?.toString() ?? "");

    DateTime? fechaInicio = contratoExistente?["fechaInicio"];
    DateTime? fechaFin = contratoExistente?["fechaFin"];

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(
            contratoExistente == null ? "Nuevo Contrato" : "Editar Contrato",
            style: const TextStyle(color: Color(0xFF1A2E44))),
        content: StatefulBuilder(
          builder: (context, setState) => Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TextFormField(
                    controller: empleadoCtrl,
                    decoration: InputDecoration(
                      labelText: "Empleado",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? "Ingrese empleado" : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: cargoCtrl,
                    decoration: InputDecoration(
                      labelText: "Cargo",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? "Ingrese cargo" : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: salarioCtrl,
                    decoration: InputDecoration(
                      labelText: "Salario (Bs)",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.isEmpty) return "Ingrese salario";
                      final salario =
                          double.tryParse(v.replaceAll(',', '.'));
                      if (salario == null) return "Número inválido";
                      if (salario < 1500 || salario > 5000) {
                        return "Salario entre 1500 y 5000 Bs";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: fechaInicio ?? DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) setState(() => fechaInicio = picked);
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: "Fecha Inicio",
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(
                              fechaInicio == null
                                  ? "Seleccione fecha"
                                  : DateFormat('dd/MM/yyyy').format(fechaInicio!),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: fechaFin ?? (fechaInicio ?? DateTime.now()),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) setState(() => fechaFin = picked);
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: "Fecha Fin",
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(
                              fechaFin == null
                                  ? "Seleccione fecha"
                                  : DateFormat('dd/MM/yyyy').format(fechaFin!),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cancelar",
                style: TextStyle(color: Color(0xFFF6AD55))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF6AD55)),
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              if (fechaInicio == null || fechaFin == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Seleccione fechas")));
                return;
              }
              if (fechaFin!.isBefore(fechaInicio!)) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Fecha fin inválida")));
                return;
              }

              final salario = double.parse(
                  salarioCtrl.text.replaceAll(',', '.'));
              final nuevoContrato = {
                "empleado": empleadoCtrl.text.trim(),
                "cargo": cargoCtrl.text.trim(),
                "salario": salario,
                "fechaInicio": fechaInicio,
                "fechaFin": fechaFin,
              };

              await _guardarContrato(nuevoContrato, id: id);

              if (mounted) Navigator.pop(dialogContext);
            },
            child:
                const Text("Guardar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Contrataciones", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF2A5298),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection("contratos").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _sinContratos();
          }

          final contratos = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return {
              "id": doc.id,
              "empleado": data["empleado"],
              "cargo": data["cargo"],
              "salario": data["salario"],
              "fechaInicio": (data["fechaInicio"] as Timestamp).toDate(),
              "fechaFin": (data["fechaFin"] as Timestamp).toDate(),
            };
          }).toList();

          return Row(
            children: [
              // Sidebar KPIs
              Container(
                width: 250,
                color: const Color(0xFF1A2E44),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    _kpiCard("Total", contratos.length),
                    _kpiCard("Activos", contratosActivos(contratos)),
                    _kpiCard("Por vencer (30d)", contratosPorVencer(contratos)),
                    _kpiCard("Vencidos", contratosVencidos(contratos)),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: ListView.builder(
                    itemCount: contratos.length,
                    itemBuilder: (context, index) {
                      final c = contratos[index];
                      final inicio = c["fechaInicio"] as DateTime;
                      final fin = c["fechaFin"] as DateTime;
                      final salario = c["salario"] as double;
                      return Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFFF6AD55),
                            child: Text(c["empleado"][0],
                                style: const TextStyle(color: Colors.white)),
                          ),
                          title: Text("${c['empleado']} — ${c['cargo']}",
                              style: const TextStyle(color: Color(0xFF1A2E44))),
                          subtitle: Text(
                            "Inicio: ${DateFormat('dd/MM/yyyy').format(inicio)}  |  Fin: ${DateFormat('dd/MM/yyyy').format(fin)}\nSalario: ${salario.toStringAsFixed(2)} Bs",
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Color(0xFF2A5298)),
                                onPressed: () => _mostrarFormulario(
                                  contratoExistente: c,
                                  id: c["id"],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Color(0xFFCF6679)),
                                onPressed: () => _eliminarContrato(c["id"]),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormulario(),
        backgroundColor: const Color(0xFFF6AD55),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _sinContratos() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.assignment, size: 80, color: Color(0xFF2A5298)),
          const SizedBox(height: 12),
          const Text("No hay contratos registrados",
              style: TextStyle(color: Color(0xFF1A2E44))),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text("Nuevo contrato"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF6AD55),
            ),
            onPressed: () => _mostrarFormulario(),
          ),
        ],
      ),
    );
  }

  Widget _kpiCard(String titulo, int valor) {
    return Container(
      width: 200,
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFAF0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE6E6FA), width: 2),
      ),
      child: Column(
        children: [
          Text(
            "$valor",
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A2E44),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
