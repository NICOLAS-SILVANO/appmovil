import 'package:tahoe/model/usuario.dart';

class AuthController {
  static const _maxLoginAttempts = 5;
  static const _lockoutDuration = Duration(minutes: 15);

  // Cache simple en memoria (sin SharedPreferences)
  final Map<String, dynamic> _memoryCache = {};

  // ✅ MÉTODO ORIGINAL
  bool login(String username, String password) {
    try {
      final usuario = Usuario(username: username, password: password);
      return usuario.validarCredenciales();
    } catch (e) {
      print('Error en login: $e');
      return false;
    }
  }

  // ✅ MÉTODO ASÍNCRONO
  Future<bool> loginAsync(String username, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return login(username, password);
  }

  // ✅ VALIDACIÓN DE CAMPOS
  bool validarCampos(String username, String password) {
    return username.isNotEmpty && password.isNotEmpty;
  }

  // 🔐 MÉTODO SEGURO SIMPLIFICADO
  Future<AuthResult> loginSecure(String username, String password) async {
    try {
      // Validar intentos
      if (await _isAccountLocked(username)) {
        return AuthResult.locked;
      }

      // Validar entrada básica
      if (!validarCampos(username, password)) {
        await _recordFailedAttempt(username);
        return AuthResult.invalidInput;
      }

      // Autenticar
      final usuario = Usuario(username: username, password: password);
      final isValid = await usuario.validarCredencialesSecure();

      if (isValid) {
        await _resetFailedAttempts(username);
        await _storeAuthToken(usuario);
        return AuthResult.success;
      } else {
        await _recordFailedAttempt(username);
        return AuthResult.invalidCredentials;
      }
    } catch (e) {
      print('Error en loginSecure: $e');
      return AuthResult.error;
    }
  }

  // ⚠️ CONTROL DE INTENTOS FALLIDOS - EN MEMORIA
  Future<void> _recordFailedAttempt(String username) async {
    try {
      final cacheKey = 'attempts_$username';
      final attempts = (_memoryCache[cacheKey] as int?) ?? 0;
      _memoryCache[cacheKey] = attempts + 1;

      if (attempts + 1 >= _maxLoginAttempts) {
        _memoryCache['lockout_$username'] =
            DateTime.now().add(_lockoutDuration).toIso8601String();
      }
    } catch (e) {
      print('Error registrando intento fallido: $e');
    }
  }

  Future<bool> _isAccountLocked(String username) async {
    try {
      final lockoutUntil = _memoryCache['lockout_$username'] as String?;

      if (lockoutUntil != null) {
        final lockoutTime = DateTime.parse(lockoutUntil);
        if (DateTime.now().isBefore(lockoutTime)) {
          return true;
        } else {
          await _resetFailedAttempts(username);
        }
      }
      return false;
    } catch (e) {
      print('Error verificando bloqueo: $e');
      return false;
    }
  }

  Future<void> _resetFailedAttempts(String username) async {
    try {
      _memoryCache.remove('attempts_$username');
      _memoryCache.remove('lockout_$username');
    } catch (e) {
      print('Error reseteando intentos: $e');
    }
  }

  // 💾 ALMACENAMIENTO EN MEMORIA
  Future<void> _storeAuthToken(Usuario usuario) async {
    try {
      final token = 'token_${usuario.username}_${DateTime.now().millisecondsSinceEpoch}';
      _memoryCache['auth_token'] = token;
      _memoryCache['current_user'] = usuario.toJson();
    } catch (e) {
      print('Error almacenando token: $e');
    }
  }

  // 🚪 LOGOUT
  Future<void> logout() async {
    try {
      _memoryCache.clear();
    } catch (e) {
      print('Error en logout: $e');
    }
  }

  // 📊 OBTENER ESTADO DE SEGURIDAD
  Future<SecurityStatus> getSecurityStatus(String username) async {
    try {
      if (username.isEmpty) {
        return SecurityStatus(failedAttempts: 0, isLocked: false, lockoutTime: null);
      }

      final attempts = (_memoryCache['attempts_$username'] as int?) ?? 0;
      final lockoutUntil = _memoryCache['lockout_$username'] as String?;

      DateTime? lockoutTime;
      bool isLocked = false;

      if (lockoutUntil != null) {
        lockoutTime = DateTime.parse(lockoutUntil);
        isLocked = DateTime.now().isBefore(lockoutTime);

        if (!isLocked) {
          await _resetFailedAttempts(username);
        }
      }

      return SecurityStatus(
        failedAttempts: attempts,
        isLocked: isLocked,
        lockoutTime: lockoutTime,
      );
    } catch (e) {
      print('Error obteniendo estado de seguridad: $e');
      return SecurityStatus(failedAttempts: 0, isLocked: false, lockoutTime: null);
    }
  }

  // 👤 VERIFICAR AUTENTICACIÓN
  Future<bool> isUserAuthenticated() async {
    try {
      final token = _memoryCache['auth_token'] as String?;
      return token != null && token.isNotEmpty;
    } catch (e) {
      print('Error verificando autenticación: $e');
      return false;
    }
  }

  // 👤 OBTENER USUARIO ACTUAL
  Future<Usuario?> getCurrentUser() async {
    try {
      final userData = _memoryCache['current_user'] as Map<String, dynamic>?;
      if (userData != null) {
        return Usuario.fromJson(userData);
      }
      return null;
    } catch (e) {
      print('Error obteniendo usuario actual: $e');
      return null;
    }
  }
}

// 🎯 ENUM DE RESULTADOS
enum AuthResult {
  success,
  invalidCredentials,
  invalidInput,
  locked,
  error
}

// 📊 ESTADO DE SEGURIDAD
class SecurityStatus {
  final int failedAttempts;
  final bool isLocked;
  final DateTime? lockoutTime;

  SecurityStatus({
    required this.failedAttempts,
    required this.isLocked,
    this.lockoutTime,
  });
}