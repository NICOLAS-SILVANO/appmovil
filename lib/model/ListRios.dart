class ListRios {
  String nombre;
  String ubicacion;
  int precio;
  String servicio;

  ListRios({
    required this.nombre,
    required this.ubicacion,
    required this.precio,
    required this.servicio
  });

  static List<ListRios> all() {
    ListRios e1 = ListRios(
      nombre: 'Río Colorado',
      ubicacion: 'Cataratas del Iguazú',
      precio: 1200,
      servicio: 'Tour completo por las cataratas con guía especializado',
    );
    ListRios e2 = ListRios(
      nombre: 'Río Amazonas',
      ubicacion: 'Selva Amazónica',
      precio: 1500,
      servicio: 'Expedición por la selva y navegación fluvial',
    );
        ListRios e3 = ListRios(
      nombre: 'jatate lodoso',
      ubicacion: 'Selva de los monos',
      precio: 0,
      servicio: 'una experiencia dado por los monos por el río con monos',
    );

    return [e1, e2,e3];
  }
}
