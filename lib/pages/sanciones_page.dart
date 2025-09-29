// lib/pages/sanciones_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/sancion.dart';
import '../providers/sanciones_provider.dart';
import '../providers/empleado_provider.dart';
import '../models/empleado.dart';

class SancionesPage extends StatefulWidget {
  const SancionesPage({super.key});

  @override
  State<SancionesPage> createState() => _SancionesPageState();
}

class _SancionesPageState extends State<SancionesPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController descripcionController = TextEditingController();

  String? empleadoSeleccionadoId;
  String? empleadoSeleccionadoNombre;
  DateTime? fecha;
  String tipo = "Leve";

  @override
  void dispose() {
    descripcionController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha(BuildContext context) async {
    final DateTime? fechaSeleccionada = await showDatePicker(
      context: context,
      initialDate: fecha ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (fechaSeleccionada != null) {
      setState(() => fecha = fechaSeleccionada);
    }
  }

  void _guardarSancion(SancionProvider sancionProvider) {
    if (!_formKey.currentState!.validate()) return;
    if (empleadoSeleccionadoId == null || empleadoSeleccionadoNombre == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione un empleado')),
      );
      return;
    }
    if (fecha == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione la fecha')),
      );
      return;
    }

    final nueva = Sancion(
      id: '',
      empleadoId: empleadoSeleccionadoId!,
      empleadoNombre: empleadoSeleccionadoNombre!,
      descripcion: descripcionController.text.trim(),
      fecha: fecha!,
      tipo: tipo,
    );

    sancionProvider.addSancion(nueva);

    // limpiar formulario
    setState(() {
      empleadoSeleccionadoId = null;
      empleadoSeleccionadoNombre = null;
      descripcionController.clear();
      fecha = null;
      tipo = "Leve";
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sanción añadida correctamente')),
    );
  }

  Future<void> _confirmarEliminar(SancionProvider sancionProvider, String id) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Deseas eliminar esta sanción?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFCF6679)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmado == true) {
      await sancionProvider.deleteSancion(id);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sanción eliminada')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Declara los providers con el tipo correcto ANTES de usarlos
    final sancionProvider = Provider.of<SancionProvider>(context, listen: false);
    final empleadoProvider = Provider.of<EmpleadoProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestión de Sanciones", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF2A5298),
      ),
      body: Row(
        children: [
          // Sidebar KPI
          Container(
            width: 250,
            color: const Color(0xFF1A2E44),
            child: StreamBuilder<List<Sancion>>(
              stream: sancionProvider.getSanciones(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final lista = snapshot.data!;
                return Column(
                  children: [
                    const SizedBox(height: 20),
                    _kpiCard("Total Sanciones", lista.length),
                    _kpiCard("Leves", lista.where((s) => s.tipo == 'Leve').length),
                    _kpiCard("Graves", lista.where((s) => s.tipo == 'Grave').length),
                    _kpiCard("Muy Graves", lista.where((s) => s.tipo == 'Muy Grave').length),
                  ],
                );
              },
            ),
          ),

          // Contenido principal
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Registro de sanciones',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A2E44))),
                  const SizedBox(height: 16),

                  // Formulario
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Dropdown para seleccionar empleados desde Firestore
                        StreamBuilder<List<Empleado>>(
                          stream: empleadoProvider.getEmpleados(),
                          builder: (context, snapshot) {
                            final empleados = snapshot.data ?? [];
                            return DropdownButtonFormField<String>(
                              value: empleadoSeleccionadoId,
                              decoration: InputDecoration(
                                labelText: "Empleado sancionado",
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              items: empleados.map((empleado) {
                                // Asegúrate que tu modelo Empleado tenga la propiedad 'nombreCompleto'
                                final nombre = (empleado.nombreCompleto.isNotEmpty) ? empleado.nombreCompleto : (empleado.nombre ?? 'Sin nombre');
                                return DropdownMenuItem(
                                  value: empleado.id,
                                  child: Text(nombre),
                                );
                              }).toList(),
                              onChanged: (value) {
                                final emp = empleados.firstWhere((e) => e.id == value);
                                setState(() {
                                  empleadoSeleccionadoId = emp.id;
                                  empleadoSeleccionadoNombre = emp.nombreCompleto.isNotEmpty ? emp.nombreCompleto : (emp.nombre ?? '');
                                });
                              },
                              validator: (v) => v == null ? "Seleccione un empleado" : null,
                            );
                          },
                        ),

                        const SizedBox(height: 12),
                        TextFormField(
                          controller: descripcionController,
                          decoration: InputDecoration(
                            labelText: "Descripción",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (value) => value == null || value.trim().isEmpty ? "Requerido" : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => _seleccionarFecha(context),
                                child: InputDecorator(
                                  decoration: InputDecoration(
                                    labelText: 'Fecha',
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: Text(
                                    fecha != null
                                        ? DateFormat('dd/MM/yyyy').format(fecha!)
                                        : 'Seleccionar fecha',
                                    style: TextStyle(color: Colors.grey.shade700),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: tipo,
                          items: const [
                            DropdownMenuItem(value: "Leve", child: Text("Leve")),
                            DropdownMenuItem(value: "Grave", child: Text("Grave")),
                            DropdownMenuItem(value: "Muy Grave", child: Text("Muy Grave")),
                          ],
                          onChanged: (value) => setState(() => tipo = value!),
                          decoration: InputDecoration(
                            labelText: "Tipo de sanción",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => _guardarSancion(sancionProvider),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF6AD55)),
                          child: const Text("Añadir Sanción", style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Text('Lista de sanciones',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A2E44))),
                  const SizedBox(height: 12),

                  // Lista de sanciones (stream)
                  Expanded(
                    child: StreamBuilder<List<Sancion>>(
                      stream: sancionProvider.getSanciones(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                        final sanciones = snapshot.data!;
                        if (sanciones.isEmpty) {
                          return const Center(child: Text('No hay sanciones registradas'));
                        }
                        return ListView.builder(
                          itemCount: sanciones.length,
                          itemBuilder: (context, index) {
                            final s = sanciones[index];
                            return Card(
                              elevation: 4,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              color: s.tipo == 'Leve'
                                  ? Colors.white
                                  : s.tipo == 'Grave'
                                      ? const Color(0xFFFFF0F0)
                                      : const Color(0xFFF0E0E0),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                leading: CircleAvatar(
                                  backgroundColor: const Color(0xFFF6AD55),
                                  child: Text(s.empleadoNombre.isNotEmpty ? s.empleadoNombre[0] : "?",
                                      style: const TextStyle(color: Colors.white)),
                                ),
                                title: Text(s.empleadoNombre, style: const TextStyle(color: Color(0xFF1A2E44))),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Descripción: ${s.descripcion}", style: TextStyle(color: Colors.grey.shade700)),
                                    Text("Fecha: ${DateFormat('dd/MM/yyyy').format(s.fecha)}", style: TextStyle(color: Colors.grey.shade700)),
                                    Text("Tipo: ${s.tipo}", style: TextStyle(color: Colors.grey.shade700)),
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete, color: Color(0xFFCF6679)),
                                  onPressed: () => _confirmarEliminar(sancionProvider, s.id),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFF6AD55),
        onPressed: () => _guardarSancion(sancionProvider),
        child: const Icon(Icons.add, color: Colors.white),
        tooltip: "Añadir sanción",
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
          Text("$valor", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A2E44))),
          const SizedBox(height: 6),
          Text(titulo, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}