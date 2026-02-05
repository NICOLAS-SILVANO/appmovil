import 'package:tahoe/model/ListHistoriasF.dart';
import 'package:tahoe/theme/tema.dart';
import 'package:tahoe/view/lib/ReporteView.dart';
import 'package:tahoe/view/HistoriasFelices.dart';
import 'package:tahoe/view/pueblos_magicos.dart';
import 'package:flutter/material.dart';



class Centros extends StatelessWidget {
  const Centros ({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalagos'),
        backgroundColor: MiTema.verde,

    //   //  automaticallyImplyLeading: false,
    //    // toolbarHeight: kToolbarHeight,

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
              'Reportes',
              Icons.favorite,
              Colors.orange,
              const PerrosPerdidosView(), // ✅ CLASE EXISTENTE
            ),
            _tarjetaCategoria(
              context,
              'Historias felices',
              Icons.report,
              Colors.blue,
              const HistoriasFelices(), // ✅ CLASE EXISTENTE
            ),
 /*            _tarjetaCategoria(
              context,
              'Usuarios Extras',
              Icons.people_alt,
              Colors.teal,
              const Playas(), // ✅ CLASE EXISTENTE
            ), */
            _tarjetaCategoria(
              context,
              'Asociados ',
              Icons.account_balance,
              Colors.purple,
              const PueblosMagicos(), // ✅ NOMBRE CORREGIDO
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
