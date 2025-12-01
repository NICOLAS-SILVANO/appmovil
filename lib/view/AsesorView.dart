import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tahoe/theme/tema.dart';
import 'package:tahoe/controller/user_controller.dart';
import 'package:tahoe/model/user_model.dart';
import 'package:tahoe/theme/tema.dart';

class AsesorViewEditable extends StatefulWidget {
  const AsesorViewEditable({super.key});

  @override
  State<AsesorViewEditable> createState() => _AsesorViewEditableState();
}

class _AsesorViewEditableState extends State<AsesorViewEditable> {
  final UserController _userController = UserController();
  UserModel? _currentUser;
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isUpdatingPhoto = false;

  // Controladores para el formulario de edición
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _edadController = TextEditingController();
  final TextEditingController _nacionalidadController = TextEditingController();
  final TextEditingController _interesesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = await _userController.getMainUser();
      if (mounted) {
        setState(() {
          _currentUser = user;
          _isLoading = false;
        });
        _initializeControllers();
      }
    } catch (e) {
      print('❌ Error cargando datos del usuario: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        _showErrorSnackBar('Error cargando perfil');
      }
    }
  }

  void _initializeControllers() {
    if (_currentUser != null) {
      _nombreController.text = _currentUser!.nombre;
      _emailController.text = _currentUser!.email;
      _edadController.text = _currentUser!.edad.toString();
      _nacionalidadController.text = _currentUser!.nacionalidad;
      _interesesController.text = _currentUser!.intereses;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        backgroundColor: MiTema.verde,
        actions: [
          if (!_isEditing && _currentUser != null && !_isUpdatingPhoto)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _startEditing,
              tooltip: 'Editar Perfil',
            ),
          if (_isEditing && !_isUpdatingPhoto)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _cancelEditing,
              tooltip: 'Cancelar',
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
      return Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(MiTema.verde),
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
          const SizedBox(height: 20),
          _buildBasicInfo(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildPhotoLoadingOverlay() {
    return Container(
      color: Colors.black54,
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
            SizedBox(height: 20),
            Text(
              'Procesando foto...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Por favor espera',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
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
              'Error cargando perfil',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'No se pudieron cargar los datos del usuario',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadUserData,
              style: ElevatedButton.styleFrom(
                backgroundColor: MiTema.verde,
                foregroundColor: Colors.white,
              ),
              child: const Text('Reintentar'),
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
                  border: Border.all(
                    color: _isEditing ? MiTema.verde : Colors.grey,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: _buildProfileImage(),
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
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              if (_isUpdatingPhoto)
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (_isEditing && !_isUpdatingPhoto)
          Text(
            'Toca la foto para cambiar',
            style: TextStyle(
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
              fontSize: 12,
            ),
          ),
      ],
    );
  }

  Widget _buildProfileImage() {
    if (_currentUser?.fotoPerfil != null &&
        _currentUser!.fotoPerfil!.isNotEmpty) {
      try {
        final file = File(_currentUser!.fotoPerfil!);
        // Verificar si el archivo existe de forma asíncrona
        if (file.existsSync()) {
          return Image.file(
            file,
            width: 140,
            height: 140,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildDefaultAvatar();
            },
          );
        }
      } catch (e) {
        print('⚠️ Error cargando imagen: $e');
      }
    }
    return _buildDefaultAvatar();
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: MiTema.crema,
      child: Icon(
        Icons.person,
        size: 60,
        color: MiTema.verde,
      ),
    );
  }

  Widget _buildUserInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: MiTema.verde,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: MiTema.crema,
            child: _currentUser?.fotoPerfil != null
                ? ClipOval(
                    child: Image.file(
                      File(_currentUser!.fotoPerfil!),
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.person,
                          size: 35,
                          color: MiTema.verde,
                        );
                      },
                    ),
                  )
                : Icon(
                    Icons.person,
                    size: 35,
                    color: MiTema.verde,
                  ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currentUser?.nombre ?? 'Nombre no disponible',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: MiTema.crema,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _currentUser?.tipoUsuario ?? 'Turista',
                  style: TextStyle(
                    fontSize: 14,
                    color: MiTema.crema.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _currentUser?.email ?? 'Email no disponible',
                  style: TextStyle(
                    fontSize: 12,
                    color: MiTema.crema.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditForm() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Editar Información',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: MiTema.verde,
              ),
            ),
            const SizedBox(height: 16),
            _buildTextField(_nombreController, 'Nombre', Icons.person),
            const SizedBox(height: 12),
            _buildTextField(_emailController, 'Email', Icons.email),
            const SizedBox(height: 12),
            _buildTextField(_edadController, 'Edad', Icons.cake, TextInputType.number),
            const SizedBox(height: 12),
            _buildTextField(_nacionalidadController, 'Nacionalidad', Icons.flag),
            const SizedBox(height: 12),
            _buildTextField(_interesesController, 'Intereses', Icons.interests),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isUpdatingPhoto ? null : _cancelEditing,
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isUpdatingPhoto ? null : _saveChanges,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MiTema.verde,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Guardar'),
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
  ]) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      enabled: !_isUpdatingPhoto,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: MiTema.verde),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: MiTema.verde, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }

  Widget _buildBasicInfo() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información Básica',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: MiTema.verde,
              ),
            ),
            const SizedBox(height: 10),
            _buildInfoRow('Edad:', '${_currentUser?.edad ?? 0} años'),
            _buildInfoRow('Nacionalidad:', _currentUser?.nacionalidad ?? 'No especificada'),
            _buildInfoRow('Intereses:', _currentUser?.intereses ?? 'No especificados'),
            _buildInfoRow('Miembro desde:', _formatDate(_currentUser?.fechaCreacion)),
            if (_currentUser?.fechaActualizacion != null)
              _buildInfoRow('Última actualización:', _formatDate(_currentUser?.fechaActualizacion)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'No disponible';
    return '${date.day}/${date.month}/${date.year}';
  }

  void _startEditing() {
    if (_isUpdatingPhoto) return;
    setState(() {
      _isEditing = true;
    });
  }

  void _cancelEditing() {
    if (_isUpdatingPhoto) return;
    setState(() {
      _isEditing = false;
      _initializeControllers();
    });
  }

  Future<void> _saveChanges() async {
    if (_isUpdatingPhoto) return;

    // Validar datos
    final error = _userController.validateUserData(
      nombre: _nombreController.text,
      email: _emailController.text,
      edad: int.tryParse(_edadController.text) ?? 0,
      nacionalidad: _nacionalidadController.text,
      intereses: _interesesController.text,
    );

    if (error != null) {
      _showErrorSnackBar(error);
      return;
    }

    // Mostrar loading
    setState(() => _isUpdatingPhoto = true);

    try {
      // Actualizar usuario
      final updatedUser = _currentUser!.copyWith(
        nombre: _nombreController.text,
        email: _emailController.text,
        edad: int.parse(_edadController.text),
        nacionalidad: _nacionalidadController.text,
        intereses: _interesesController.text,
      );

      final success = await _userController.updateUser(updatedUser);

      if (mounted) {
        if (success) {
          setState(() {
            _currentUser = updatedUser;
            _isEditing = false;
          });
          _showSuccessSnackBar('Perfil actualizado correctamente');
        } else {
          _showErrorSnackBar('Error al actualizar el perfil');
        }
      }
    } catch (e) {
      _showErrorSnackBar('Error: $e');
    } finally {
      if (mounted) {
        setState(() => _isUpdatingPhoto = false);
      }
    }
  }

  Future<void> _showPhotoOptions() async {
    if (_isUpdatingPhoto) return;

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Text(
                'Cambiar Foto de Perfil',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: MiTema.verde,
                ),
              ),
              const SizedBox(height: 16),
              _buildPhotoOption(
                icon: Icons.photo_camera,
                title: 'Tomar foto con cámara',
                onTap: () {
                  Navigator.pop(context);
                  _takePhotoWithCamera();
                },
              ),
              _buildPhotoOption(
                icon: Icons.photo_library,
                title: 'Seleccionar de galería',
                onTap: () {
                  Navigator.pop(context);
                  _pickPhotoFromGallery();
                },
              ),
              if (_currentUser?.fotoPerfil != null)
                _buildPhotoOption(
                  icon: Icons.delete,
                  title: 'Eliminar foto actual',
                  color: Colors.red,
                  onTap: () {
                    Navigator.pop(context);
                    _deleteCurrentPhoto();
                  },
                ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? MiTema.verde),
      title: Text(title, style: TextStyle(color: color)),
      onTap: onTap,
    );
  }

  Future<void> _takePhotoWithCamera() async {
    if (_isUpdatingPhoto) return;

    setState(() => _isUpdatingPhoto = true);

    try {
      final photo = await _userController.takePhoto(context);
      if (photo != null && mounted) {
        await _updateProfilePhoto(photo);
      } else if (mounted) {
        _showErrorSnackBar('No se pudo tomar la foto');
      }
    } catch (e) {
      print('❌ Error en _takePhotoWithCamera: $e');
      if (mounted) {
        _showErrorSnackBar('Error al abrir la cámara');
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingPhoto = false);
      }
    }
  }

  Future<void> _pickPhotoFromGallery() async {
    if (_isUpdatingPhoto) return;

    setState(() => _isUpdatingPhoto = true);

    try {
      final photo = await _userController.pickPhotoFromGallery(context);
      if (photo != null && mounted) {
        await _updateProfilePhoto(photo);
      } else if (mounted) {
        _showErrorSnackBar('No se pudo seleccionar la foto');
      }
    } catch (e) {
      print('❌ Error en _pickPhotoFromGallery: $e');
      if (mounted) {
        _showErrorSnackBar('Error al acceder a la galería');
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingPhoto = false);
      }
    }
  }

  Future<void> _updateProfilePhoto(XFile photo) async {
    try {
      final photoPath = await _userController.savePhotoLocally(photo, _currentUser!.id!);
      final success = await _userController.updateProfilePhoto(_currentUser!.id!, photoPath);

      if (mounted) {
        if (success) {
          setState(() {
            _currentUser = _currentUser!.copyWith(fotoPerfil: photoPath);
          });
          _showSuccessSnackBar('✅ Foto de perfil actualizada');
        } else {
          _showErrorSnackBar('❌ Error al actualizar la foto');
        }
      }
    } catch (e) {
      print('❌ Error en _updateProfilePhoto: $e');
      if (mounted) {
        _showErrorSnackBar('Error al procesar la foto');
      }
    }
  }

  Future<void> _deleteCurrentPhoto() async {
    if (_isUpdatingPhoto) return;

    setState(() => _isUpdatingPhoto = true);

    try {
      final success = await _userController.updateProfilePhoto(_currentUser!.id!, '');

      if (mounted) {
        if (success) {
          setState(() {
            _currentUser = _currentUser!.copyWith(fotoPerfil: null);
          });
          _showSuccessSnackBar('✅ Foto eliminada correctamente');
        } else {
          _showErrorSnackBar('❌ Error al eliminar la foto');
        }
      }
    } catch (e) {
      print('❌ Error en _deleteCurrentPhoto: $e');
      if (mounted) {
        _showErrorSnackBar('Error al eliminar la foto');
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingPhoto = false);
      }
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _edadController.dispose();
    _nacionalidadController.dispose();
    _interesesController.dispose();
    super.dispose();
  }
}