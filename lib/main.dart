// main.dart

import 'package:tahoe/view/login_view.dart';
import 'package:tahoe/view/inicio_view.dart';
import 'package:tahoe/view/MenuPrincipal.dart';
import 'package:flutter/material.dart';
import 'package:tahoe/view/AsesorView.dart';
import 'package:tahoe/theme/tema.dart'; // Asumiendo que MiTema está aquí

// 🚨 CORRECCIÓN CLAVE: Función main debe ser async para inicializar plugins
void main() async {
  // 1. Inicializa los bindings de Flutter.
  // Esto es OBLIGATORIO para usar plugins nativos (como sqflite) antes de runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Aquí podrías añadir cualquier otra inicialización asíncrona (ej: Firebase, DB)
  // await ZonasArqueologicasDatabase().initDatabase(); // Opcional si quieres inicializar la DB aquí.

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NSM',
      // Mantener initialRoute '/login'
      initialRoute: '/login',
      routes: {
        // La ruta '/' es típicamente el home, pero en tu caso, '/login' es el punto de inicio.
        '/': (context) => const LoginView(title: 'app Tahoe'),
        '/inicio': (context) => const VistaInicio(title: 'Tahoe'),
        '/login': (context) => const LoginView(title: 'app Tahoe'),
        '/AsesorView': (context) => const AsesorViewEditable(),
        '/menuprincipal': (context) => const MenuPrincipal(currentIndex: 0),
        // Si tienes la vista de zonas arqueológicas, añádela aquí:
        // '/zonas': (context) => const ZonasArqueologicasView(),
      },
      onUnknownRoute: (RouteSettings settings) {
        return MaterialPageRoute(
          builder: (context) => const ErrorScreen(),
        );
      },
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ----------------------------------------------------------------------
// ErrorScreen (sin cambios, ya que estaba correcto)
// ----------------------------------------------------------------------

class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
        backgroundColor: MiTema.verde,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
            color: Color.fromARGB(255, 139, 96, 100),
            ),
            const SizedBox(height: 20),
            const Text(
              'Página no encontrada',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'La ruta solicitada no existe.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const MenuPrincipal(currentIndex: 0)),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
              ),
              child: const Text('Volver al Inicio', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      )
    );
  }
}