import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:tahoe/theme/tema.dart';
import 'package:tahoe/model/listGuia.dart';

class Guias extends StatelessWidget {
  const Guias({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Listguia> guias = Listguia.all();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Guías'),
        backgroundColor: MiTema.verde,
      ),
      body: guias.isEmpty
          ? const Center(
              child: Text(
                'No hay guías disponibles',
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.separated(
              itemCount: guias.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final guia = guias[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: MiTema.verde,
                    child: Text(
                      guia.nombre[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    guia.nombre,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tel: ${guia.numero}'),
                      Text('Precio: \$${guia.precio}'),
                      const SizedBox(height: 4),
                      Text(
                        guia.servicio,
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
                    _mostrarModalGuia(context, guia);
                  },
                );
              },
            ),
    );
  }

  void _mostrarModalGuia(BuildContext context, Listguia guia) {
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
                        guia.nombre[0].toUpperCase(),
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
                            guia.nombre,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Guía Turístico',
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
                      // Información de contacto
                      _buildSeccion(
                        titulo: 'Información de Contacto',
                        children: [
                          _buildItemContacto(
                            icon: Icons.phone,
                            texto: 'Teléfono: ${guia.numero}',
                            onTap: () => _llamarNumero(guia.numero.toString()),
                            color: Colors.green,
                          ),
                          _buildItemContacto(
                            icon: Icons.email,
                            texto: 'Email: ${guia.email}',
                            onTap: () => _enviarEmail(guia.email),
                            color: Colors.blue,
                          ),
                          _buildItemContacto(
                            icon: Icons.attach_money,
                            texto: 'Precio: \$${guia.precio} por servicio',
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
                              guia.servicio,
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
                              icon: const Icon(Icons.phone, size: 20),
                              label: const Text('Llamar'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              onPressed: () => _llamarNumero(guia.numero.toString()),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.email, size: 20),
                              label: const Text('Email'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              onPressed: () => _enviarEmail(guia.email),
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

  // Función para llamar al número
  void _llamarNumero(String numero) async {
    final url = 'tel:$numero';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'No se pudo realizar la llamada a $numero';
    }
  }

  // Función para enviar email
  void _enviarEmail(String email) async {
    final url = 'mailto:$email?subject=Consulta sobre servicios de guía&body=Hola, me interesa conocer más sobre tus servicios de guía turístico.';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'No se pudo abrir la aplicación de email para $email';
    }
  }
}