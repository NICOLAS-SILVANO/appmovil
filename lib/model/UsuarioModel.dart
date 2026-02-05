class Usuario {
  int? id;
  String nombre;
  String username;
  String email;
  String password;
  DateTime createdAt;
  bool isActive;

  Usuario({
    this.id,
    required this.nombre,
    required this.username,
    required this.email,
    required this.password,
    required this.createdAt,
    this.isActive = true,
  });

  // Método para convertir a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'username': username,
      'email': email,
      'password': password,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive ? 1 : 0,
    };
  }

  // Método para crear desde JSON
  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'] as int?,
      nombre: json['nombre'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isActive: (json['isActive'] as int?) == 1,
    );
  }
}