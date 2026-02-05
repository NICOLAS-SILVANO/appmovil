import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tahoe/database/database_helper.dart';
import 'package:tahoe/model/UsuarioModel.dart';

class UserController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final ImagePicker _imagePicker = ImagePicker();

  static final UserController _instance = UserController._internal();
  factory UserController() => _instance;
  UserController._internal();

  // Obtener usuario por username
  Future<Usuario?> getUsuarioByUsername(String username) async {
    return await _dbHelper.getUsuarioByUsername(username);
  }

  // Obtener usuario por ID
  Future<Usuario?> getUsuarioById(int id) async {
    return await _dbHelper.getUsuarioById(id);
  }

  // Actualizar usuario
  Future<bool> updateUsuario(Usuario user) async {
    final result = await _dbHelper.updateUsuario(user);
    return result > 0;
  }

  // Tomar foto
  Future<XFile?> takePhoto(BuildContext context) async {
    try {
      if (!await Permission.camera.request().isGranted) {
        _showSnackBar(context, 'Se necesitan permisos de cámara');
        return null;
      }
      return await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );
    } catch (e) {
      _showSnackBar(context, 'Error al abrir la cámara');
      return null;
    }
  }

  // Seleccionar foto
  Future<XFile?> pickPhotoFromGallery(BuildContext context) async {
    try {
      if (!await Permission.photos.request().isGranted) {
        _showSnackBar(context, 'Se necesitan permisos de galería');
        return null;
      }
      return await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );
    } catch (e) {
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
    final db = await _dbHelper.database;
    final result = await db.update(
      'usuarios',
      {'foto_perfil': photoPath},
      where: 'id = ?',
      whereArgs: [userId],
    );
    return result > 0;
  }

  // Guardar foto
  String savePhotoLocally(XFile photo) {
    return photo.path;
  }
}