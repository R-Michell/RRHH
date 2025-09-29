// lib/pages/empleados_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EmpleadosPage extends StatefulWidget {
  const EmpleadosPage({Key? key}) : super(key: key);

  @override
  State<EmpleadosPage> createState() => _EmpleadosPageState();
}

class _EmpleadosPageState extends State<EmpleadosPage> {
  final CollectionReference<Map<String, dynamic>> empleadosRef =
      FirebaseFirestore.instance.collection('empleados');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text("Gestión de Empleados", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: const Color(0xFF2A5298),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Función búsqueda pendiente")),
              );
            },
          ),
        ],
      ),
      body: Row(
        children: [
          // Sidebar (KPIs)
          Container(
            width: 250,
            color: const Color(0xFF1A2E44),
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: empleadosRef.snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                      child: Padding(
                    padding: EdgeInsets.only(top: 24.0),
                    child: CircularProgressIndicator(color: Colors.white),
                  ));
                }

                final docs = snapshot.data!.docs;
                final total = docs.length;
                final activos =
                    docs.where((e) => (e.data()['estado'] ?? 'Inactivo') == 'Activo').length;
                final inactivos = total - activos;

                return Column(
                  children: [
                    const SizedBox(height: 20),
                    _kpiCard("Total", total),
                    _kpiCard("Activos", activos),
                    _kpiCard("Inactivos", inactivos),
                  ],
                );
              },
            ),
          ),

          // Listado principal
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: empleadosRef.orderBy('nombre').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;

                  if (docs.isEmpty) return _emptyState();

                  return ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data();
                      final nombre = (data['nombre'] ?? '') as String;
                      final cargo = (data['cargo'] ?? '') as String;
                      final estado = (data['estado'] ?? 'Inactivo') as String;
                      final isActivo = estado == 'Activo';

                      return Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        margin: const EdgeInsets.symmetric(vertical: 12),
                        color: isActivo ? Colors.white : const Color(0xFFFFF0F0),
                        child: ListTile(
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFFF6AD55),
                            child: Text(
                              nombre.isNotEmpty ? nombre[0] : '?',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(nombre, style: const TextStyle(color: Color(0xFF1A2E44))),
                          subtitle: Text("$cargo • $estado",
                              style: TextStyle(color: Colors.grey.shade700)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Color(0xFF2A5298)),
                                onPressed: () => _mostrarFormularioEmpleado(
                                  id: doc.id,
                                  data: data,
                                ),
                                tooltip: "Editar",
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Color(0xFFCF6679)),
                                onPressed: () => _confirmarEliminar(doc.id, nombre),
                                tooltip: "Eliminar",
                              ),
                            ],
                          ),
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Detalle: $nombre")),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFF6AD55),
        onPressed: () => _mostrarFormularioEmpleado(),
        child: const Icon(Icons.add, color: Colors.white),
        tooltip: "Agregar nuevo empleado",
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.people_outline, size: 80, color: Color(0xFF2A5298)),
          const SizedBox(height: 12),
          const Text("No hay empleados aún",
              style: TextStyle(fontSize: 18, color: Color(0xFF1A2E44))),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text("Agregar empleado"),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF6AD55)),
            onPressed: () => _mostrarFormularioEmpleado(),
          ),
        ],
      ),
    );
  }

  Future<void> _mostrarFormularioEmpleado({
    String? id,
    Map<String, dynamic>? data,
  }) async {
    final bool isEdit = id != null && data != null;

    final _formKey = GlobalKey<FormState>();
    final TextEditingController nombreCtrl =
        TextEditingController(text: data != null ? (data['nombre'] ?? '') as String : '');
    final TextEditingController cargoCtrl =
        TextEditingController(text: data != null ? (data['cargo'] ?? '') as String : '');
    String estado = data != null ? (data['estado'] ?? 'Activo') as String : 'Activo';

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(isEdit ? "Editar empleado" : "Nuevo empleado",
            style: const TextStyle(color: Color(0xFF1A2E44))),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nombreCtrl,
                  decoration: InputDecoration(
                    labelText: "Nombre completo",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "Ingrese el nombre" : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: cargoCtrl,
                  decoration: InputDecoration(
                    labelText: "Cargo / Puesto",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "Ingrese el cargo" : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: estado,
                  items: const [
                    DropdownMenuItem(value: "Activo", child: Text("Activo")),
                    DropdownMenuItem(value: "Inactivo", child: Text("Inactivo")),
                  ],
                  onChanged: (v) => estado = v ?? "Activo",
                  decoration: InputDecoration(
                    labelText: "Estado",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text("Cancelar", style: TextStyle(color: Color(0xFFF6AD55))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF6AD55)),
            onPressed: () async {
              if (!_formKey.currentState!.validate()) return;
              final nombre = nombreCtrl.text.trim();
              final cargo = cargoCtrl.text.trim();

              final empleado = <String, dynamic>{
                "nombre": nombre,
                "cargo": cargo,
                "estado": estado,
                "updatedAt": FieldValue.serverTimestamp(),
              };

              if (isEdit) {
                await empleadosRef.doc(id).update(empleado);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Empleado actualizado")),
                );
              } else {
                final docRef = empleadosRef.doc(); // genera id
                empleado['createdAt'] = FieldValue.serverTimestamp();
                empleado['id'] = docRef.id;
                await docRef.set(empleado);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Empleado agregado")),
                );
              }

              Navigator.of(context).pop();
            },
            child: Text(isEdit ? "Guardar" : "Crear",
                style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmarEliminar(String id, String nombre) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmar eliminación", style: TextStyle(color: Color(0xFF1A2E44))),
        content: Text("¿Eliminar a $nombre? Esta acción no se puede deshacer."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Cancelar", style: TextStyle(color: Color(0xFFF6AD55))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFCF6679)),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Eliminar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await empleadosRef.doc(id).delete();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Empleado eliminado")));
    }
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
