// lib/model/reporte.dart
class Reporte {
  final int? id;
  final String nombre; // Nombre del perro
  final List<String>? fotos;
  final List<String>? videos;
  final String descripcion; // Descripción del perro
  final double precioRecompensa; // Cambiado de 'precio'
  final String ubicacionPerdido; // Cambiado de 'ubicacion'
  final String fechaPerdida; // Nuevo campo
  final String telefonoContacto; // Nuevo campo
  final String estado; // Nuevo campo

  Reporte({
    this.id,
    required this.nombre,
    this.fotos,
    this.videos,
    required this.descripcion,
    required this.precioRecompensa,
    required this.ubicacionPerdido,
    required this.fechaPerdida,
    required this.telefonoContacto,
    this.estado = "Perdido",
  });

  // Getter para saber si tiene recompensa
  bool get tieneRecompensa => precioRecompensa > 0.0;

  // Getter para saber si el perro ha sido encontrado
  bool get estaEncontrado => estado.toLowerCase() == "encontrado";

  // Getter para saber si el perro está perdido
  bool get estaPerdido => estado.toLowerCase() == "perdido";

  // Método copyWith
  Reporte copyWith({
    int? id,
    String? nombre,
    List<String>? fotos,
    List<String>? videos,
    String? descripcion,
    double? precioRecompensa,
    String? ubicacionPerdido,
    String? fechaPerdida,
    String? telefonoContacto,
    String? estado,
  }) {
    return Reporte(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      fotos: fotos ?? this.fotos,
      videos: videos ?? this.videos,
      descripcion: descripcion ?? this.descripcion,
      precioRecompensa: precioRecompensa ?? this.precioRecompensa,
      ubicacionPerdido: ubicacionPerdido ?? this.ubicacionPerdido,
      fechaPerdida: fechaPerdida ?? this.fechaPerdida,
      telefonoContacto: telefonoContacto ?? this.telefonoContacto,
      estado: estado ?? this.estado,
    );
  }

  // Método para convertir a mapa (útil para la base de datos)
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nombre': nombre,
      'fotos': fotos,
      'videos': videos,
      'descripcion': descripcion,
      'precioRecompensa': precioRecompensa,
      'ubicacionPerdido': ubicacionPerdido,
      'fechaPerdida': fechaPerdida,
      'telefonoContacto': telefonoContacto,
      'estado': estado,
    };
  }

  // Método factory para crear desde un mapa (útil para la base de datos)
  factory Reporte.fromMap(Map<String, dynamic> map) {
    List<String>? parseList(dynamic value) {
      if (value == null) return null;
      if (value is List<String>) return value;
      if (value is List) return List<String>.from(value);
      return null;
    }

    return Reporte(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      fotos: parseList(map['fotos']),
      videos: parseList(map['videos']),
      descripcion: map['descripcion'] as String,
      precioRecompensa: (map['precioRecompensa'] as num).toDouble(),
      ubicacionPerdido: map['ubicacionPerdido'] as String,
      fechaPerdida: map['fechaPerdida'] as String,
      telefonoContacto: map['telefonoContacto'] as String,
      estado: map['estado'] as String? ?? 'Perdido',
    );
  }

  // Método para marcar como encontrado
  Reporte marcarComoEncontrado() {
    return copyWith(estado: "Encontrado");
  }

  // Método para marcar como perdido
  Reporte marcarComoPerdido() {
    return copyWith(estado: "Perdido");
  }

  // Método para actualizar la recompensa
  Reporte conRecompensa(double nuevaRecompensa) {
    return copyWith(precioRecompensa: nuevaRecompensa);
  }

  // Método para verificar si es un reporte válido
  bool esValido() {
    return nombre.isNotEmpty &&
        descripcion.isNotEmpty &&
        ubicacionPerdido.isNotEmpty &&
        fechaPerdida.isNotEmpty &&
        telefonoContacto.isNotEmpty;
  }

  // Método para obtener un resumen del reporte
  String obtenerResumen() {
    return "$nombre - $descripcion - Se perdió el $fechaPerdida en $ubicacionPerdido";
  }

  @override
  String toString() {
    return 'Reporte{id: $id, nombre: $nombre, estado: $estado, fechaPerdida: $fechaPerdida}';
  }

  // Para comparar dos reportes
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Reporte &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          nombre == other.nombre;

  @override
  int get hashCode => id.hashCode ^ nombre.hashCode;
}