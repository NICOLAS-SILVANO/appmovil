import 'package:tahoe/database/database_helper.dart';
import 'package:tahoe/model/UsuarioModel.dart';

class RegistroController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Validación básica del nombre
  String? validarNombre(String? value) {
    if (value == null || value.isEmpty) {
      return 'Ingrese su nombre';
    }
    return null;
  }

  // Validación básica del usuario
  String? validarUsuario(String? value) {
    if (value == null || value.isEmpty) {
      return 'Ingrese un usuario';
    }
    return null;
  }

  // Validación básica del email
  String? validarEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Ingrese un correo';
    }
    if (!value.contains('@')) {
      return 'Correo no válido';
    }
    return null;
  }

  // Validación básica de la contraseña
  String? validarPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Ingrese una contraseña';
    }
    if (value.length < 6) {
      return 'Mínimo 6 caracteres';
    }
    return null;
  }

  // Validación de confirmación de contraseña
  String? validarConfirmPassword(String? value, String originalPassword) {
    if (value == null || value.isEmpty) {
      return 'Confirme la contraseña';
    }
    if (value != originalPassword) {
      return 'No coinciden';
    }
    return null;
  }

  // Método principal de registro simplificado
  Future<bool> registrarUsuario({
    required String nombre,
    required String usuario,
    required String email,
    required String password,
  }) async {
    try {
      // Crear usuario con el modelo actualizado
      final usuarioNuevo = Usuario(
        nombre: nombre, // Agregado
        username: usuario,
        email: email, // Agregado
        password: password,
        createdAt: DateTime.now(),
        isActive: true,
      );

      // Intentar guardar en la base de datos
      final resultado = await _dbHelper.insertUsuario(usuarioNuevo, nombre, email);

      // Si se guardó correctamente (resultado > 0), es exitoso
      return resultado > 0;

    } catch (e) {
      print('Error en registro: $e');
      return false;
    }
  }
}