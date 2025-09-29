import 'package:flutter/material.dart';

// Importa las páginas aquí (ajusta rutas si tus archivos están en otra carpeta)
import '../pages/login_page.dart';
import '../pages/dashboard.dart';        // importante: importar dashboard
import '../pages/empleados_page.dart';
import '../pages/contrataciones_page.dart';
import '../pages/nomina_page.dart';
import '../pages/sanciones_page.dart';
import '../pages/reportes_page.dart';

class AppRoutes {
  static const initialRoute = '/login';

  static final routes = <String, WidgetBuilder>{
    '/login': (context) => const LoginPage(),
    '/dashboard': (context) => const DashboardPage(),  // ✅ añadida
    '/empleados': (context) => const EmpleadosPage(),
    '/contrataciones': (context) => const ContratacionesPage(),
    '/nomina': (context) => const NominaPage(),
    '/sanciones': (context) => const SancionesPage(),
    '/reportes': (context) => const ReportesPage(),
  };
}
