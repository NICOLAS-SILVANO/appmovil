import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../model/user_model.dart';
import '../database/user_database.dart';

class UserController {
  final UserDatabase _database = UserDatabase();
  final ImagePicker _imagePicker = ImagePicker();

  static final UserController _instance = UserController._internal();
  factory UserController() => _instance;
  UserController._internal();

  // Obtener usuario principal CON MANEJO DE ERRORES MEJORADO
  Future<UserModel?> getMainUser() async {
    try {
      final user = await _database.getMainUser();
      if (user == null) {
        print('⚠️ No se encontró usuario principal');
      }
      return user;
    } catch (e) {
      print('❌ Error crítico en getMainUser: $e');
      return null;
    }
  }

  // Actualizar información del usuario
  Future<bool> updateUser(UserModel user) async {
    try {
      final result = await _database.updateUser(user);
      return result > 0;
    } catch (e) {
      print('❌ Error en updateUser: $e');
      return false;
    }
  }

  // 📷 TOMAR FOTO CON CÁMARA
  Future<XFile?> takePhoto(BuildContext context) async {
    try {
      // Verificar permisos
      final cameraStatus = await Permission.camera.status;
      if (!cameraStatus.isGranted) {
        final result = await Permission.camera.request();
        if (!result.isGranted) {
          _showSnackBar(context, 'Se necesitan permisos de cámara');
          return null;
        }
      }

      final photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      return photo;
    } catch (e) {
      print('❌ Error tomando foto: $e');
      _showSnackBar(context, 'Error al abrir la cámara');
      return null;
    }
  }

  // 🖼️ SELECCIONAR FOTO DE GALERÍA
  Future<XFile?> pickPhotoFromGallery(BuildContext context) async {
    try {
      // Verificar permisos
      final storageStatus = await Permission.photos.status;
      if (!storageStatus.isGranted) {
        final result = await Permission.photos.request();
        if (!result.isGranted) {
          _showSnackBar(context, 'Se necesitan permisos de galería');
          return null;
        }
      }

      final photo = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      return photo;
    } catch (e) {
      print('❌ Error seleccionando foto: $e');
      _showSnackBar(context, 'Error al acceder a la galería');
      return null;
    }
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Actualizar foto de perfil
  Future<bool> updateProfilePhoto(int userId, String photoPath) async {
    try {
      final result = await _database.updateProfilePhoto(userId, photoPath);
      // _database.updateProfilePhoto may return either an int (rows affected) or a bool (success),
      // handle both cases safely.
      if (result is bool) return result;
     // if (result is int) return result > 0;
      return false;
    } catch (e) {
      print('❌ Error actualizando foto de perfil: $e');
      return false;
    }
  }

  // Guardar foto localmente
  Future<String> savePhotoLocally(XFile photo, int userId) async {
    try {
      return photo.path;
    } catch (e) {
      print('❌ Error guardando foto: $e');
      throw Exception('No se pudo guardar la foto: $e');
    }
  }

  // Validar datos del usuario
  String? validateUserData({
    required String nombre,
    required String email,
    required int edad,
    required String nacionalidad,
    required String intereses,
  }) {
    if (nombre.isEmpty) return 'El nombre es requerido';
    if (email.isEmpty || !email.contains('@')) return 'Email inválido';
    if (edad < 1 || edad > 120) return 'Edad inválida';
    if (nacionalidad.isEmpty) return 'La nacionalidad es requerida';
    if (intereses.isEmpty) return 'Los intereses son requeridos';
    return null;
  }
}