import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tahoe/database/database_helper.dart';
import 'package:tahoe/model/UsuarioModel.dart';

enum AuthResult { success, invalidCredentials, locked, error }

class AuthController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Variables de estado de seguridad (Temporales en memoria)
  static int _failedAttempts = 0;
  static bool _isLocked = false;
  static DateTime? _lockoutTime;

  Future<AuthResult> loginSecure(String username, String password) async {
    // Verificar bloqueo
    if (_isLocked && _lockoutTime != null) {
      if (DateTime.now().isBefore(_lockoutTime!)) return AuthResult.locked;
      _isLocked = false;
      _failedAttempts = 0;
    }

    try {
      // Consultar base de datos
      bool esValido = await _dbHelper.validarCredenciales(username, password);

      if (esValido) {
        _failedAttempts = 0;

        // Obtener y guardar usuario completo
        final usuario = await _getUsuarioByUsername(username);

        if (usuario != null) {
          // ✅ CORREGIDO: Guardar TODOS los datos del usuario
          await _saveUserSession(usuario);

          // Verificar que realmente se guardó
          final prefs = await SharedPreferences.getInstance();
          final saved = prefs.getBool('isLoggedIn') ?? false;

          if (!saved) {
            print('Error: No se pudo guardar la sesión');
            return AuthResult.error;
          }

          return AuthResult.success;
        } else {
          return AuthResult.error;
        }
      } else {
        _failedAttempts++;
        if (_failedAttempts >= 5) {
          _isLocked = true;
          _lockoutTime = DateTime.now().add(const Duration(minutes: 5));
          return AuthResult.locked;
        }
        return AuthResult.invalidCredentials;
      }
    } catch (e) {
      print('Error en login: $e');
      return AuthResult.error;
    }
  }

  // Método auxiliar para obtener usuario por username
  Future<Usuario?> _getUsuarioByUsername(String username) async {
    try {
      final db = await _dbHelper.database;
      final result = await db.query(
        'usuarios',
        where: 'username = ?',
        whereArgs: [username],
      );

      if (result.isNotEmpty) {
        final map = result.first;
        return Usuario(
          id: map['id'] as int?,
          nombre: map['nombre'] as String,
          username: map['username'] as String,
          email: map['email'] as String,
          password: map['password'] as String,
          createdAt: DateTime.parse(map['createdAt'] as String),
          isActive: (map['isActive'] as int) == 1,
        );
      }
      return null;
    } catch (e) {
      print('Error obteniendo usuario: $e');
      return null;
    }
  }

  // ✅ MÉTODO CORREGIDO: Guardar TODOS los datos del usuario
  Future<void> _saveUserSession(Usuario user) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 1. Estado de autenticación
      await prefs.setBool('isLoggedIn', true);
      await prefs.setInt('userId', user.id ?? 0);

      // 2. ✅ DATOS COMPLETOS DEL PERFIL (Esto es lo que faltaba)
      await prefs.setString('nombre', user.nombre);
      await prefs.setString('email', user.email);
      await prefs.setString('username', user.username);

      // 3. Datos adicionales (opcionales)
      await prefs.setString('createdAt', user.createdAt.toIso8601String());
      await prefs.setBool('isActive', user.isActive);

      print('✅ Datos de usuario guardados en SharedPreferences:');
      print('   - nombre: ${user.nombre}');
      print('   - email: ${user.email}');
      print('   - username: ${user.username}');
      print('   - userId: ${user.id}');

    } catch (e) {
      print('Error guardando sesión: $e');
      rethrow;
    }
  }

  // Método para cargar sesión guardada
  static Future<Usuario?> loadSavedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

      if (!isLoggedIn) return null;

      final userId = prefs.getInt('userId');
      if (userId != null) {
        // Intentar cargar desde SharedPreferences primero
        final nombre = prefs.getString('nombre');
        final email = prefs.getString('email');
        final username = prefs.getString('username');
        final createdAtStr = prefs.getString('createdAt');
        final isActive = prefs.getBool('isActive') ?? false;

        // Si tenemos todos los datos en SharedPreferences, usarlos
        if (nombre != null && email != null && username != null && createdAtStr != null) {
          return Usuario(
            id: userId,
            nombre: nombre,
            username: username,
            email: email,
            password: '', // No guardamos la contraseña
            createdAt: DateTime.parse(createdAtStr),
            isActive: isActive,
          );
        }

        // Si faltan datos, cargar de la base de datos
        final dbHelper = DatabaseHelper.instance;
        final db = await dbHelper.database;
        final result = await db.query(
          'usuarios',
          where: 'id = ?',
          whereArgs: [userId],
        );

        if (result.isNotEmpty) {
          final map = result.first;
          return Usuario(
            id: map['id'] as int?,
            nombre: map['nombre'] as String,
            username: map['username'] as String,
            email: map['email'] as String,
            password: map['password'] as String,
            createdAt: DateTime.parse(map['createdAt'] as String),
            isActive: (map['isActive'] as int) == 1,
          );
        }
      }
      return null;
    } catch (e) {
      print('Error loading saved session: $e');
      return null;
    }
  }

  // ✅ Método para obtener datos del usuario actual (para MenuPrincipal)
  static Future<Map<String, String?>> getCurrentUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return {
        'nombre': prefs.getString('nombre'),
        'email': prefs.getString('email'),
        'username': prefs.getString('username'),
      };
    } catch (e) {
      print('Error obteniendo datos del usuario: $e');
      return {};
    }
  }

  // Cerrar sesión
  static Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      print('✅ Sesión cerrada y datos eliminados');
    } catch (e) {
      print('Error en logout: $e');
    }
  }

  // Verificar si hay sesión activa
  static Future<bool> isUserLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
      final userId = prefs.getInt('userId');

      return isLoggedIn && userId != null && userId > 0;
    } catch (e) {
      print('Error verificando sesión: $e');
      return false;
    }
  }

  // Obtener ID de usuario logueado
  static Future<int?> getCurrentUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt('userId');
    } catch (e) {
      print('Error obteniendo userId: $e');
      return null;
    }
  }

  // Obtener username del usuario logueado
  static Future<String?> getCurrentUsername() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('username');
    } catch (e) {
      print('Error obteniendo username: $e');
      return null;
    }
  }

  // ✅ Método para obtener NOMBRE del usuario logueado
  static Future<String?> getCurrentUserName() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('nombre');
    } catch (e) {
      print('Error obteniendo nombre: $e');
      return null;
    }
  }

  // ✅ Método para obtener EMAIL del usuario logueado
  static Future<String?> getCurrentUserEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('email');
    } catch (e) {
      print('Error obteniendo email: $e');
      return null;
    }
  }

  // Retorna el estado actual para la UI
  Map<String, dynamic> getSecurityStatus() {
    return {
      'attempts': _failedAttempts,
      'isLocked': _isLocked,
      'lockoutTime': _lockoutTime,
    };
  }
}