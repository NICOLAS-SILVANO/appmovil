import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tahoe/model/Reporte.dart';
import 'package:tahoe/view/lib/ReporteView.dart';
import 'package:tahoe/view/login_view.dart';
import 'package:tahoe/view/inicio_view.dart';
import 'package:tahoe/view/MenuPrincipal.dart';
import 'package:tahoe/view/UserView.dart';
import 'package:tahoe/theme/tema.dart';
import 'package:tahoe/view/RegistroView.dart';
import 'package:tahoe/controller/AuthProvider.dart';
import 'package:tahoe/view/HistoriasFelices.dart';
import 'package:tahoe/view/NewReporte.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'NSM',
        initialRoute: '/',
        routes: {
          '/': (context) => const AuthWrapper(),
          '/login': (context) => const LoginView(title: 'app Tahoe'),
          '/inicio': (context) => const VistaInicio(title: 'P. perdidas'),
          '/AsesorView': (context) => const AsesorViewEditable(),
          '/menuprincipal': (context) => const MenuPrincipal(currentIndex: 0),
          '/registro': (context) => const RegistroView(),
          '/reportes': (context) => const NewReporte(),
          '/PerrosPerdidosView': (context) => const PerrosPerdidosView(),
          '/historias-felices': (context) => const HistoriasFelices(),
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
      ),
    );
  }
}

// Widget que decide a dónde ir según autenticación
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    if (authProvider.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return authProvider.isAuthenticated
        ? const MenuPrincipal(currentIndex: 0)
        : const LoginView(title: 'app Tahoe');
  }
}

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
                  MaterialPageRoute(builder: (context) => const AuthWrapper()),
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
      ),
    );
  }
}