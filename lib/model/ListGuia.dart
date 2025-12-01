class Listguia {
 // String photo;
  String nombre;
  int numero;
  String email;
  int precio;
  String servicio;

  Listguia({
    //required this.photo,
    required this.nombre,
    required this.numero,
    required this.email,
    required this.precio,
    required this.servicio
  });

  static List<Listguia> all() {
    Listguia e1 = Listguia(
     // photo: 'fondo.jpg',
      nombre: 'nicolas',
      numero: 9161875642,
      email: 'nicolas@gmail.com',
      precio: 1200,
      servicio: 'soy el mas insano de la zona , si aceptas ser tu guia , te detonare en medio del bosque ',
    );
     Listguia e2 = Listguia(
     // photo: 'logo.png',
      nombre: 'juan federico',
      numero: 26774374,
      email: 'juanfederico@gmail.com',
      precio: 1500,
      servicio: 'Le gusta el pitoflan ',
    );

    return [e1,e2];
  }
}
