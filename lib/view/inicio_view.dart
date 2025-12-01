import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:tahoe/theme/tema.dart';
import 'package:tahoe/view/bottom.dart';
import 'package:tahoe/view/MenuPrincipal.dart';
import 'package:tahoe/view/centros.dart';
import 'package:tahoe/view/favoritos.dart';
import 'package:tahoe/model/carucelMedia.dart';
import 'package:tahoe/model/listRios.dart';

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

  // Notifier to track when a video starts/stops playing.
  final ValueNotifier<bool> _isVideoPlaying = ValueNotifier<bool>(false);

  void _onVideoPlayChanged(bool playing) {
    _isVideoPlaying.value = playing;
    if (playing) {
      // Pause the carousel autoplay while a video is playing.
      _timer?.cancel();
      _timer = null;
    } else {
      // Resume autoplay if it was paused.
      if (_timer == null && _isPageViewReady) {
        _startAutoPlay();
      }
    }
  }

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Esperar a que el PageView esté listo antes de iniciar autoplay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _isPageViewReady = true;
      });
      _startAutoPlay();
    });
  }

  void _startAutoPlay() {
    // Verificar que el PageController esté listo
    if (!_isPageViewReady || !_pageController.hasClients) {
      return;
    }

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      // Verificar nuevamente antes de cambiar página
      if (_pageController.hasClients && _isPageViewReady && mounted) {
        final nextPage = (_currentPage + 1) % (CarouselImage.all().length + CarouselVideo.all().length);
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeIn,
        );
      }
    });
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

void _updateIndex(int nuevoIndex) {
  if (nuevoIndex == 3) {
    // Navegar al MenuPrincipal como pantalla normal
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MenuPrincipal(currentIndex: _bottomIndex),
      ),
    ).then((returnedIndex) {
      // Este código se ejecuta cuando regresas del MenuPrincipal
      if (returnedIndex != null && returnedIndex is int) {
        setState(() {
          _bottomIndex = returnedIndex;
        });
      }
    });
  } else {
    setState(() {
      _bottomIndex = nuevoIndex;
    });
  }
}
// Elimina el método _showLogoutConfirmation de VistaInicio
// ya que ahora se maneja dentro del MenuPrincipal
  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: MiTema.verde,
            ),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              // ✅ CORREGIDO: Solo cerrar diálogo y navegar al login
              Navigator.pop(context); // Cerrar diálogo
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.red,
            ),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );
  }

  Widget _paginaActual() {
    switch (_bottomIndex) {
      case 0:
        return _buildPaginaInicio();
      case 1:
        return const Centros();
      case 2:
        return const Favoritos(playasFavoritas: [],);
      default:
        return _buildPaginaInicio();
    }
  }

  // ✅ CORREGIDO: Eliminé los parámetros no utilizados
  Widget _CarucelMedia() {
    final List<CarouselImage> images = CarouselImage.all();
    final List<CarouselVideo> videos = CarouselVideo.all();

    final List<dynamic> allMedia = [];
    allMedia.addAll(images);
    allMedia.addAll(videos);

    return Container(
      height: 250,
      margin: const EdgeInsets.all(16),
      child: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: allMedia.length,
              onPageChanged: (int page) {
                setState(() {
                  _currentPage = page;
                });
              },
              itemBuilder: (context, index) {
                final media = allMedia[index];

                if (media is CarouselImage) {
                  return _buildImageItem(media);
                } else if (media is CarouselVideo) {
                  return VideoPlayerWidget(
                    video: media,
                    onPlayChanged: _onVideoPlayChanged,
                  );
                } else {
                  return Container();
                }
              },
            ),
          ),
          const SizedBox(height: 10),
          _buildPageIndicators(allMedia.length, _currentPage),
        ],
      ),
    );
  }

  Widget _buildImageItem(CarouselImage image) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.grey,
            blurRadius: 6,
            offset: Offset(0, 3)
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Image.asset(
              image.imagePath,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[200],
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.error_outline, color: Colors.red, size: 40),
                      SizedBox(height: 8),
                      Text('Error cargando imagen'),
                    ],
                  ),
                );
              },
            ),
            if (image.title != null)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.8),
                        Colors.transparent
                      ],
                    ),
                  ),
                  child: Text(
                    image.title!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.photo, size: 12, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      'Imagen',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold
                      ),
                    ),
                  ],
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
        (index) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: currentPage == index ? MiTema.verde : Colors.grey.withOpacity(0.5),
          ),
        ),
      ),
    );
  }

  Widget _buildPaginaInicio() {
    return Column(
      children: [
        // ✅ CORREGIDO: Llamada sin parámetros innecesarios
        _CarucelMedia(),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.grey[200],
          ),
          child: const Text(
            'Te podría gustar ...',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),
        Expanded(child: _listRios()),
      ],
    );
  }

  Widget _listRios() {
    final List<ListRios> listRios = ListRios.all();
    return ListView.builder(
      itemCount: listRios.length,
      itemBuilder: (context, index) {
        final rio = listRios[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            title: Text(
              rio.nombre,
              style: const TextStyle(fontWeight: FontWeight.bold)
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(
                        text: 'Ubicación: ',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Color.fromARGB(255, 26, 123, 46))
                      ),
                      TextSpan(text: rio.ubicacion),
                    ],
                  ),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(
                        text: 'Servicio: ',
                        style: TextStyle(fontWeight: FontWeight.bold , color: Color.fromARGB(255, 26, 123, 46))
                      ),
                      TextSpan(text: rio.servicio),
                    ],
                  ),
                ),
              ],
            ),
            trailing: Text(
              rio.precio == 0 ? 'Gratis' : '\$${rio.precio}',
              style: TextStyle(
                color: rio.precio == 0 ? Colors.blue : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    _isVideoPlaying.dispose();
    super.dispose();
  }
}

class VideoPlayerWidget extends StatefulWidget {
  final CarouselVideo video;
  final Function(bool)? onPlayChanged;

  const VideoPlayerWidget({
    super.key,
    required this.video,
    this.onPlayChanged,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;
  bool _isPlaying = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.video.videoPath)
      ..initialize().then((_) {
        if (mounted) {
          setState(() {
            _isInitialized = true;
          });
          _controller.addListener(_videoListener);
        }
      });
  }

  void _videoListener() {
    if (_isPlaying && !_controller.value.isPlaying && mounted) {
      _handlePlayStateChanged(false);
    }
  }

  void _handlePlayStateChanged(bool playing) {
    if (!mounted) return;

    setState(() {
      _isPlaying = playing;
    });

    if (widget.onPlayChanged != null) {
      widget.onPlayChanged!(playing);
    }
  }

  void _togglePlay() {
    if (!_isInitialized) return;

    final newPlayState = !_isPlaying;

    if (newPlayState) {
      _controller.play();
    } else {
      _controller.pause();
    }

    _handlePlayStateChanged(newPlayState);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.grey,
            blurRadius: 6,
            offset: Offset(0, 3)
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            _isInitialized
                ? AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: VideoPlayer(_controller),
                  )
                : Container(
                    color: Colors.grey[200],
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        CircularProgressIndicator(),
                        SizedBox(height: 8),
                        Text('Cargando video...'),
                      ],
                    ),
                  ),
            if (_isInitialized)
              Positioned.fill(
                child: Center(
                  child: IconButton(
                    onPressed: _togglePlay,
                    icon: Icon(
                      _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                      color: Colors.white.withOpacity(0.8),
                      size: 50,
                    ),
                  ),
                ),
              ),
            if (widget.video.title != null)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.87),
                        Colors.black.withOpacity(0.0)
                      ],
                    ),
                  ),
                  child: Text(
                    widget.video.title!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.videocam, size: 12, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      'Video',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      )
    );
  }

  // ✅ CORREGIDO: Método duplicado eliminado
  // void togglePlay() {
  //   final newPlayState = !_isPlaying;
  //
  //   if (newPlayState) {
  //     _controller.play();
  //   } else {
  //     _controller.pause();
  //   }
  //
  //   _handlePlayStateChanged(newPlayState);
  // }

  @override
  void dispose() {
    _controller.removeListener(_videoListener);
    _controller.dispose();
    super.dispose();
  }
}