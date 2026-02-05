import 'dart:convert';
import 'package:crypto/crypto.dart';

class Usuario {
  final String username;
  final String password;
  final DateTime? createdAt;
  final bool isActive;

  Usuario({
    required this.username,
    required this.password,
    this.createdAt,
    this.isActive = true,
  });

  // ✅ MÉTODO ORIGINAL REQUERIDO
  bool validarCredenciales() {
    // Lógica de validación básica
    // En una app real, aquí iría la validación contra base de datos
    return _validateAgainstHardcoded() || _validateAgainstPattern();
  }

  // ✅ MÉTODO SEGURO MEJORADO
  Future<bool> validarCredencialesSecure() async {
    // Validación más segura con hash
    try {
      final hashedPassword = await _hashPassword(password);
      return await _validateCredentialsSecure(username, hashedPassword);
    } catch (e) {
      print('Error en validación segura: $e');
      return false;
    }
  }

  // 🔐 VALIDACIÓN CONTRA DATOS PREDEFINIDOS (para demo)
  bool _validateAgainstHardcoded() {
    final validUsers = {
      'admin': 'admin123',
      'usuario': 'password123',
      'test': 'test123',
      'nicolas': 'nicolas123',
    };

    return validUsers[username] == password;
  }

  // 🔐 VALIDACIÓN POR PATRÓN (para demo)
  bool _validateAgainstPattern() {
    // Patrón simple para demo: usuario y contraseña iguales
    if (username == password) return true;

    // Validar formato email con contraseña "password"
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (emailRegex.hasMatch(username) && password == 'password') return true;

    return false;
  }

  // 🔑 VALIDACIÓN SEGURA
  Future<bool> _validateCredentialsSecure(String user, String hashedPassword) async {
    // En una implementación real, esto validaría contra una base de datos
    // con contraseñas hasheadas

    final validUsersHashed = {
      'admin': await _hashPassword('admin123'),
      'usuario': await _hashPassword('password123'),
      'test': await _hashPassword('test123'),
    };

    return validUsersHashed[user] == hashedPassword;
  }

  // 🔒 HASH DE CONTRASEÑA
  Future<String> _hashPassword(String plainPassword) async {
    // En una implementación real, usaríamos bcrypt o argon2
    // Por ahora usamos un hash simple para demo


    final bytes = utf8.encode(plainPassword + _getSalt());
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  String _getSalt() {
    // Salt simple para demo - en producción usar salt único por usuario
    return 'tahoe_salt_2024';
  }

  // 📊 CONVERSIÓN A JSON
  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'isActive': isActive,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  // 📥 CREACIÓN DESDE JSON
  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      username: json['username'] ?? '',
      password: json['password'] ?? '',
      isActive: json['isActive'] ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
    );
  }

  // 🔄 COMPARACIÓN DE USUARIOS
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Usuario &&
        other.username == username &&
        other.password == password;
  }

  @override
  int get hashCode => username.hashCode ^ password.hashCode;

  // 📝 REPRESENTACIÓN EN STRING
  @override
  String toString() {
    return 'Usuario(username: $username, isActive: $isActive)';
  }
}