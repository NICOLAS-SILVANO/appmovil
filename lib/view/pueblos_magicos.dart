import 'package:tahoe/theme/tema.dart';
import 'package:flutter/material.dart';

class PueblosMagicos extends StatelessWidget {
  const PueblosMagicos({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pueblos Mágicos'),
        backgroundColor: MiTema.verde,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _tarjetaPueblo(
            'San Cristóbal de las Casas',
            'Chiapas',
            'Ciudad colonial en las montañas',
          ),
          _tarjetaPueblo(
            'Valladolid',
            'Yucatán',
            'Pueblo colonial cerca de Chichen Itzá',
          ),
          _tarjetaPueblo(
            'Tepoztlán',
            'Morelos',
            'Pueblo al pie del cerro del Tepozteco',
          ),
          _tarjetaPueblo(
            'Pátzcuaro',
            'Michoacán',
            'Famoso por el Día de Muertos',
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