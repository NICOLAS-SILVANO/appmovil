import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
// Asegúrate de que estas rutas sean correctas en tu proyecto
import 'package:tahoe/theme/tema.dart';
import 'package:tahoe/view/bottom.dart';
import 'package:tahoe/view/MenuPrincipal.dart';
import 'package:tahoe/view/centros.dart';
import 'package:tahoe/model/carucelMedia.dart';
import 'package:tahoe/model/ListHistoriasF.dart';

class VistaInicio extends StatefulWidget {
  const VistaInicio({super.key, required this.title});

  final String title;

  @override
  State<VistaInicio> createState() => _VistaInicioState();
}

class _VistaInicioState extends State<VistaInicio> {
  int _bottomIndex = 0;
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isPageViewReady = false;
  Timer? _timer;

  // Notifier para rastrear cuando un video se reproduce/detiene
  final ValueNotifier<bool> _isVideoPlaying = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _isPageViewReady = true;
        });
        _startAutoPlay();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    _isVideoPlaying.dispose();
    super.dispose();
  }

  void _onVideoPlayChanged(bool playing) {
    _isVideoPlaying.value = playing;
    if (playing) {
      _timer?.cancel();
      _timer = null;
    } else {
      if (_timer == null && _isPageViewReady) {
        _startAutoPlay();
      }
    }
  }

  void _startAutoPlay() {
    if (!_isPageViewReady || !_pageController.hasClients) return;

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_pageController.hasClients && mounted) {
        final totalItems = CarouselImage.all().length + CarouselVideo.all().length;
        if (totalItems > 0) {
          final nextPage = (_currentPage + 1) % totalItems;
          _pageController.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOut,
          );
        }
      }
    });
  }

  void _updateIndex(int nuevoIndex) {
    if (nuevoIndex == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MenuPrincipal(currentIndex: _bottomIndex),
        ),
      ).then((returnedIndex) {
        if (returnedIndex != null && returnedIndex is int) {
          setState(() => _bottomIndex = returnedIndex);
        }
      });
    } else {
      setState(() => _bottomIndex = nuevoIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: _paginaActual(),
          ),
          BottomNavigation(
            currentIndex: _bottomIndex,
            onIndexChanged: _updateIndex,
          ),
        ],
      ),
    );
  }

  AppBar? _buildAppBar() {
    return _bottomIndex == 0
        ? AppBar(
            title: Text(widget.title, style: TextStyle(color: MiTema.crema)),
            automaticallyImplyLeading: false,
            backgroundColor: MiTema.verde,
            elevation: 0,
          )
        : null;
  }

  Widget _paginaActual() {
    switch (_bottomIndex) {
      case 0:
        return _buildPaginaInicio();
      case 1:
        return const Centros();
      case 2:
        return const MenuPrincipal(currentIndex: 2);
      default:
        return _buildPaginaInicio();
    }
  }

  // --- VISTA DE INICIO (CARRUSEL + LISTA) ---
  Widget _buildPaginaInicio() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      children: [
        _CarucelMedia(),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            "Historias Felices",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey,
            ),
          ),
        ),
        _buildListHistoriasFelices(),
      ],
    );
  }

  Widget _CarucelMedia() {
    final List<dynamic> allMedia = [
      ...CarouselImage.all(),
      ...CarouselVideo.all(),
    ];

    return Container(
      height: 280,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: allMedia.length,
              onPageChanged: (int page) => setState(() => _currentPage = page),
              itemBuilder: (context, index) {
                final media = allMedia[index];
                if (media is CarouselImage) {
                  return _buildImageItem(media);
                } else if (media is CarouselVideo) {
                  return VideoPlayerWidget(
                    video: media,
                    onPlayChanged: _onVideoPlayChanged,
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          const SizedBox(height: 12),
          _buildPageIndicators(allMedia.length, _currentPage),
        ],
      ),
    );
  }

  Widget _buildImageItem(CarouselImage image) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              image.imagePath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: Colors.grey[300],
                child: const Icon(Icons.broken_image, size: 50),
              ),
            ),
            if (image.title != null)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                    ),
                  ),
                  child: Text(
                    image.title!,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageIndicators(int count, int currentPage) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        count,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: currentPage == index ? 20 : 8,
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: currentPage == index ? MiTema.verde : Colors.grey.withOpacity(0.4),
          ),
        ),
      ),
    );
  }

  Widget _buildListHistoriasFelices() {
    final List<Listhistoriasf> listReportes = Listhistoriasf.all();

    return ListView.builder(
      shrinkWrap: true, // Importante dentro de otro ListView
      physics: const NeverScrollableScrollPhysics(), // El scroll lo maneja el padre
      itemCount: listReportes.length,
      itemBuilder: (context, index) {
        final historia = listReportes[index];
        final fechaFormateada = "${historia.fecha.day}/${historia.fecha.month}/${historia.fecha.year}";

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.pets, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text(historia.nombre, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    Text(fechaFormateada, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
                const Divider(),
                Text(historia.descripcion, style: const TextStyle(fontSize: 14)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.red),
                    Text(historia.ubicacion, style: const TextStyle(fontWeight: FontWeight.w500)),
                    const Spacer(),
                    const Text('Historia Feliz 😀', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// --- WIDGET DE VIDEO REUTILIZABLE ---
class VideoPlayerWidget extends StatefulWidget {
  final CarouselVideo video;
  final Function(bool)? onPlayChanged;

  const VideoPlayerWidget({super.key, required this.video, this.onPlayChanged});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.video.videoPath)
      ..initialize().then((_) {
        if (mounted) setState(() => _isInitialized = true);
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (!_isInitialized) return;
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
        widget.onPlayChanged?.call(false);
      } else {
        _controller.play();
        widget.onPlayChanged?.call(true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          alignment: Alignment.center,
          children: [
            _isInitialized
                ? AspectRatio(aspectRatio: _controller.value.aspectRatio, child: VideoPlayer(_controller))
                : const CircularProgressIndicator(),
            IconButton(
              iconSize: 60,
              icon: Icon(
                _controller.value.isPlaying ? Icons.pause_circle : Icons.play_circle,
                color: Colors.white.withOpacity(0.8),
              ),
              onPressed: _togglePlay,
            ),
          ],
        ),
      ),
    );
  }
}