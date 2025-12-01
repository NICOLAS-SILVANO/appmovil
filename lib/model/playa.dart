class Playa {
  final String id;
  final String nombre;
  final String ubicacion;
  final String descripcion;
  final String? imagen;
  final double? calificacion;
  final List<String>? servicios;

  Playa({
    required this.id,
    required this.nombre,
    required this.ubicacion,
    required this.descripcion,
    this.imagen,
    this.calificacion,
    this.servicios,
  });

  // Sobrescribir equals y hashCode para que contains funcione correctamente
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Playa &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  // Constructor desde Map (útil para Firestore/APIs)
  factory Playa.fromMap(Map<String, dynamic> map) {
    return Playa(
      id: map['id'] ?? '',
      nombre: map['nombre'] ?? '',
      ubicacion: map['ubicacion'] ?? '',
      descripcion: map['descripcion'] ?? '',
      imagen: map['imagen'],
      calificacion: map['calificacion']?.toDouble(),
      servicios: List<String>.from(map['servicios'] ?? []),
    );
  }

  // Método para convertir a Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'ubicacion': ubicacion,
      'descripcion': descripcion,
      'imagen': imagen,
      'calificacion': calificacion,
      'servicios': servicios,
    };
  }

  // Método para copiar con cambios
  Playa copyWith({
    String? id,
    String? nombre,
    String? ubicacion,
    String? descripcion,
    String? imagen,
    double? calificacion,
    List<String>? servicios,
  }) {
    return Playa(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      ubicacion: ubicacion ?? this.ubicacion,
      descripcion: descripcion ?? this.descripcion,
      imagen: imagen ?? this.imagen,
      calificacion: calificacion ?? this.calificacion,
      servicios: servicios ?? this.servicios,
    );
  }
}

// Lista de playas de ejemplo
final List<Playa> playasEjemplo = [
  Playa(
    id: '1',
    nombre: 'Playa del Carmen',
    ubicacion: 'Quintana Roo',
    descripcion: 'Famosa por su vida nocturna y Quinta Avenida',
  ),
  Playa(
    id: '2',
    nombre: 'Cancún',
    ubicacion: 'Quintana Roo',
    descripcion: 'Destino turístico internacional',
  ),
  Playa(
    id: '3',
    nombre: 'Huatulco',
    ubicacion: 'Oaxaca',
    descripcion: 'Bahías con aguas cristalinas',
  ),
  Playa(
    id: '4',
    nombre: 'Puerto Escondido',
    ubicacion: 'Oaxaca',
    descripcion: 'Paraíso para surfistas',
  ),
];