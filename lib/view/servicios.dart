import 'package:flutter/material.dart';
import 'package:tahoe/theme/tema.dart';

class Servicios extends StatelessWidget {
  const Servicios({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Servicios'),
         backgroundColor:MiTema.verde,
      ),
      body: const Center(
        child: Text('Contenido de Servicios'),
      ),
    );
  }
}