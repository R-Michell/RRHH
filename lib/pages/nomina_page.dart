import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/nomina.dart';
import '../providers/nomina_provider.dart';
import '../providers/empleado_provider.dart';
import '../models/empleado.dart';

class NominaPage extends StatefulWidget {
  const NominaPage({super.key});

  @override
  State<NominaPage> createState() => _NominaPageState();
}

class _NominaPageState extends State<NominaPage> {
  final NominaProvider _nominaProvider = NominaProvider();
  final EmpleadoProvider _empleadoProvider = EmpleadoProvider();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestión de Nómina", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF2A5298),
      ),
      body: Row(
        children: [
          Container(
            width: 250,
            color: const Color(0xFF1A2E44),
            child: StreamBuilder<List<Nomina>>(
              stream: _nominaProvider.getNominas(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final nominas = snapshot.data!;
                return Column(
                  children: [
                    const SizedBox(height: 20),
                    _kpiCard("Total Pagos", nominas.length),
                    _kpiCard("Pendientes",
                        nominas.where((n) => n.estado == "Pendiente").length),
                    _kpiCard("Pagados",
                        nominas.where((n) => n.estado == "Pagado").length),
                  ],
                );
              },
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: StreamBuilder<List<Nomina>>(
                stream: _nominaProvider.getNominas(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final nominas = snapshot.data!;
                  if (nominas.isEmpty) {
                    return _emptyState();
                  }
                  return _listadoPagos(nominas);
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFF6AD55),
        onPressed: () => _mostrarFormularioPago(context),
        child: const Icon(Icons.add, color: Colors.white),
        tooltip: "Agregar nuevo pago",
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.payments_outlined, size: 80, color: Color(0xFF2A5298)),
          const SizedBox(height: 12),
          const Text("No hay pagos registrados",
              style: TextStyle(fontSize: 18, color: Color(0xFF1A2E44))),
        ],
      ),
    );
  }

  Widget _listadoPagos(List<Nomina> nominas) {
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: nominas.length,
      itemBuilder: (context, index) {
        final pago = nominas[index];
        final isPagado = pago.estado == "Pagado";
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.symmetric(vertical: 12),
          color: isPagado ? const Color(0xFFE6F3E6) : Colors.white,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFF6AD55),
              child: Text(pago.empleadoNombre.isNotEmpty ? pago.empleadoNombre[0] : "?",
                  style: const TextStyle(color: Colors.white)),
            ),
            title: Text("${pago.empleadoNombre} - Bs ${pago.monto.toStringAsFixed(2)}",
                style: const TextStyle(color: Color(0xFF1A2E44))),
            subtitle: Text(
                "Fecha: ${DateFormat("dd/MM/yyyy").format(pago.fecha)} | Estado: ${pago.estado}",
                style: TextStyle(color: Colors.grey.shade700)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Color(0xFF2A5298)),
                  onPressed: () => _mostrarFormularioPago(context, nomina: pago),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Color(0xFFCF6679)),
                  onPressed: () => _confirmarEliminar(pago),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _mostrarFormularioPago(BuildContext parentContext, {Nomina? nomina}) {
    final formKey = GlobalKey<FormState>();
    final montoCtrl = TextEditingController(text: nomina?.monto.toString() ?? "");
    DateTime? fechaLocal = nomina?.fecha;
    String estadoLocal = nomina?.estado ?? "Pendiente";
    String? empleadoSeleccionadoId;
    String? empleadoSeleccionadoNombre;

    showDialog(
      context: parentContext,
      builder: (context) => AlertDialog(
        title: Text(nomina != null ? "Editar Pago" : "Añadir Pago"),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StreamBuilder<List<Empleado>>(
                  stream: _empleadoProvider.getEmpleados(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const CircularProgressIndicator();
                    final empleados = snapshot.data!;
                    return DropdownButtonFormField<String>(
                      value: nomina?.empleadoId.isNotEmpty == true ? nomina!.empleadoId : null,
                      items: empleados.map((e) {
                        return DropdownMenuItem(
                          value: e.id,
                          child: Text(e.nombreCompleto),
                        );
                      }).toList(),
                      onChanged: (valor) {
                        final empleado = empleados.firstWhere((e) => e.id == valor);
                        empleadoSeleccionadoId = empleado.id;
                        empleadoSeleccionadoNombre = empleado.nombreCompleto;
                      },
                      decoration: const InputDecoration(labelText: "Empleado"),
                      validator: (value) => value == null ? "Seleccione un empleado" : null,
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: montoCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Monto (Bs)"),
                  validator: (value) {
                    if (value == null || value.isEmpty) return "Ingrese el monto";
                    final monto = double.tryParse(value);
                    if (monto == null || monto <= 0) return "Monto inválido";
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final fechaSeleccionada = await showDatePicker(
                      context: context,
                      initialDate: fechaLocal ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (fechaSeleccionada != null) {
                      setState(() => fechaLocal = fechaSeleccionada);
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: "Fecha"),
                    child: Text(
                      fechaLocal == null
                          ? "Seleccione fecha"
                          : DateFormat("dd/MM/yyyy").format(fechaLocal!),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: estadoLocal,
                  items: ["Pendiente", "Pagado"].map((estado) {
                    return DropdownMenuItem(value: estado, child: Text(estado));
                  }).toList(),
                  onChanged: (valor) => estadoLocal = valor!,
                  decoration: const InputDecoration(labelText: "Estado"),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate() || fechaLocal == null) return;
              final nuevo = Nomina(
                id: nomina?.id ?? '',
                empleadoId: empleadoSeleccionadoId ?? nomina?.empleadoId ?? '',
                empleadoNombre: empleadoSeleccionadoNombre ?? nomina?.empleadoNombre ?? '',
                monto: double.parse(montoCtrl.text),
                fecha: fechaLocal!,
                estado: estadoLocal,
              );
              if (nomina == null) {
                await _nominaProvider.addNomina(nuevo);
              } else {
                await _nominaProvider.updateNomina(nomina.id, nuevo);
              }
              Navigator.pop(context);
            },
            child: Text(nomina == null ? "Añadir" : "Guardar"),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmarEliminar(Nomina nomina) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmar eliminación"),
        content: Text("¿Eliminar el pago de ${nomina.empleadoNombre}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancelar")),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFCF6679)),
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _nominaProvider.deleteNomina(nomina.id);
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
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A2E44)),
          ),
          const SizedBox(height: 6),
          Text(titulo, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}
