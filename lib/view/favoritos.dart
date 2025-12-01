import 'package:flutter/material.dart';
import 'package:tahoe/theme/tema.dart';
import 'package:tahoe/model/playa.dart';

class Favoritos extends StatelessWidget {
  final List<Playa> playasFavoritas;

  const Favoritos({super.key, required this.playasFavoritas});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoritos'),
        backgroundColor: MiTema.verde,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: playasFavoritas.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No tienes playas favoritas',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: playasFavoritas.length,
              itemBuilder: (context, index) {
                final playa = playasFavoritas[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: const Icon(Icons.favorite, color: Colors.red),
                    title: Text(
                      playa.nombre,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(playa.ubicacion),
                    trailing: Text(playa.descripcion),
                  ),
                );
              },
            ),
    );
  }
}