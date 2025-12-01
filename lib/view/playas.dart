import 'package:flutter/material.dart';
import 'package:tahoe/model/playa.dart';
import 'package:tahoe/theme/tema.dart';
import 'package:tahoe/view/favoritos.dart';

class Playas extends StatefulWidget {
  const Playas({super.key});

  @override
  State<Playas> createState() => _PlayasState();
}

class _PlayasState extends State<Playas> {
  // Lista de playas favoritas
  List<Playa> playasFavoritas = [];

  // Método para agregar/quitar de favoritos
  void _toggleFavorito(Playa playa) {
    setState(() {
      if (playasFavoritas.contains(playa)) {
        playasFavoritas.remove(playa);
      } else {
        playasFavoritas.add(playa);
      }
    });
  }

  // Método para navegar a la pantalla de favoritos
  void _verFavoritos() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Favoritos(playasFavoritas: playasFavoritas),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Playas'),
        backgroundColor: MiTema.verde,
        actions: [
          // Icono para ver favoritos con badge
          Stack(
            children: [
              IconButton(
                onPressed: _verFavoritos,
                icon: const Icon(Icons.favorite),
              ),
              if (playasFavoritas.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      playasFavoritas.length.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: playasEjemplo.length,
        itemBuilder: (context, index) {
          final playa = playasEjemplo[index];
          return _tarjetaPlaya(playa);
        },
      ),
    );
  }

  Widget _tarjetaPlaya(Playa playa) {
    bool esFavorita = playasFavoritas.contains(playa);

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              playa.nombre,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              playa.ubicacion,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(playa.descripcion),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    // Navegar a detalles de la playa
                  },
                  child: const Text('Ver más'),
                ),
                IconButton(
                  onPressed: () {
                    _toggleFavorito(playa);
                  },
                  icon: Icon(
                    esFavorita ? Icons.favorite : Icons.favorite_border,
                    color: esFavorita ? Colors.red : MiTema.verde,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}