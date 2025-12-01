import 'package:flutter/material.dart';
import 'package:tahoe/theme/tema.dart';
import 'package:tahoe/model/listRios.dart';

class Rios extends StatelessWidget {
  const Rios({super.key});

  @override
  Widget build(BuildContext context) {
    final List<ListRios> listaRios = ListRios.all();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ríos'),
        backgroundColor: MiTema.verde,
      ),
      body: listaRios.isEmpty
          ? const Center(
              child: Text(
                'No hay ríos disponibles',
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.separated(
              itemCount: listaRios.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final rio = listaRios[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: MiTema.verde,
                    child: Text(
                      rio.nombre[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    rio.nombre,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ubicación: ${rio.ubicacion}'),
                      Text('Precio: \$${rio.precio}'),
                      const SizedBox(height: 4),
                      Text(
                        rio.servicio,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey.shade600,
                  ),
                  onTap: () {
                    _mostrarModalRios(context, rio);
                  },
                );
              },
            ),
    );
  }

  void _mostrarModalRios(BuildContext context, ListRios rio) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Header del modal
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: MiTema.verde,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.white,
                      radius: 30,
                      child: Text(
                        rio.nombre[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: MiTema.verde,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rio.nombre,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Destino Turístico',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Información del río
                      _buildSeccion(
                        titulo: 'Información del Río',
                        children: [
                          _buildItemContacto(
                            icon: Icons.location_on,
                            texto: 'Ubicación: ${rio.ubicacion}',
                            onTap: null,
                            color: Colors.red,
                          ),
                          _buildItemContacto(
                            icon: Icons.attach_money,
                            texto: 'Precio: \$${rio.precio} por tour',
                            onTap: null,
                            color: Colors.orange,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Servicios
                      _buildSeccion(
                        titulo: 'Servicios Ofrecidos',
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Text(
                              rio.servicio,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                color: Colors.black87,
                              ),
                              textAlign: TextAlign.justify,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Botones de acción
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.map, size: 20),
                              label: const Text('Ver Ubicación'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              onPressed: () => _verUbicacion(rio.ubicacion),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.info, size: 20),
                              label: const Text('Más Info'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              onPressed: () => _mostrarMasInfo(rio),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSeccion({required String titulo, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildItemContacto({
    required IconData icon,
    required String texto,
    required Function()? onTap,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          texto,
          style: const TextStyle(fontSize: 14),
        ),
        trailing: onTap != null
            ? Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade600)
            : null,
        onTap: onTap,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }

  // Función para ver ubicación (placeholder)
  void _verUbicacion(String ubicacion) {
    // Aquí puedes implementar la funcionalidad para mostrar en mapa
    print('Mostrar ubicación: $ubicacion');
  }

  // Función para mostrar más información (placeholder)
  void _mostrarMasInfo(ListRios rio) {
    // Aquí puedes implementar la funcionalidad para mostrar más detalles
    print('Más información sobre: ${rio.nombre}');
  }
}