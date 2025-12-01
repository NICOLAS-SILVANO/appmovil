import 'package:tahoe/theme/tema.dart';
import 'package:tahoe/view/guias.dart';
import 'package:tahoe/view/lib/zonas_arqueologicas_view.dart';
import 'package:tahoe/view/rios.dart';
import 'package:tahoe/view/playas.dart';
import 'package:tahoe/view/pueblos_magicos.dart'; // ✅ NOMBRE CORRECTO
import 'package:tahoe/view/servicios.dart';
import 'package:flutter/material.dart';


class Centros extends StatelessWidget {
  const Centros ({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Centros'),
        backgroundColor: MiTema.verde,

        automaticallyImplyLeading: false,
       // toolbarHeight: kToolbarHeight,

      ),

      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _tarjetaCategoria(
              context,
              'Zonas Arqueológicas',
              Icons.architecture,
              Colors.orange,
              const ZonasArqueologicasView(), // ✅ CLASE EXISTENTE
            ),
            _tarjetaCategoria(
              context,
              'Ríos',
              Icons.water,
              Colors.blue,
              const Rios(), // ✅ CLASE EXISTENTE
            ),
            _tarjetaCategoria(
              context,
              'Playas',
              Icons.beach_access,
              Colors.teal,
              const Playas(), // ✅ CLASE EXISTENTE
            ),
            _tarjetaCategoria(
              context,
              'Pueblos Mágicos',
              Icons.account_balance,
              Colors.purple,
              const PueblosMagicos(), // ✅ NOMBRE CORREGIDO
            ),
            _tarjetaCategoria(
              context,
              'Guías',
              Icons.tour,
              Colors.green,
              const Guias(), // ✅ CLASE EXISTENTE
            ),
            _tarjetaCategoria(
              context,
              'Servicios',
              Icons.miscellaneous_services,
              Colors.red,
              const Servicios(), // ✅ CLASE EXISTENTE
            ),
          ],
        ),
      ),
    );
  }
}

  Widget _tarjetaCategoria(
    BuildContext context,
    String titulo,
    IconData icono,
    Color color,
    Widget paginaDestino,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => paginaDestino),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icono,
                  color: color,
                  size: 32,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
