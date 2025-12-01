class UserModel {
  int? id;
  String nombre;
  String email;
  String tipoUsuario;
  int edad;
  String nacionalidad;
  String intereses;
  String? fotoPerfil; // Ruta de la foto
  DateTime fechaCreacion;
  DateTime? fechaActualizacion;

  UserModel({
    this.id,
    required this.nombre,
    required this.email,
    required this.tipoUsuario,
    required this.edad,
    required this.nacionalidad,
    required this.intereses,
    this.fotoPerfil,
    required this.fechaCreacion,
    this.fechaActualizacion,
  }) {
    // ✅ VALIDACIONES EN EL CONSTRUCTOR
    _validateFields();
  }

  // ✅ VALIDACIÓN DE CAMPOS OBLIGATORIOS
  void _validateFields() {
    if (nombre.isEmpty) {
      throw ArgumentError('El nombre no puede estar vacío');
    }
    if (email.isEmpty || !_isValidEmail(email)) {
      throw ArgumentError('El email no es válido');
    }
    if (tipoUsuario.isEmpty) {
      throw ArgumentError('El tipo de usuario no puede estar vacío');
    }
    if (edad < 0 || edad > 120) {
      throw ArgumentError('La edad debe estar entre 0 y 120 años');
    }
    if (nacionalidad.isEmpty) {
      throw ArgumentError('La nacionalidad no puede estar vacía');
    }
    if (intereses.isEmpty) {
      throw ArgumentError('Los intereses no pueden estar vacíos');
    }
  }

  // ✅ VALIDACIÓN DE EMAIL
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return emailRegex.hasMatch(email);
  }

  // ✅ FACTORY CON MANEJO DE ERRORES MEJORADO
  factory UserModel.fromMap(Map<String, dynamic> map) {
    try {
      // ✅ VALIDAR QUE EL MAP NO SEA NULO O VACÍO
      if (map.isEmpty) {
        throw FormatException('El mapa de datos está vacío');
      }

      // ✅ VALIDAR Y OBTENER CAMPOS REQUERIDOS CON VALORES POR DEFECTO SEGUROS
      final id = map['id'] as int?;

      final nombre = _parseString(map['nombre'], 'Nombre');
      final email = _parseString(map['email'], 'Email');
      final tipoUsuario = _parseString(map['tipoUsuario'], 'TipoUsuario', defaultValue: 'Usuario');
      final nacionalidad = _parseString(map['nacionalidad'], 'Nacionalidad', defaultValue: 'No especificada');
      final intereses = _parseString(map['intereses'], 'Intereses', defaultValue: 'No especificados');

      final edad = _parseInt(map['edad'], 'Edad', defaultValue: 0);
      final fotoPerfil = map['fotoPerfil'] as String?;

      // ✅ MANEJO SEGURO DE FECHAS
      final fechaCreacion = _parseDateTime(map['fechaCreacion'], 'fechaCreacion') ?? DateTime.now();
      final fechaActualizacion = _parseDateTime(map['fechaActualizacion'], 'fechaActualizacion');

      return UserModel(
        id: id,
        nombre: nombre,
        email: email,
        tipoUsuario: tipoUsuario,
        edad: edad,
        nacionalidad: nacionalidad,
        intereses: intereses,
        fotoPerfil: fotoPerfil,
        fechaCreacion: fechaCreacion,
        fechaActualizacion: fechaActualizacion,
      );
    } catch (e) {
      print('❌ Error en UserModel.fromMap: $e');
      print('📋 Datos recibidos: $map');
      rethrow;
    }
  }

  // ✅ MÉTODOS AUXILIARES PARA PARSING SEGURO
  static String _parseString(dynamic value, String fieldName, {String defaultValue = ''}) {
    if (value == null) return defaultValue;
    if (value is String) return value.trim().isEmpty ? defaultValue : value.trim();
    return value.toString().trim();
  }

  static int _parseInt(dynamic value, String fieldName, {int defaultValue = 0}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed ?? defaultValue;
    }
    if (value is double) return value.toInt();
    return defaultValue;
  }

  static DateTime? _parseDateTime(dynamic value, String fieldName) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        print('⚠️ Error parseando fecha $fieldName: $value');
        return null;
      }
    }
    return null;
  }

  // ✅ TO MAP MEJORADO
  Map<String, dynamic> toMap() {
    try {
      return {
        if (id != null) 'id': id,
        'nombre': nombre,
        'email': email,
        'tipoUsuario': tipoUsuario,
        'edad': edad,
        'nacionalidad': nacionalidad,
        'intereses': intereses,
        'fotoPerfil': fotoPerfil,
        'fechaCreacion': fechaCreacion.toIso8601String(),
        if (fechaActualizacion != null)
          'fechaActualizacion': fechaActualizacion!.toIso8601String(),
      };
    } catch (e) {
      print('❌ Error en UserModel.toMap: $e');
      rethrow;
    }
  }

  // ✅ COPYWITH MEJORADO
  UserModel copyWith({
    int? id,
    String? nombre,
    String? email,
    String? tipoUsuario,
    int? edad,
    String? nacionalidad,
    String? intereses,
    String? fotoPerfil,
    DateTime? fechaCreacion,
    DateTime? fechaActualizacion,
  }) {
    return UserModel(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      email: email ?? this.email,
      tipoUsuario: tipoUsuario ?? this.tipoUsuario,
      edad: edad ?? this.edad,
      nacionalidad: nacionalidad ?? this.nacionalidad,
      intereses: intereses ?? this.intereses,
      fotoPerfil: fotoPerfil ?? this.fotoPerfil,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
    );
  }

  // ✅ MÉTODOS ADICIONALES UTILES

  // Verificar si el usuario tiene foto de perfil
  bool get tieneFotoPerfil => fotoPerfil != null && fotoPerfil!.isNotEmpty;

  // Obtener iniciales para avatar
  String get iniciales {
    final partes = nombre.split(' ');
    if (partes.length >= 2) {
      return '${partes[0][0]}${partes[1][0]}'.toUpperCase();
    } else if (nombre.isNotEmpty) {
      return nombre.substring(0, 1).toUpperCase();
    }
    return 'U';
  }

  // Edad como string formateada
  String get edadFormateada => '$edad años';

  // Fecha de creación formateada
  String get fechaCreacionFormateada {
    return '${fechaCreacion.day}/${fechaCreacion.month}/${fechaCreacion.year}';
  }

  // Verificar si el usuario es nuevo (creado en los últimos 7 días)
  bool get esUsuarioNuevo {
    final diferencia = DateTime.now().difference(fechaCreacion);
    return diferencia.inDays <= 7;
  }

  // ✅ OVERRIDE DE toString PARA DEBUG
  @override
  String toString() {
    return 'UserModel{'
        'id: $id, '
        'nombre: $nombre, '
        'email: $email, '
        'tipoUsuario: $tipoUsuario, '
        'edad: $edad, '
        'nacionalidad: $nacionalidad, '
        'intereses: $intereses, '
        'fotoPerfil: ${fotoPerfil != null ? "Sí" : "No"}, '
        'fechaCreacion: $fechaCreacion'
        '}';
  }

  // ✅ OVERRIDE DE equals Y hashCode
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          email == other.email;

  @override
  int get hashCode => id.hashCode ^ email.hashCode;

  // ✅ MÉTODO PARA CREAR USUARIO POR DEFECTO (ÚTIL PARA TESTING)
  factory UserModel.defaultUser() {
    return UserModel(
      nombre: 'Usuario Nuevo',
      email: 'usuario@ejemplo.com',
      tipoUsuario: 'Turista',
      edad: 25,
      nacionalidad: 'Mexicano',
      intereses: 'Viajes, Naturaleza',
      fechaCreacion: DateTime.now(),
    );
  }

  // ✅ MÉTODO PARA VALIDAR DATOS SIN LANZAR EXCEPCIÓN
  static List<String>? validateFields({
    required String nombre,
    required String email,
    required int edad,
    required String nacionalidad,
    required String intereses,
  }) {
    final errors = <String>[];

    if (nombre.isEmpty) {
      errors.add('El nombre es requerido');
    } else if (nombre.length < 2) {
      errors.add('El nombre debe tener al menos 2 caracteres');
    }

    if (email.isEmpty) {
      errors.add('El email es requerido');
    } else {
      final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
      if (!emailRegex.hasMatch(email)) {
        errors.add('El formato del email no es válido');
      }
    }

    if (edad < 1 || edad > 120) {
      errors.add('La edad debe estar entre 1 y 120 años');
    }

    if (nacionalidad.isEmpty) {
      errors.add('La nacionalidad es requerida');
    }

    if (intereses.isEmpty) {
      errors.add('Los intereses son requeridos');
    } else if (intereses.length < 3) {
      errors.add('Los intereses deben ser más específicos');
    }

    return errors.isNotEmpty ? errors : null;
  }
}