// lib/perros_perdidos_view.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:tahoe/theme/tema.dart';
import 'package:tahoe/view/NewReporte.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:tahoe/model/Reporte.dart';
import 'package:tahoe/database/Reportes_database.dart';

class PerrosPerdidosView extends StatefulWidget {
  const PerrosPerdidosView({super.key});

  @override
  State<PerrosPerdidosView> createState() => _PerrosPerdidosViewState();
}

class _PerrosPerdidosViewState extends State<PerrosPerdidosView> {
  late Future<List<Reporte>> _reporteFuture;
  final ReportesDatabase _db = ReportesDatabase();
  final StreamController<void> _refreshController = StreamController<void>.broadcast();

  @override
  void initState() {
    super.initState();
    _reporteFuture = Future.value([]);
    _loadReportes();
  }

  @override
  void dispose() {
    _refreshController.close();
    super.dispose();
  }

  void _loadReportes() async {
    setState(() {
      _reporteFuture = Future.value([]);
    });

    try {
      final data = await _db.getAllReportes();
      if (mounted) {
        setState(() {
          _reporteFuture = Future.value(data);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _reporteFuture = Future.error('Error al cargar datos: $e');
        });
      }
    }
  }

  Future<void> _llamarContacto(String telefono) async {
    final Uri url = Uri.parse('tel:$telefono');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No se pudo llamar al: $telefono'),
            backgroundColor: MiTema.verde,
          ),
        );
      }
    }
  }

  Future<void> _abrirWhatsApp(String telefono) async {
    // Limpiar el número de teléfono (quitar espacios, signos, etc.)
    final cleanTelefono = telefono.replaceAll(RegExp(r'[^\d+]'), '');
    final Uri url = Uri.parse('https://wa.me/$cleanTelefono');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('No se pudo abrir WhatsApp'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _refreshData() async {
    _refreshController.add(null);
    _loadReportes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🐕 Perros Perdidos',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20)),
        backgroundColor: MiTema.verde,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: StreamBuilder<void>(
        stream: _refreshController.stream,
        builder: (context, snapshot) {
          return Container(
            color: Colors.grey[100],
            child: FutureBuilder<List<Reporte>>(
              future: _reporteFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Colors.orange),
                        SizedBox(height: 16),
                        Text('Buscando perritos...'),
                      ],
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red, size: 50),
                          const SizedBox(height: 10),
                          Text(
                            '❌ Error al cargar datos: ${snapshot.error}',
                            style: const TextStyle(color: Colors.red, fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: _loadReportes,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Reintentar Carga'),
                          )
                        ],
                      )
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.pets, size: 60, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No hay perros perdidos reportados.',
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '¡Ayuda a encontrar a nuestros amigos peludos!',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ],
                    ),
                  );
                }

                final reportes = snapshot.data!;
                return RefreshIndicator(
                  onRefresh: _refreshData,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12.0),
                    itemCount: reportes.length,
                    itemBuilder: (context, index) {
                      final reporte = reportes[index];
                      return ReporteCard(
                        reporte: reporte,
                        onLlamar: _llamarContacto,
                        onWhatsApp: _abrirWhatsApp,
                      );
                    },
                  ),
                );
              },
            ),
          );
        }
      ),

      //aqui llamo para reportar mascotas
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NewReporte()),
          );
        },
        backgroundColor: MiTema.beigeGris,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class ReporteCard extends StatelessWidget {
  final Reporte reporte;
  final Future<void> Function(String) onLlamar;
  final Future<void> Function(String) onWhatsApp;

  const ReporteCard({
    super.key,
    required this.reporte,
    required this.onLlamar,
    required this.onWhatsApp,
  });

  Widget _buildNoImagesWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.photo_library, color: Colors.grey[400], size: 60),
          const SizedBox(height: 16),
          const Text(
            'No hay imágenes disponibles',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildNoVideosWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.videocam_off, color: Colors.grey[400], size: 60),
          const SizedBox(height: 16),
          const Text(
            'No hay videos disponibles',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  void _showImageCarouselModal(BuildContext context, Reporte reporte) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black87,
      builder: (context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.9,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Fotos de ${reporte.nombre}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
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
                child: (reporte.fotos != null && reporte.fotos!.isNotEmpty)
                    ? PageView.builder(
                        itemCount: reporte.fotos!.length,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            child: InteractiveViewer(
                              panEnabled: true,
                              minScale: 0.5,
                              maxScale: 3.0,
                              child: AdaptiveImage(
                                imagePath: reporte.fotos![index],
                                isCarousel: true,
                              ),
                            ),
                          );
                        },
                      )
                    : _buildNoImagesWidget(),
              ),
              if (reporte.fotos != null && reporte.fotos!.length > 1)
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Desliza para ver más imágenes • Puedes hacer zoom',
                    style: TextStyle(color: Colors.grey[400], fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showVideoCarouselModal(BuildContext context, Reporte reporte) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black87,
      builder: (context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.9,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Videos de ${reporte.nombre}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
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
                child: (reporte.videos != null && reporte.videos!.isNotEmpty)
                    ? PageView.builder(
                        itemCount: reporte.videos!.length,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.all(10),
                            child: VideoPlayerWidget(
                              videoPath: reporte.videos![index],
                            ),
                          );
                        },
                      )
                    : _buildNoVideosWidget(),
              ),
              if (reporte.videos != null && reporte.videos!.length > 1)
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Desliza para ver más videos',
                    style: TextStyle(color: Colors.grey[400], fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showDetallesModal(BuildContext context, Reporte reporte) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      builder: (context) {
        final List<MediaItem> mediaItems = [];
        final fotos = reporte.fotos ?? [];
        final videos = reporte.videos ?? [];

        int maxLength = fotos.length > videos.length ? fotos.length : videos.length;
        for (int i = 0; i < maxLength; i++) {
          if (i < videos.length) {
            mediaItems.add(MediaItem(type: MediaType.video, index: i));
          }
          if (i < fotos.length) {
            mediaItems.add(MediaItem(type: MediaType.image, index: i));
          }
        }

        return Container(
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        reporte.nombre,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: reporte.estado == "Encontrado" ? Colors.green : Colors.red,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        reporte.estado,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(color: Colors.blueGrey),

                // Sección de Galería (combinada)
                if (mediaItems.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Galería:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 130,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: mediaItems.length,
                          itemBuilder: (context, index) {
                            final media = mediaItems[index];

                            return GestureDetector(
                              onTap: () {
                                Navigator.pop(context);
                                if (media.type == MediaType.video) {
                                  _showVideoCarouselModal(context, reporte);
                                } else {
                                  _showImageCarouselModal(context, reporte);
                                }
                              },
                              child: Container(
                                width: 150,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: media.type == MediaType.video ? Colors.blue : Colors.blueGrey,
                                    width: 1.5,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: media.type == MediaType.video
                                      ? Stack(
                                          children: [
                                            Container(
                                              color: Colors.blue[50],
                                              child: const Center(
                                                child: Icon(
                                                  Icons.play_circle_filled,
                                                  color: Colors.blue,
                                                  size: 40,
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              bottom: 0,
                                              left: 0,
                                              right: 0,
                                              child: Container(
                                                padding: const EdgeInsets.all(4),
                                                color: Colors.black54,
                                                child: Text(
                                                  'Video ${media.index + 1}',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                            ),
                                          ],
                                        )
                                      : AdaptiveImage(
                                          imagePath: fotos[media.index],
                                          isCarousel: false,
                                          isThumbnail: true,
                                        ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 15),
                    ],
                  ),

                if (reporte.tieneRecompensa)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.amber[50],
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.amber),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.monetization_on, color: Colors.amber, size: 24),
                        const SizedBox(width: 10),
                        const Text('Recompensa:',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        Text('\$${reporte.precioRecompensa.toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
                      ],
                    ),
                  ),

                const SizedBox(height: 10),
                Text(
                  reporte.descripcion,
                  style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
                ),
                const SizedBox(height: 10),

                DetailRow(
                  icon: Icons.location_on,
                  label: 'Se perdió en:',
                  value: reporte.ubicacionPerdido,
                  isClickable: false,
                ),

                DetailRow(
                  icon: Icons.calendar_today,
                  label: 'Fecha:',
                  value: reporte.fechaPerdida,
                ),

                DetailRow(
                  icon: Icons.phone,
                  label: 'Contacto:',
                  value: reporte.telefonoContacto,
                  isClickable: true,
                  onTap: () => onLlamar(reporte.telefonoContacto),
                ),

                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          onLlamar(reporte.telefonoContacto);
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.phone),
                        label: const Text('Llamar Ahora', style: TextStyle(fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          onWhatsApp(reporte.telefonoContacto);
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.message),
                        label: const Text('WhatsApp', style: TextStyle(fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[700],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                if (reporte.estado == "Perdido")
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.warning, color: Colors.red),
                        SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '¡Este perrito necesita tu ayuda! Si lo ves, por favor contacta al dueño.',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final assetPath = (reporte.fotos != null && reporte.fotos!.isNotEmpty) ? reporte.fotos!.first : null;

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 20.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: () {
              if (reporte.fotos != null && reporte.fotos!.isNotEmpty) {
                _showImageCarouselModal(context, reporte);
              }
            },
            onLongPress: () {
              if (reporte.videos != null && reporte.videos!.isNotEmpty) {
                _showVideoCarouselModal(context, reporte);
              }
            },
            child: Container(
              height: 220,
              color: Colors.grey[200],
              child: Stack(
                children: [
                  if (assetPath != null)
                    AdaptiveImage(imagePath: assetPath, isCarousel: false)
                  else
                    const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.pets, size: 50, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('Sin foto disponible', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),

                  if (reporte.fotos != null && reporte.fotos!.length > 1)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.photo_library, size: 14, color: Colors.white),
                            const SizedBox(width: 4),
                            Text('${reporte.fotos!.length}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),

                  if (reporte.videos != null && reporte.videos!.isNotEmpty)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue[700]!,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.videocam, size: 14, color: Colors.white),
                            const SizedBox(width: 4),
                            Text('${reporte.videos!.length}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),

                  Positioned(
                    top: 8,
                    left: (reporte.videos != null && reporte.videos!.isNotEmpty) ? 45 : 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: reporte.estado == "Encontrado" ? Colors.green : Colors.red,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        reporte.estado,
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),

                  if (reporte.tieneRecompensa)
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.amber[700]!,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.monetization_on, size: 14, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(
                              '\$${reporte.precioRecompensa.toStringAsFixed(0)}',
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (reporte.fotos != null && reporte.fotos!.isNotEmpty)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [Colors.black.withOpacity(0.2), Colors.transparent],
                          ),
                        ),
                        child: const Center(child: Icon(Icons.zoom_in, color: Colors.white, size: 40)),
                      ),
                    ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reporte.nombre, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.blueGrey)),
                const SizedBox(height: 4),

                Row(
                  children: [
                    Icon(
                      reporte.estado == "Encontrado" ? Icons.check_circle : Icons.warning,
                      color: reporte.estado == "Encontrado" ? Colors.green : Colors.orange,
                      size: 16,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      reporte.estado,
                      style: TextStyle(
                        fontSize: 14,
                        color: reporte.estado == "Encontrado" ? Colors.green : Colors.orange[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      reporte.fechaPerdida,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),

                if (reporte.videos != null && reporte.videos!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0, top: 8),
                    child: Row(
                      children: [
                        Icon(Icons.videocam, size: 16, color: Colors.green[700]),
                        const SizedBox(width: 5),
                        Text('${reporte.videos!.length} video(s) disponible(s)', style: TextStyle(fontSize: 14, color: Colors.green[700], fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _showVideoCarouselModal(context, reporte),
                          child: Text('Ver videos', style: TextStyle(fontSize: 14, color: Colors.blue, decoration: TextDecoration.underline)),
                        ),
                      ],
                    ),
                  ),

                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.red),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        reporte.ubicacionPerdido,
                        style: const TextStyle(fontSize: 14, color: Colors.black87),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.phone, size: 16, color: Colors.blue),
                    const SizedBox(width: 5),
                    Text(
                      reporte.telefonoContacto,
                      style: const TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                  ],
                ),

                const Divider(height: 10, color: Colors.grey),
                Text(
                  reporte.descripcion,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.4),
                ),
                const SizedBox(height: 7),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (reporte.tieneRecompensa)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Recompensa:", style: TextStyle(fontSize: 12, color: Colors.grey)),
                          Text(
                            '\$${reporte.precioRecompensa.toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                        ],
                      )
                    else
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Recompensa:", style: TextStyle(fontSize: 8, color: Colors.grey)),
                          Text(
                            "Sin recompensa",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                          ),
                        ],
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: reporte.estado == "Encontrado" ? Colors.green : Colors.red,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        reporte.estado.toUpperCase(),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => _showDetallesModal(context, reporte),
                    icon: const Icon(Icons.info_outline, size: 16),
                    label: const Text('Ver todos los detalles'),
                    style: TextButton.styleFrom(foregroundColor: Colors.orange),
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => onLlamar(reporte.telefonoContacto),
                        icon: const Icon(Icons.phone, size: 18),
                        label: const Text('Llamar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => onWhatsApp(reporte.telefonoContacto),
                        icon: const Icon(Icons.message, size: 18),
                        label: const Text('WhatsApp'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[700],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Clase auxiliar para manejar los tipos de media
class MediaItem {
  final MediaType type;
  final int index;

  MediaItem({required this.type, required this.index});
}

enum MediaType { image, video }

class VideoPlayerWidget extends StatefulWidget {
  final String videoPath;

  const VideoPlayerWidget({super.key, required this.videoPath});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      print('🔄 Inicializando video: ${widget.videoPath}');

      _videoPlayerController = VideoPlayerController.asset(widget.videoPath);

      _videoPlayerController.addListener(() {
        if (_videoPlayerController.value.hasError) {
          print('❌ Error en video controller: ${_videoPlayerController.value.errorDescription}');
          if (mounted) {
            setState(() {
              _hasError = true;
              _errorMessage = _videoPlayerController.value.errorDescription ?? 'Error desconocido';
            });
          }
        }
      });

      await _videoPlayerController.initialize().timeout(const Duration(seconds: 10));

      if (mounted) {
        setState(() {
          _chewieController = ChewieController(
            videoPlayerController: _videoPlayerController,
            autoPlay: false,
            looping: false,
            allowFullScreen: true,
            allowMuting: true,
            showControls: true,
            materialProgressColors: ChewieProgressColors(
              playedColor: Colors.blue,
              handleColor: Colors.blue,
              backgroundColor: Colors.grey,
              bufferedColor: Colors.grey.shade400,
            ),
            placeholder: Container(
              color: Colors.grey[800],
              child: const Center(child: CircularProgressIndicator(color: Colors.blue)),
            ),
            errorBuilder: (context, errorMessage) {
              return _buildErrorWidget(errorMessage);
            },
          );
          _isLoading = false;
        });
      }

      print('✅ Video inicializado correctamente: ${widget.videoPath}');

    } catch (e) {
      print('❌ Error inicializando video ${widget.videoPath}: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = e.toString();
        });
      }
    }
  }

  Widget _buildErrorWidget([String? message]) {
    return Container(
      color: Colors.grey[800],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 50),
            const SizedBox(height: 16),
            const Text('Error al cargar el video', style: TextStyle(color: Colors.white, fontSize: 16)),
            const SizedBox(height: 8),
            Text(message ?? _errorMessage, style: TextStyle(color: Colors.grey[400], fontSize: 12), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text('Archivo: ${widget.videoPath.split('/').last}', style: TextStyle(color: Colors.grey[400], fontSize: 10)),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        color: Colors.grey[800],
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.blue),
              SizedBox(height: 16),
              Text('Cargando video...', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
      );
    }

    if (_hasError) {
      return _buildErrorWidget();
    }

    if (_chewieController == null) {
      return _buildErrorWidget('Controlador no disponible');
    }

    return Chewie(controller: _chewieController!);
  }
}

class AdaptiveImage extends StatefulWidget {
  final String imagePath;
  final bool isCarousel;
  final bool isThumbnail;

  const AdaptiveImage({super.key, required this.imagePath, this.isCarousel = false, this.isThumbnail = false});

  @override
  State<AdaptiveImage> createState() => _AdaptiveImageState();
}

class _AdaptiveImageState extends State<AdaptiveImage> {
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkImageExists();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) return _buildErrorWidget();

    return Stack(
      children: [
        Image.asset(
          widget.imagePath,
          fit: widget.isThumbnail ? BoxFit.cover : BoxFit.contain,
          width: widget.isThumbnail ? null : double.infinity,
          height: widget.isThumbnail ? null : double.infinity,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (frame == null) return _buildLoadingWidget();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _isLoading) setState(() => _isLoading = false);
            });
            return child;
          },
          errorBuilder: (context, error, stackTrace) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() {
                _isLoading = false;
                _hasError = true;
              });
            });
            return _buildErrorWidget();
          },
        ),
        if (_isLoading && !_hasError) _buildLoadingWidget(),
      ],
    );
  }

  Widget _buildLoadingWidget() {
    return Container(
      color: Colors.grey[300],
      child: Center(child: CircularProgressIndicator(color: widget.isCarousel ? Colors.white : Colors.blueGrey)),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      color: Colors.grey[widget.isCarousel ? 800 : 200],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_not_supported, color: widget.isCarousel ? Colors.white : Colors.grey[400], size: widget.isThumbnail ? 30 : 50),
            if (!widget.isThumbnail)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Column(
                  children: [
                    Text('Imagen no disponible', style: TextStyle(color: widget.isCarousel ? Colors.white : Colors.grey, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text('Archivo: ${widget.imagePath.split('/').last}', style: TextStyle(color: widget.isCarousel ? Colors.white60 : Colors.grey, fontSize: 10), textAlign: TextAlign.center),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _checkImageExists() async {
    if (_hasError || !_isLoading) return;
    try {
      await precacheImage(AssetImage(widget.imagePath), context);
      if (mounted && _isLoading) setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }
}

class DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isClickable;
  final VoidCallback? onTap;

  const DetailRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.isClickable = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: isClickable ? Colors.blue : Colors.blueGrey, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey,
                  ),
                ),
                const SizedBox(height: 2),
                GestureDetector(
                  onTap: isClickable ? onTap : null,
                  child: Text(
                    value,
                    style: TextStyle(
                      color: isClickable ? Colors.blue : Colors.black87,
                      decoration: isClickable ? TextDecoration.underline : TextDecoration.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isClickable) const Icon(Icons.open_in_new, size: 16, color: Colors.blue),
        ],
      ),
    );
  }
}