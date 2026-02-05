class Listhistoriasf {
  String nombre;
  String ubicacion;
  DateTime fecha;
  String descripcion;

  Listhistoriasf({
    required this.nombre,
    required this.ubicacion,
    required this.fecha,
    required this.descripcion
  });

  static List<Listhistoriasf> all() {
    Listhistoriasf e1 = Listhistoriasf(
      nombre: 'boby',
      ubicacion: 'barrio guadalupe',
      fecha: DateTime(2023, 6, 1),
      descripcion: 'es un perro muy amigable',
    );
    Listhistoriasf e2 = Listhistoriasf(
      nombre: 'max',
      ubicacion: 'barrio la florida',
      fecha: DateTime(2023, 5, 15),
      descripcion: 'le gusta jugar con otros perros',
    );
    Listhistoriasf e3 = Listhistoriasf(
      nombre: 'rocky',
      ubicacion: 'barrio san juan',
      fecha: DateTime(2023, 4, 20),
      descripcion: 'es muy protector con su familia',
    );


    return [e1, e2,e3];
  }
}
