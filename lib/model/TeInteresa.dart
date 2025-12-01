// Clase para imágenes
class Teinteresa {
  final String image;
  final String nombre;
  final String descripcion;

  Teinteresa({
    required this.image,
    required this.nombre,
    required this.descripcion,
  });

  static List<Teinteresa> all() {
    return [
      Teinteresa(
        image: 'assets/car1.jpg',
        nombre: 'jatate ',
        descripcion: 'Imagen 1',
      ),
      Teinteresa(
        image: 'assets/car2.jpg',
        nombre : 'rio chicloso',
        descripcion: 'Imagen 2',
      ),
      Teinteresa(
        image: 'assets/car3.jpg',
        nombre : 'rio pegajoso',
        descripcion: 'Imagen 3',
      ),
      Teinteresa(
        image: 'assets/car4.jpg',
        nombre : 'tonina 🫆📡',
        descripcion: 'Imagen 4',
      ),
    ];
  }
}