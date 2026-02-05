import 'package:flutter/material.dart';
import 'package:tahoe/theme/tema.dart';
import 'package:tahoe/model/ListHistoriasF.dart';

class HistoriasFelices extends StatelessWidget {
  const HistoriasFelices({super.key});

  // Función para formatear DateTime a String en formato yyyy-MM-dd
  String _formatearFecha(DateTime fecha) {
    return '${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final List<Listhistoriasf> listaRep = Listhistoriasf.all();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historias Felices'),
        backgroundColor: MiTema.verde,
      ),
      body: listaRep.isEmpty
          ? const Center(
              child: Text(
                'No hay reportes disponibles',
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.separated(
              itemCount: listaRep.length,
              separatorBuilder: (context, index) => const Divider(height: 5),
              itemBuilder: (context, index) {
                final dog = listaRep[index];
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: MiTema.cafeOscuro,
                    child: Text(
                      dog.nombre[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    dog.nombre,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ubicación: ${dog.ubicacion}'),
                      Text('Fecha: ${_formatearFecha(dog.fecha)}'),
                      Text('descripcion: ${dog.descripcion}' , style: TextStyle(color: MiTema.verde)), // Fecha formateada
                      const SizedBox(height: 40),

                    ],
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,

                    size: 16,
                    color: Colors.grey.shade600,
                  ),
                  onTap: () {
                    _mostrarModaldogs(context, dog);
                  },
                ),
                );
              },
            ),
    );
  }

  void _mostrarModaldogs(BuildContext context, Listhistoriasf dog) {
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
                        dog.nombre[0].toUpperCase(),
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
                            dog.nombre,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Mascota Reportada',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                          Text(
                            'Repcuperado el: ${_formatearFecha(dog.fecha)}', // Fecha formateada
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.8),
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
                      // Información de la mascota
                      _buildSeccion(
                        titulo: 'Información de la Mascota',
                        children: [
                          _buildItemContacto(
                            icon: Icons.location_on,
                            texto: 'Ubicación: ${dog.ubicacion}',
                            onTap: null,
                            color: Colors.red,
                          ),
                          _buildItemContacto(
                            icon: Icons.calendar_today,
                            texto: 'Fecha de reporte: ${_formatearFecha(dog.fecha)}', // Fecha formateada
                            onTap: null,
                            color: Colors.blue,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Descripción
                      _buildSeccion(
                        titulo: 'Descripción',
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
                              dog.descripcion,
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

                      // Información adicional de fecha
                      _buildSeccion(
                        titulo: 'Detalles del Reporte',
                        children: [
                          _buildItemContacto(
                            icon: Icons.date_range,
                            texto: 'Año: ${dog.fecha.year}',
                            onTap: null,
                            color: Colors.purple,
                          ),
                          _buildItemContacto(
                            icon: Icons.calendar_view_month,
                            texto: 'Mes: ${dog.fecha.month}',
                            onTap: null,
                            color: Colors.orange,
                          ),
                          _buildItemContacto(
                            icon: Icons.today,
                            texto: 'Día: ${dog.fecha.day}',
                            onTap: null,
                            color: Colors.green,
                          ),
                          _buildItemContacto(
                            icon: Icons.timeline,
                            texto: 'Día de la semana: ${_obtenerDiaSemana(dog.fecha.weekday)}',
                            onTap: null,
                            color: Colors.teal,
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
                              onPressed: () => _verUbicacion(dog.ubicacion),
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
                              onPressed: () => _mostrarMasInfo(dog),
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

  // Función auxiliar para obtener el nombre del día de la semana
  String _obtenerDiaSemana(int numeroDia) {
    switch (numeroDia) {
      case 1: return 'Lunes';
      case 2: return 'Martes';
      case 3: return 'Miércoles';
      case 4: return 'Jueves';
      case 5: return 'Viernes';
      case 6: return 'Sábado';
      case 7: return 'Domingo';
      default: return 'Desconocido';
    }
  }

  void _verUbicacion(String ubicacion) {
    print('Mostrar ubicación: $ubicacion');
  }

  void _mostrarMasInfo(Listhistoriasf dog) {
    print('Más información sobre: ${dog.nombre} - Fecha: ${_formatearFecha(dog.fecha)}');
  }
}