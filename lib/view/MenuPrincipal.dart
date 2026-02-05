import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tahoe/controller/AuthController.dart';
import 'package:tahoe/theme/tema.dart';
import 'package:tahoe/view/UserView.dart';
import 'package:tahoe/controller/AuthProvider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tahoe/view/inicio_view.dart';
import 'package:tahoe/view/lib/ReporteView.dart';
import 'package:tahoe/view/login_view.dart';
import 'package:tahoe/view/HistoriasFelices.dart';


class MenuPrincipal extends StatelessWidget {
  final int currentIndex;

  const MenuPrincipal({
    super.key,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Cuando presionan el botón físico de regreso o deslizan desde MenuPrincipal
        _irAlHome(context);
        return false; // Evita el comportamiento por defecto
      },
      child: Scaffold(
        backgroundColor: MiTema.verde,
        appBar: AppBar(
          backgroundColor: MiTema.verde,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: MiTema.crema),
            onPressed: () {
              // Desde MenuPrincipal, la flecha va al Home
              _irAlHome(context);
            },
          ),
          title: const Text(
            'Menú',
            style: TextStyle(color: Colors.white),
          ),
        ),
        body: Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            return Column(
              children: [
                // Encabezado con información del usuario
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  child: authProvider.isAuthenticated
                      ? _buildUserInfo(authProvider)
                      : _buildLoginPrompt(context),
                ),

                // Contenido del menú
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),

                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            children: [
                              _buildSectionTitle('Navegación Principal'),

                              // _buildMenuCard(
                              //   icon: Icons.home,
                              //   title: 'Inicio',
                              //   onTap: () => _handleMenuTap(0, context, authProvider.isAuthenticated),
                              //   isSelected: currentIndex == 0,
                              // ),

                              _buildMenuCard(
                                icon: Icons.pets_rounded,
                                title: 'Reportes',
                                onTap: () => _handleMenuTap(0, context, authProvider.isAuthenticated),
                                isSelected: currentIndex == 0,
                              ),

                              _buildMenuCard(
                                icon: Icons.favorite,
                                title: 'H. Felices',
                                onTap: () => _handleMenuTap(1, context, authProvider.isAuthenticated),
                                isSelected: currentIndex == 1,
                              ),

                              const SizedBox(height: 20),

                              // Opciones solo para usuarios autenticados
                              if (authProvider.isAuthenticated) ...[
                                _buildMenuCard(
                                  icon: Icons.person,
                                  title: 'Mi Perfil',
                                  onTap: () => _navigateToProfile(context),
                                ),
                                _buildMenuCard(
                                  icon: Icons.help,
                                  title: 'Ayuda y Soporte',
                                  onTap: () => _handleMenuTap(2, context, authProvider.isAuthenticated),
                                ),
                              ],

                              const SizedBox(height: 20),
                              _buildSectionTitle('Sesión'),

                              _buildMenuCard(
                                icon: authProvider.isAuthenticated
                                    ? Icons.exit_to_app
                                    : Icons.login,
                                title: authProvider.isAuthenticated
                                    ? 'Cerrar Sesión'
                                    : 'Iniciar Sesión',
                                onTap: () => authProvider.isAuthenticated
                                    ? _showLogoutConfirmation(context, authProvider)
                                    : _navigateToLogin(context),
                                color: authProvider.isAuthenticated
                                    ? Colors.red
                                    : MiTema.verde,
                              ),

                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Ir al Home (VistaInicio)
  void _irAlHome(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => VistaInicio(title: 'VistaInicio'),
      ),
    );
  }

  // Widget para cada item del menú
  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isSelected = false,
    Color? color,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (color ?? MiTema.verde).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color ?? MiTema.verde, size: 24),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            color: color ?? (isSelected ? MiTema.verde : Colors.black87),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        trailing: isSelected
            ? Icon(Icons.check_circle, color: MiTema.verde)
            : Icon(Icons.chevron_right, color: Colors.grey[400]),
        onTap: onTap,
      ),
    );
  }

  // Navegar a Perfil - SIN envolver en otro Scaffold
  Future<void> _navigateToProfile(BuildContext context) async {
    // Cerrar el menú
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }

    // Navegar directamente al perfil
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WillPopScope(
          onWillPop: () async {
            // Cuando deslicen desde Perfil, regresar al MenuPrincipal
            Navigator.of(context).pop();
            return false;
          },
          child: const AsesorViewEditable(),
        ),
      ),
    );
  }

  // Manejar toque en opciones de menú
  void _handleMenuTap(int index, BuildContext context, bool isAuthenticated) {
    // Cerrar el menú primero
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }

    if (!isAuthenticated) {
      // Esperar un poco antes de mostrar el diálogo
      Future.delayed(const Duration(milliseconds: 100), () {
        _showLoginRequiredDialog(context);
      });
      return;
    }

    // Navegar según la opción seleccionada
    switch (index) {
      // case 0: // Inicio
      //   _navigateToInicio(context);
      //   break;
      case 0: // Reportes
        _navigateToReportes(context);
        break;
      case 1: // H. Felices
        _navigateToHistoriasFelices(context);
        break;
      case 2: // Ayuda y Soporte - NO EXISTE
        _mostrarAdvertenciaDesarrollo(context, 'Ayuda y Soporte');
        break;
    }
  }

  // Navegar a Inicio - SIN envolver en otro Scaffold
  void _navigateToInicio(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WillPopScope(
          onWillPop: () async {
            // Cuando deslicen desde Inicio, regresar al MenuPrincipal
            Navigator.of(context).pop();
            return false;
          },
          child: const VistaInicio(title: 'P. perdidas'),
        ),
      ),
    );
  }

  // Navegar a Reportes - SIN envolver en otro Scaffold
   // Navegar a Reportes (ahora a PerrosPerdidosView) - SIN envolver en otro Scaffold
  void _navigateToReportes(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WillPopScope(
          onWillPop: () async {
            // Cuando deslicen desde Reportes/Perros Perdidos, regresar al MenuPrincipal
            Navigator.of(context).pop();
            return false;
          },
          child: PerrosPerdidosView(), // ¡CAMBIA ESTO!
        ),
      ),
    );
  }

  // Navegar a Historias Felices - SIN envolver en otro Scaffold
  void _navigateToHistoriasFelices(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WillPopScope(
          onWillPop: () async {
            // Cuando deslicen desde Historias Felices, regresar al MenuPrincipal
            Navigator.of(context).pop();
            return false;
          },
          child: const HistoriasFelices(),
        ),
      ),
    );
  }

  // Mostrar advertencia para pantallas EN DESARROLLO
  void _mostrarAdvertenciaDesarrollo(BuildContext context, String pantallaNombre) {
    // Mostrar snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.build, color: Colors.white),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                '$pantallaNombre - En desarrollo',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.orange[800],
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  // Widget para información del usuario
// Widget para información del usuario
Widget _buildUserInfo(AuthProvider authProvider) {
  return FutureBuilder<Map<String, String?>>(
    future: _getUserData(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(
          child: CircularProgressIndicator(color: Colors.white),
        );
      }

      final userData = snapshot.data ?? {};
      final nombre = userData['nombre'] ?? 'Usuario';
      final username = userData['username'] ?? '';
      final email = userData['email'] ?? 'usuario@email.com';

      return Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: MiTema.crema,
            child: Icon(
              Icons.person,
              size: 50,
              color: MiTema.verde,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            nombre,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (username.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '@$username',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              email,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ),
        ],
      );
    },
  );
}

// Obtener datos del usuario desde SharedPreferences
Future<Map<String, String?>> _getUserData() async {
  try {
    // ✅ Usa el método nuevo de AuthController
    return await AuthController.getCurrentUserData();
  } catch (e) {
    print('Error obteniendo datos de usuario: $e');
    return {};
  }
}

  // Widget para cuando no hay sesión
  Widget _buildLoginPrompt(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: MiTema.crema,
          child: Icon(
            Icons.person_outline,
            size: 50,
            color: MiTema.verde,
          ),
        ),
        const SizedBox(height: 15),
        Text(
          'Inicia sesión para acceder',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 15),
        ElevatedButton(
          onPressed: () => _navigateToLogin(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: MiTema.crema,
            foregroundColor: MiTema.verde,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
          ),
          child: const Text('Iniciar Sesión'),
        ),
      ],
    );
  }

  // Navegar a login
  void _navigateToLogin(BuildContext context) {
    // Navegar a login (limpiar todo el stack)
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const LoginView(title: 'app Tahoe'),
      ),
      (route) => false,
    );
  }

  // Mostrar diálogo cuando se requiere login
  void _showLoginRequiredDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sesión requerida'),
        content: const Text('Debes iniciar sesión para acceder a esta sección.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToLogin(context);
            },
            child: const Text('Iniciar Sesión'),
          ),
        ],
      ),
    );
  }

  // Confirmación para cerrar sesión
  void _showLogoutConfirmation(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Cerrar diálogo

              // Cerrar sesión
              await authProvider.logout();

              // Redirigir al login (limpiar todo el stack)
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const LoginView(title: 'app Tahoe'),
                ),
                (route) => false,
              );
            },
            child: const Text(
              'Cerrar Sesión',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  // Widget para títulos de sección
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.grey[600],
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}