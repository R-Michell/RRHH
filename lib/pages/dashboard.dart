// lib/pages/dashboard_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String _fecha = "";
  String _hora = "";
  Timer? _timer;

  int totalEmpleados = 0;
  int activos = 0;
  int inactivos = 0;
  List<Map<String, dynamic>> ultimosRegistros = [];

  @override
  void initState() {
    super.initState();
    _actualizarFechaHora();
    _timer = Timer.periodic(const Duration(seconds: 60), (timer) {
      _actualizarFechaHora();
    });
    _escucharDatos();
  }

  void _actualizarFechaHora() {
    final ahora = DateTime.now();
    setState(() {
      _fecha = DateFormat("dd/MM/yyyy").format(ahora);
      _hora = DateFormat("HH:mm").format(ahora);
    });
  }

  void _escucharDatos() {
    FirebaseFirestore.instance
        .collection("empleados")
        .orderBy("createdAt", descending: true)
        .snapshots()
        .listen((snapshot) {
      final empleados = snapshot.docs.map((e) => e.data()).toList();

      setState(() {
        totalEmpleados = empleados.length;
        activos = empleados.where((e) => e["estado"] == "Activo").length;
        inactivos = empleados.where((e) => e["estado"] != "Activo").length;

        ultimosRegistros = snapshot.docs.take(5).map((doc) {
          final data = doc.data();
          final fecha = (data["createdAt"] != null)
              ? DateFormat("dd/MM/yyyy - HH:mm")
                  .format((data["createdAt"] as Timestamp).toDate())
              : "Sin fecha";
          return {
            "nombre": data["nombre"] ?? "Sin nombre",
            "detalle": fecha,
          };
        }).toList();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A5298),
        elevation: 4,
        title: const Text(
          "Dashboard RRHH",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 24),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white, size: 24),
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 250,
            color: const Color(0xFF1A2E44),
            child: Column(
              children: [
                const SizedBox(height: 20),
                _accesoCard(Icons.people, "Empleados", "/empleados"),
                _accesoCard(Icons.assignment, "Contrataciones", "/contrataciones"),
                _accesoCard(Icons.payments, "Nómina", "/nomina"),
                _accesoCard(Icons.report_problem, "Sanciones", "/sanciones"),
                _accesoCard(Icons.bar_chart, "Reportes", "/reportes"),
                _accesoCard(Icons.settings, "Configuración", "/configuracion"),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bienvenida
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF5E1),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1A000000),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Bienvenido, Admin",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2A5298),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text("Fecha: $_fecha", style: TextStyle(color: Colors.grey.shade700)),
                            Text("Hora: $_hora", style: TextStyle(color: Colors.grey.shade700)),
                          ],
                        ),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF6AD55),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.person, size: 22, color: Colors.white),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Indicadores
                  const Text(
                    "Indicadores clave",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1A2E44),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    childAspectRatio: 1.3,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 20,
                    children: [
                      _kpiCard("Total Empleados", "$totalEmpleados", Icons.people),
                      _kpiCard("Activos", "$activos", Icons.check_circle),
                      _kpiCard("Inactivos", "$inactivos", Icons.cancel),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Últimos registros
                  const Text(
                    "Últimos registros de empleados",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1A2E44),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Column(
                    children: ultimosRegistros.isEmpty
                        ? [const Text("No hay registros recientes")]
                        : ultimosRegistros
                            .map((r) => _registroItem(r["nombre"], r["detalle"]))
                            .toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Tarjeta acceso rápido
  Widget _accesoCard(IconData icon, String titulo, String ruta) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, ruta),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        color: const Color(0xFF1A2E44),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.white),
            const SizedBox(width: 12),
            Text(
              titulo,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  // Tarjeta KPI
  Widget _kpiCard(String titulo, String valor, IconData icon) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFFAF0), Color(0xFFFFF5E1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Color(0xFFE6E6FA), width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  titulo,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 4),
                Text(
                  valor,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Color(0xFF1A2E44)),
                ),
              ],
            ),
            Icon(icon, size: 24, color: const Color(0xFF2A5298)),
          ],
        ),
      ),
    );
  }

  // Item de registros recientes
  Widget _registroItem(String nombre, String detalle) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const Icon(Icons.person, color: Color(0xFFF6AD55), size: 28),
        title: Text(nombre, style: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF1A2E44))),
        subtitle: Text(detalle, style: TextStyle(color: Colors.grey.shade600)),
      ),
    );
  }
}
