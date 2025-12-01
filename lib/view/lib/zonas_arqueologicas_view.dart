// lib/zonas_arqueologicas_view.dart

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

import 'package:tahoe/model/zonaArqueologicas.dart';
import 'package:tahoe/database/zonas_arqueologicas_database.dart';
import 'package:tahoe/theme/tema.dart';

class ZonasArqueologicasView extends StatefulWidget {
  const ZonasArqueologicasView({super.key});

  @override
  State<ZonasArqueologicasView> createState() => _ZonasArqueologicasViewState();
}

class _ZonasArqueologicasViewState extends State<ZonasArqueologicasView> {
  Future<List<ZonaArqueologica>> _zonasFuture = Future.value([]);
  final ZonasArqueologicasDatabase _db = ZonasArqueologicasDatabase();

  @override
  void initState() {
    super.initState();
    _loadZonas();
  }

  void _loadZonas() async {
    setState(() {
      _zonasFuture = Future.value([]);
    });

    try {
      final data = await _db.getAllZonas();
      if (mounted) {
        setState(() {
          _zonasFuture = Future.value(data);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _zonasFuture = Future.error('Error al cargar datos: $e');
        });
      }
    }
  }

  void _openLocationInMap(String ubicacion) async {
    final String encodedUbicacion = Uri.encodeComponent(ubicacion);
    final String googleMapsUrl = 'https://www.google.com/maps/search/?api=1&query=$encodedUbicacion';

    final Uri url = Uri.parse(googleMapsUrl);

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No se pudo abrir la ubicación: $ubicacion'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zonas Arqueológicas',
            style: TextStyle(
                color: Color.fromARGB(255, 255, 255, 255), fontWeight: FontWeight.bold)),
        backgroundColor: MiTema.verde,
        elevation: 0,
      ),
      body: Container(
        color: Colors.grey[100],
        child: FutureBuilder<List<ZonaArqueologica>>(
          future: _zonasFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.blueGrey),
                    SizedBox(height: 16),
                    Text('Cargando zonas arqueológicas...'),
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
                        onPressed: _loadZonas,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey,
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
                    Icon(Icons.landscape, size: 60, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      '🏜️ No se encontraron zonas arqueológicas.',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ],
                ),
              );
            }

            final zonas = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(12.0),
              itemCount: zonas.length,
              itemBuilder: (context, index) {
                final zona = zonas[index];
                return _ZonaArqueologicaCard(
                  zona: zona,
                  onLocationTap: _openLocationInMap,
                );
              },
            );
          },
        ),
      ),

    );
  }
}

class _ZonaArqueologicaCard extends StatelessWidget {
  final ZonaArqueologica zona;
  final Function(String) onLocationTap;

  const _ZonaArqueologicaCard({
    required this.zona,
    required this.onLocationTap,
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

  void _showImageCarouselModal(BuildContext context, ZonaArqueologica zona) {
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
                        'Galería: ${zona.nombre}',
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
                child: (zona.fotos != null && zona.fotos!.isNotEmpty)
                    ? PageView.builder(
                        itemCount: zona.fotos!.length,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            child: InteractiveViewer(
                              panEnabled: true,
                              minScale: 0.5,
                              maxScale: 3.0,
                              child: _AdaptiveImage(
                                imagePath: zona.fotos![index],
                                isCarousel: true,
                              ),
                            ),
                          );
                        },
                      )
                    : _buildNoImagesWidget(),
              ),
              if (zona.fotos != null && zona.fotos!.length > 1)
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

  void _showVideoCarouselModal(BuildContext context, ZonaArqueologica zona) {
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
                        'Videos: ${zona.nombre}',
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
                child: (zona.videos != null && zona.videos!.isNotEmpty)
                    ? PageView.builder(
                        itemCount: zona.videos!.length,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.all(10),
                            child: _VideoPlayerWidget(
                              videoPath: zona.videos![index],
                            ),
                          );
                        },
                      )
                    : _buildNoVideosWidget(),
              ),
              if (zona.videos != null && zona.videos!.length > 1)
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

  void _showZonaDetailsModal(BuildContext context, ZonaArqueologica zona) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color.fromARGB(255, 82, 80, 80).withOpacity(0.2),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        zona.nombre,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.redAccent),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(color: Colors.blueGrey),

                if (zona.videos != null && zona.videos!.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Videos:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 120,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: zona.videos!.length,
                          itemBuilder: (context, index) {
                            return GestureDetector(
                              onTap: () {
                                Navigator.pop(context);
                                _showVideoCarouselModal(context, zona);
                              },
                              child: Container(
                                width: 150,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.blue),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Stack(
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
                                            'Video ${index + 1}',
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
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 15),
                    ],
                  ),

                if (zona.fotos != null && zona.fotos!.isNotEmpty)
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
                        height: 120,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: zona.fotos!.length,
                          itemBuilder: (context, index) {
                            return GestureDetector(
                              onTap: () {
                                Navigator.pop(context);
                                _showImageCarouselModal(context, zona);
                              },
                              child: Container(
                                width: 150,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.blueGrey),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: _AdaptiveImage(
                                    imagePath: zona.fotos![index],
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

                Text(
                  zona.descripcion,
                  style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
                ),
                const SizedBox(height: 15),

                GestureDetector(
                  onTap: () => onLocationTap(zona.ubicacion),
                  child: _DetailRow(
                    icon: Icons.pin_drop,
                    label: 'Ubicación:',
                    value: zona.ubicacion,
                    isClickable: true,
                  ),
                ),

                _DetailRow(
                  icon: Icons.attach_money,
                  label: 'Precio Total:',
                  value: '\$${zona.precio.toStringAsFixed(2)}'
                ),
                _DetailRow(
                  icon: Icons.person,
                  label: 'Costo por Persona:',
                  value: '\$${zona.costoPorPersona.toStringAsFixed(2)}'
                ),
                const SizedBox(height: 20),
                Center(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('¡Reserva iniciada!', style: TextStyle(color: Colors.white)),
                          backgroundColor: Colors.blueGrey,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        )
                      );
                    },
                    icon: const Icon(Icons.book_online),
                    label: const Text('Reservar Tour', style: TextStyle(fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueGrey,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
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
    final assetPath = (zona.fotos != null && zona.fotos!.isNotEmpty) ? zona.fotos!.first : null;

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
              if (zona.fotos != null && zona.fotos!.isNotEmpty) {
                _showImageCarouselModal(context, zona);
              }
            },
            onLongPress: () {
              if (zona.videos != null && zona.videos!.isNotEmpty) {
                _showVideoCarouselModal(context, zona);
              }
            },
            child: Container(
              height: 220,
              color: Colors.grey[200],
              child: Stack(
                children: [
                  if (assetPath != null)
                    _AdaptiveImage(imagePath: assetPath, isCarousel: false)
                  else
                    const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.photo, size: 50, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('Sin imagen', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),

                  if (zona.fotos != null && zona.fotos!.length > 1)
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
                            Text('${zona.fotos!.length}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),

                  if (zona.videos != null && zona.videos!.isNotEmpty)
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
                            Text('${zona.videos!.length}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),

                  if (zona.fotos != null && zona.fotos!.isNotEmpty)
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
                Text(zona.nombre, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.blueGrey)),
                const SizedBox(height: 4),

                if (zona.videos != null && zona.videos!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        Icon(Icons.videocam, size: 16, color: Colors.green[700]),
                        const SizedBox(width: 5),
                        Text('${zona.videos!.length} video(s) disponible(s)', style: TextStyle(fontSize: 14, color: Colors.green[700], fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _showVideoCarouselModal(context, zona),
                          child: Text('Ver videos', style: TextStyle(fontSize: 14, color: Colors.blue, decoration: TextDecoration.underline)),
                        ),
                      ],
                    ),
                  ),

                GestureDetector(
                  onTap: () => onLocationTap(zona.ubicacion),
                  child: Row(
                    children: [
                      const Icon(Icons.pin_drop, size: 16, color: Colors.blue),
                      const SizedBox(width: 5),
                      Expanded(child: Text(zona.ubicacion, style: const TextStyle(fontSize: 16, color: Colors.blue, decoration: TextDecoration.underline))),
                      const Icon(Icons.open_in_new, size: 14, color: Colors.blue),
                    ],
                  ),
                ),

                const Divider(height: 15, color: Colors.grey),
                Text(zona.descripcion, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.4)),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text("Tour (Total):", style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text('\$${zona.precio.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
                    ]),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: Colors.blueGrey, borderRadius: BorderRadius.circular(20)),
                      child: Text('P/Persona: \$${zona.costoPorPersona.toStringAsFixed(2)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => _showZonaDetailsModal(context, zona),
                    icon: const Icon(Icons.info_outline, size: 16),
                    label: const Text('Ver detalles'),
                    style: TextButton.styleFrom(foregroundColor: Colors.blueGrey),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoPlayerWidget extends StatefulWidget {
  final String videoPath;

  const _VideoPlayerWidget({required this.videoPath});

  @override
  State<_VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<_VideoPlayerWidget> {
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
            autoPlay: false, // Cambiado a false para evitar problemas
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

class _AdaptiveImage extends StatefulWidget {
  final String imagePath;
  final bool isCarousel;
  final bool isThumbnail;

  const _AdaptiveImage({required this.imagePath, this.isCarousel = false, this.isThumbnail = false});

  @override
  State<_AdaptiveImage> createState() => _AdaptiveImageState();
}

class _AdaptiveImageState extends State<_AdaptiveImage> {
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

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isClickable;

  const _DetailRow({required this.icon, required this.label, required this.value, this.isClickable = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: isClickable ? Colors.blue : Colors.black, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: isClickable ? () {} : null,
              child: RichText(
                text: TextSpan(
                  style: DefaultTextStyle.of(context).style.copyWith(fontSize: 16),
                  children: [
                    TextSpan(
                      text: label,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isClickable ? Colors.blue : Colors.blueGrey,
                        decoration: isClickable ? TextDecoration.underline : TextDecoration.none,
                      ),
                    ),
                    TextSpan(
                      text: ' $value',
                      style: TextStyle(
                        color: isClickable ? Colors.blue : Colors.black87,
                        decoration: isClickable ? TextDecoration.underline : TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isClickable) const Icon(Icons.open_in_new, size: 16, color: Colors.blue),
        ],
      ),
    );
  }
}