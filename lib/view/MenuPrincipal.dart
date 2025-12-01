import 'package:flutter/material.dart';
import 'package:tahoe/theme/tema.dart';
import 'package:tahoe/view/AsesorView.dart';

class MenuPrincipal extends StatelessWidget {
  final int currentIndex;

  const MenuPrincipal({
    super.key,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MiTema.verde,
      appBar: AppBar(
        backgroundColor: MiTema.verde,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: MiTema.crema),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Menú',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            child: _buildUserInfo(),
          ),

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
                        _buildMenuItem(
                          icon: Icons.home,
                          title: 'Inicio',
                          index: 0,
                          context: context,
                        ),
                        _buildMenuItem(
                          icon: Icons.place,
                          title: 'Centros Turísticos',
                          index: 1,
                          context: context,
                        ),
                        _buildMenuItem(
                          icon: Icons.favorite,
                          title: 'Favoritos',
                          index: 2,
                          context: context,
                        ),

                        const SizedBox(height: 20),
                         _buildActionItem(
                          icon: Icons.person,
                         title: 'Mi Perfil',
                         onTap: () {
                          print('navegando a perfril');
                         Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const AsesorViewEditable()),
                          );
                         },
                        ),

                        _buildActionItem(
                          icon: Icons.settings,
                          title: 'Configuración',
                          onTap: () {
                            print('Configuración presionado');
                          },
                        ),
                        _buildActionItem(
                          icon: Icons.help,
                          title: 'Ayuda y Soporte',
                          onTap: () {
                            print('Ayuda presionado');
                          },
                        ),

                        const SizedBox(height: 20),
                        _buildSectionTitle('Sesión'),
                        _buildActionItem(
                          icon: Icons.exit_to_app,
                          title: 'Cerrar Sesión',
                          onTap: () => _showLogoutConfirmation(context),
                          color: Colors.red,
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
      ),
    );
  }

  // ... (los demás métodos _buildUserInfo, _buildSectionTitle, etc. se mantienen igual)
  Widget _buildUserInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: MiTema.crema,
            child: Icon(
              Icons.person,
              size: 35,
              color: MiTema.verde,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nicolas Martinez',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: MiTema.crema,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Turista Mexicano',
                  style: TextStyle(
                    fontSize: 14,
                    color: MiTema.crema.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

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

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required int index,
    required BuildContext context,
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
            color: MiTema.verde.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: MiTema.verde, size: 24),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: index == currentIndex ? FontWeight.bold : FontWeight.normal,
            color: index == currentIndex ? MiTema.verde : Colors.black87,
          ),
        ),
        trailing: index == currentIndex
            ? Icon(Icons.check_circle, color: MiTema.verde)
            : Icon(Icons.chevron_right, color: Colors.grey[400]),
        onTap: () {
          Navigator.pop(context, index);
        },
      ),
    );
  }

  Widget _buildActionItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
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
            color: color ?? Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
        onTap: onTap,
      ),
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: MiTema.verde,
            ),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.red,
            ),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );
  }
}