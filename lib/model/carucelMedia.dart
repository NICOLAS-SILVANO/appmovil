// Clase para imágenes
class CarouselImage {
  final String imagePath;
  final String? title;

  CarouselImage({
    required this.imagePath,
    this.title,
  });

  static List<CarouselImage> all() {
    return [
      CarouselImage(
        imagePath: 'assets/car1.jpg',
        title: 'Imagen 1',
      ),
      CarouselImage(
        imagePath: 'assets/car2.jpg',
        title: 'Imagen 2',
      ),
      CarouselImage(
        imagePath: 'assets/car3.jpg',
        title: 'Imagen 3',
      ),
      CarouselImage(
        imagePath: 'assets/car4.jpg',
        title: 'Imagen 4',
      ),
    ];
  }
}

// Clase para videos
class CarouselVideo {
  final String videoPath;
  final String? title;
  //final Duration? duration; // Opcional: duración del video

  CarouselVideo({
    required this.videoPath,
    this.title,
   // this.duration,
  });

  static List<CarouselVideo> all() {
    return [
      //CarouselVideo(
       // videoPath: 'assets/videos/IMG_8036.mp4',
      //  title: 'Video demostrativo',
       // duration: Duration(seconds: 30),

    // ),
       CarouselVideo(
        videoPath: 'assets/videos/car6.mp4',
        title: 'Video demostrativo',
       // duration: Duration(minutes: 4),
       )
    ];
  }
}