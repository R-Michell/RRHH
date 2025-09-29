import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import 'config/firebase_options.dart';
import 'pages/login_page.dart';
import 'pages/dashboard.dart';
import 'routers/app_routes.dart';

// 👇 Importa tus providers
import 'providers/empleado_provider.dart';
import 'providers/contrato_provider.dart';
import 'providers/nomina_provider.dart';
import 'providers/sanciones_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const RRHHApp());
}

class RRHHApp extends StatelessWidget {
  const RRHHApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EmpleadoProvider()),
        ChangeNotifierProvider(create: (_) => ContratoProvider()),
        ChangeNotifierProvider(create: (_) => NominaProvider()),
        ChangeNotifierProvider(create: (_) => SancionProvider()),
      ],
      child: MaterialApp(
        title: 'RRHH',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.orange,
          scaffoldBackgroundColor: const Color(0xFFF9F5F0),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFB46300),
            foregroundColor: Colors.white,
          ),
        ),
        routes: AppRoutes.routes,
        home: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasData) {
              return const DashboardPage();
            }
            return const LoginPage();
          },
        ),
      ),
    );
  }
}