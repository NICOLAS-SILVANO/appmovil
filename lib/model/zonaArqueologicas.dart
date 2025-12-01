// model/zonaArqueologicas.dart

class ZonaArqueologica {
  final int id;
  final String nombre;
  final List<String>? fotos;
  final List<String>? videos; // ✅ NUEVO: Campo para videos
  final String descripcion;
  final double precio;
  final String ubicacion;
  final double costoPorPersona;

  ZonaArqueologica({
    required this.id,
    required this.nombre,
    this.fotos,
    this.videos, // ✅ NUEVO
    required this.descripcion,
    required this.precio,
    required this.ubicacion,
    required this.costoPorPersona,
  });

  // Método para verificar si tiene videos
  bool get tieneVideos => videos != null && videos!.isNotEmpty;

  // Método para verificar si tiene fotos
  bool get tieneFotos => fotos != null && fotos!.isNotEmpty;
}