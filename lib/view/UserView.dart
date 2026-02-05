import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tahoe/theme/tema.dart';
import 'package:tahoe/controller/user_controller.dart';
import 'package:tahoe/model/UsuarioModel.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tahoe/view/MenuPrincipal.dart';
import 'MenuPrincipal.dart';

class AsesorViewEditable extends StatefulWidget {
  const AsesorViewEditable({super.key});

  @override
  State<AsesorViewEditable> createState() => _AsesorViewEditableState();
}

class _AsesorViewEditableState extends State<AsesorViewEditable> {
  final UserController _userController = UserController();
  Usuario? _currentUser; // Cambiado de UsuarioModel a Usuario
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isUpdatingPhoto = false;

  // Controladores para el formulario
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    try {
      setState(() => _isLoading = true);

      // Obtener datos de SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

      if (!isLoggedIn) {
        if (mounted) {
          setState(() => _isLoading = false);
          _showErrorSnackBar('No hay usuario logueado');
        }
        return;
      }

      final userId = prefs.getInt('userId');
      final username = prefs.getString('username');

      if (userId == null || username == null) {
        if (mounted) {
          setState(() => _isLoading = false);
          _showErrorSnackBar('Datos de usuario incompletos');
        }
        return;
      }

      // Obtener usuario de la base de datos usando UserController
      final user = await _userController.getUsuarioByUsername(username);

      if (user == null) {
        // Si no se encuentra por username, intentar por ID
        final userById = await _userController.getUsuarioById(userId);

        if (userById == null) {
          if (mounted) {
            setState(() => _isLoading = false);
            _showErrorSnackBar('Usuario no encontrado en la base de datos');
          }
          return;
        }

        _currentUser = userById;
      } else {
        _currentUser = user;
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _initializeControllers();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showErrorSnackBar('Error cargando perfil: $e');
        print('Error en _loadCurrentUser: $e');
      }
    }
  }

  void _initializeControllers() {
    if (_currentUser != null) {
      _nombreController.text = _currentUser!.nombre;
      _emailController.text = _currentUser!.email;
      _usernameController.text = _currentUser!.username;
    }
  }

  @override
  Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Mi Perfil'),
      backgroundColor: MiTema.verde,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: MiTema.crema),
        onPressed: () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => MenuPrincipal(
           currentIndex: 0,
          )),
        ),
      ),
      actions: [
        if (!_isEditing && _currentUser != null && !_isUpdatingPhoto)
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _startEditing,
          ),
        if (_isEditing && !_isUpdatingPhoto)
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: _cancelEditing,
          ),
      ],
    ),
    body: Stack(
      children: [
        _buildMainContent(),
        if (_isUpdatingPhoto) _buildPhotoLoadingOverlay(),
      ],
    ),
  );
}

  Widget _buildMainContent() {
    if (_isLoading) {
      return  Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: MiTema.verde),
            SizedBox(height: 16),
            Text('Cargando perfil...'),
          ],
        ),
      );
    }

    if (_currentUser == null) {
      return _buildErrorWidget();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          _buildProfileHeader(),
          const SizedBox(height: 30),
          _isEditing ? _buildEditForm() : _buildUserInfo(),
        ],
      ),
    );
  }

  Widget _buildPhotoLoadingOverlay() {
    return Container(
      color: Colors.black54,
      child: const Center(child: CircularProgressIndicator(color: Colors.white)),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'No se pudo cargar el perfil',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Asegúrate de haber iniciado sesión',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadCurrentUser,
              style: ElevatedButton.styleFrom(
                backgroundColor: MiTema.verde,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        GestureDetector(
          onTap: _isEditing && !_isUpdatingPhoto ? _showPhotoOptions : null,
          child: Stack(
            children: [
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _isEditing ? MiTema.verde : Colors.grey, width: 2),
                  boxShadow: [
                    BoxShadow(
                      //color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: _buildUserAvatar(),
                ),
              ),
              if (_isEditing && !_isUpdatingPhoto)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: MiTema.verde,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (!_isEditing)
          Column(
            children: [
              Text(
                _currentUser!.nombre,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '@${_currentUser!.username}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildUserAvatar() {
    // Crear iniciales a partir del nombre
    final name = _currentUser?.nombre ?? '';
    String initials = '?';
    if (name.isNotEmpty) {
      final parts = name.split(' ');
      initials = parts.length >= 2
          ? '${parts[0][0]}${parts[1][0]}'
          : name[0];
    }

    return Container(
      color: MiTema.verde,
      child: Center(
        child: Text(
          initials.toUpperCase(),
          style: TextStyle(
            fontSize: 50,
            color: MiTema.crema,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: MiTema.crema,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: MiTema.verde.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Información del Perfil',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: MiTema.verde,
            ),
          ),
          const SizedBox(height: 20),
          _buildInfoItem('Nombre:', _currentUser!.nombre, Icons.person),
          const SizedBox(height: 12),
          _buildInfoItem('Usuario:', _currentUser!.username, Icons.alternate_email),
          const SizedBox(height: 12),
          _buildInfoItem('Email:', _currentUser!.email, Icons.email),
          const SizedBox(height: 12),
          _buildInfoItem('Fecha de registro:',
            '${_currentUser!.createdAt.day}/${_currentUser!.createdAt.month}/${_currentUser!.createdAt.year}',
            Icons.calendar_today),
          const SizedBox(height: 12),
          _buildInfoItem('Estado:', _currentUser!.isActive ? 'Activo' : 'Inactivo',
            _currentUser!.isActive ? Icons.check_circle : Icons.remove_circle),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: MiTema.verde, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEditForm() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Editar Perfil',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Actualiza tu información personal',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 20),
            _buildTextField(_nombreController, 'Nombre', Icons.person),
            const SizedBox(height: 16),
            _buildTextField(_usernameController, 'Nombre de usuario', Icons.person_outline,
             // readOnly: true,
            ),
            const SizedBox(height: 16),
            _buildTextField(_emailController, 'Email', Icons.email,
              TextInputType.emailAddress),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _cancelEditing,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      side: BorderSide(color: MiTema.verde),
                    ),
                    child: Text(
                      'Cancelar',
                      style: TextStyle(color: MiTema.verde, fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveChanges,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MiTema.verde,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Guardar Cambios',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, [
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
  ]) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      readOnly: readOnly,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: MiTema.verde),
        prefixIcon: Icon(icon, color: MiTema.verde),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: MiTema.verde, width: 2),
        ),
        filled: readOnly,
        fillColor: readOnly ? Colors.grey[100] : Colors.transparent,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      style: TextStyle(
        color: readOnly ? Colors.grey[600] : Colors.black87,
      ),
    );
  }

  void _startEditing() {
    setState(() => _isEditing = true);
  }

  void _cancelEditing() {
    setState(() {
      _isEditing = false;
      _initializeControllers();
    });
  }

  Future<void> _saveChanges() async {
    if (_currentUser == null) return;

    // Validar campos obligatorios
    if (_nombreController.text.isEmpty) {
      _showErrorSnackBar('El nombre es obligatorio');
      return;
    }

    if (_emailController.text.isEmpty) {
      _showErrorSnackBar('El email es obligatorio');
      return;
    }

    // Actualizar usuario
    final updatedUser = Usuario( // Cambiado de UsuarioModel a Usuario
      id: _currentUser!.id,
      nombre: _nombreController.text.trim(),
      username: _currentUser!.username,
      email: _emailController.text.trim(),
      password: _currentUser!.password,
      createdAt: _currentUser!.createdAt,
      isActive: _currentUser!.isActive,
    );

    // Mostrar loading
    setState(() => _isLoading = true);

    try {
      final success = await _userController.updateUsuario(updatedUser);

      if (success) {
        // Actualizar SharedPreferences con los nuevos datos
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('nombre', updatedUser.nombre);
        await prefs.setString('email', updatedUser.email);

        setState(() {
          _currentUser = updatedUser;
          _isEditing = false;
          _isLoading = false;
        });
        _showSuccessSnackBar('Perfil actualizado correctamente');
      } else {
        setState(() => _isLoading = false);
        _showErrorSnackBar('Error al actualizar el perfil');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Error: $e');
    }
  }

  Future<void> _showPhotoOptions() async {
    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Cambiar foto de perfil',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: MiTema.verde,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.photo_camera, color: MiTema.verde),
                title: const Text('Tomar foto'),
                onTap: () {
                  Navigator.pop(context);
                  _takePhotoWithCamera();
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library, color: MiTema.verde),
                title: const Text('Seleccionar de galería'),
                onTap: () {
                  Navigator.pop(context);
                  _pickPhotoFromGallery();
                },
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancelar',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _takePhotoWithCamera() async {
    setState(() => _isUpdatingPhoto = true);
    try {
      final photo = await _userController.takePhoto(context);
      if (photo != null && mounted) {
        _showSuccessSnackBar('Foto actualizada (simulación)');
      }
    } finally {
      if (mounted) setState(() => _isUpdatingPhoto = false);
    }
  }

  Future<void> _pickPhotoFromGallery() async {
    setState(() => _isUpdatingPhoto = true);
    try {
      final photo = await _userController.pickPhotoFromGallery(context);
      if (photo != null && mounted) {
        _showSuccessSnackBar('Foto actualizada (simulación)');
      }
    } finally {
      if (mounted) setState(() => _isUpdatingPhoto = false);
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    super.dispose();
  }
}