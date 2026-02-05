import 'package:tahoe/theme/tema.dart';
import 'package:flutter/material.dart';

class PueblosMagicos extends StatelessWidget {
  const PueblosMagicos({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asociados'),
        backgroundColor: MiTema.verde,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _tarjetaPueblo(
            'casa de perros',
            'ocosingo,Chiapas',
            'barrio gudalupe',
          ),

        ],
      ),
    );
  }

  Widget _tarjetaPueblo(String nombre, String ubicacion, String descripcion) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              nombre,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              ubicacion,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(descripcion),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {},
                  child: const Text('Ver más'),
                ),
                IconButton(
                  onPressed: () {},
                  icon: Icon(Icons.favorite_border, color: MiTema.verde),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}