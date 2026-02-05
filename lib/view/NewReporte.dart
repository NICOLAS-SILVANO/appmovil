import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:tahoe/theme/tema.dart';
import '../model/reporte.dart';

class NewReporte extends StatefulWidget {
  final Reporte? reporteExistente; // Para editar un reporte existente
  final Function(Reporte)? onReporteGuardado;

  const NewReporte({
    Key? key,
    this.reporteExistente,
    this.onReporteGuardado,
  }) : super(key: key);

  @override
  _NewReporteState createState() => _NewReporteState();
}

class _NewReporteState extends State<NewReporte> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  // Controladores para los campos del formulario
  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _precioRecompensaController = TextEditingController();
  final _ubicacionController = TextEditingController();
  final _fechaPerdidaController = TextEditingController();
  final _telefonoController = TextEditingController();

  // Variables para las imágenes y videos
  List<File> _imagenesSeleccionadas = [];
  List<File> _videosSeleccionados = [];

  // Variable para el estado
  String _estadoSeleccionado = "Perdido";

  @override
  void initState() {
    super.initState();

    // Si hay un reporte existente, cargar sus datos
    if (widget.reporteExistente != null) {
      _cargarDatosReporteExistente(widget.reporteExistente!);
    } else {
      // Establecer fecha actual por defecto
      _fechaPerdidaController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    }
  }

  void _cargarDatosReporteExistente(Reporte reporte) {
    _nombreController.text = reporte.nombre;
    _descripcionController.text = reporte.descripcion;
    _precioRecompensaController.text = reporte.precioRecompensa.toString();
    _ubicacionController.text = reporte.ubicacionPerdido;
    _fechaPerdidaController.text = reporte.fechaPerdida;
    _telefonoController.text = reporte.telefonoContacto;
    _estadoSeleccionado = reporte.estado;

    // Nota: Para cargar imágenes/videos existentes necesitarías convertir
    // las URLs a File si están en el dispositivo
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _precioRecompensaController.dispose();
    _ubicacionController.dispose();
    _fechaPerdidaController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarImagen() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _imagenesSeleccionadas.add(File(image.path));
        });
      }
    } catch (e) {
      _mostrarError('Error al seleccionar imagen: $e');
    }
  }

  Future<void> _tomarFoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (photo != null) {
        setState(() {
          _imagenesSeleccionadas.add(File(photo.path));
        });
      }
    } catch (e) {
      _mostrarError('Error al tomar foto: $e');
    }
  }

Future<void> _seleccionarVideo() async {
  try {
    final XFile? video = await _picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 5), // Limita la duración
    );

    if (video != null) {
      // Verificar el tamaño del archivo
      final file = File(video.path);
      final stat = await file.stat();
      final fileSizeInMB = stat.size / (1024 * 1024);

      // Limitar tamaño a 50MB
      if (fileSizeInMB > 50) {
        _mostrarError('El video es demasiado grande. Máximo 50MB');
        return;
      }

      setState(() {
        _videosSeleccionados.add(file);
      });
      _mostrarExito('Video añadido correctamente');
    }
  } catch (e) {
    _mostrarError('Error al seleccionar video: $e');

    // Opcional: Mostrar más detalles del error
    if (e.toString().contains('permission')) {
      _mostrarError('Por favor, concede permisos para acceder a la galería');
    }
  }
}

  Future<void> _seleccionarFecha() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _fechaPerdidaController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _mostrarExito(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _eliminarImagen(int index) {
    setState(() {
      _imagenesSeleccionadas.removeAt(index);
    });
  }

  void _eliminarVideo(int index) {
    setState(() {
      _videosSeleccionados.removeAt(index);
    });
  }

  void _guardarReporte() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validar que haya al menos una imagen
    if (_imagenesSeleccionadas.isEmpty) {
      _mostrarError('Por favor, añade al menos una foto de la mascota');
      return;
    }

    try {
      // Crear el objeto Reporte
      final nuevoReporte = Reporte(
        id: widget.reporteExistente?.id,
        nombre: _nombreController.text.trim(),
        descripcion: _descripcionController.text.trim(),
        precioRecompensa: double.parse(_precioRecompensaController.text),
        ubicacionPerdido: _ubicacionController.text.trim(),
        fechaPerdida: _fechaPerdidaController.text,
        telefonoContacto: _telefonoController.text.trim(),
        estado: _estadoSeleccionado,
        // Convertir Files a Strings (paths)
        fotos: _imagenesSeleccionadas.map((file) => file.path).toList(),
        videos: _videosSeleccionados.map((file) => file.path).toList(),
      );

      // Validar que el reporte sea válido
      if (!nuevoReporte.esValido()) {
        _mostrarError('Por favor, completa todos los campos requeridos');
        return;
      }

      // Llamar al callback si existe
      if (widget.onReporteGuardado != null) {
        widget.onReporteGuardado!(nuevoReporte);
      }

      // Mostrar mensaje de éxito
      _mostrarExito(widget.reporteExistente != null
          ? 'Reporte actualizado exitosamente'
          : 'Reporte creado exitosamente');

      // Regresar después de un breve momento
      Future.delayed(const Duration(milliseconds: 1500), () {
        Navigator.pop(context, nuevoReporte);
      });

    } catch (e) {
      _mostrarError('Error al guardar el reporte: $e');
    }
  }

  Widget _buildImagenesPreview() {
    if (_imagenesSeleccionadas.isEmpty) {
      return Container();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        const Text(
          'Fotos seleccionadas:',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _imagenesSeleccionadas.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        _imagenesSeleccionadas[index],
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _eliminarImagen(index),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildVideosPreview() {
    if (_videosSeleccionados.isEmpty) {
      return Container();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        const Text(
          'Videos seleccionados:',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _videosSeleccionados.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Stack(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.videocam,
                          size: 40,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _eliminarVideo(index),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: Text(
                        'Video ${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: MiTema.verde,
        title: Text(
          widget.reporteExistente != null
            ? 'Editar Reporte'
            : 'Reporta tu mascota',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _guardarReporte,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Campo: Nombre de la mascota
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la mascota *',
                  hintText: 'Ej: Max, Luna, Toby',
                  prefixIcon: Icon(Icons.pets),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor, ingresa el nombre de la mascota';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Campo: Descripción
              TextFormField(
                controller: _descripcionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Descripción *',
                  hintText: 'Descripción física, raza, color, características especiales...',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor, ingresa una descripción';
                  }
                  if (value.trim().length < 10) {
                    return 'La descripción debe tener al menos 10 caracteres';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Campo: Ubicación
              TextFormField(
                controller: _ubicacionController,
                decoration: const InputDecoration(
                  labelText: 'Última ubicación vista *',
                  hintText: 'Ej: Parque Central, Calle Principal #123',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor, ingresa la ubicación';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Campo: Fecha de pérdida
              TextFormField(
                controller: _fechaPerdidaController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Fecha de pérdida *',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.date_range),
                    onPressed: _seleccionarFecha,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, selecciona una fecha';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Campo: Teléfono de contacto
              TextFormField(
                controller: _telefonoController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Teléfono de contacto *',
                  hintText: 'Ej: +52 1234567890',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor, ingresa un teléfono de contacto';
                  }
                  // Validación básica de teléfono
                  if (value.trim().length < 8) {
                    return 'Ingresa un número de teléfono válido';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Campo: Recompensa
              TextFormField(
                controller: _precioRecompensaController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Recompensa (opcional)',
                  hintText: 'Ej: 500.00',
                  prefixIcon: Icon(Icons.monetization_on),
                  border: OutlineInputBorder(),
                  suffixText: 'MXN',
                ),
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    try {
                      final recompensa = double.parse(value);
                      if (recompensa < 0) {
                        return 'La recompensa no puede ser negativa';
                      }
                    } catch (e) {
                      return 'Ingresa un número válido';
                    }
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Campo: Estado (solo para edición)
              if (widget.reporteExistente != null) ...[
                DropdownButtonFormField<String>(
                  value: _estadoSeleccionado,
                  decoration: const InputDecoration(
                    labelText: 'Estado',
                    prefixIcon: Icon(Icons.flag),
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Perdido',
                      child: Text('Perdido'),
                    ),
                    DropdownMenuItem(
                      value: 'Encontrado',
                      child: Text('Encontrado'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _estadoSeleccionado = value ?? 'Perdido';
                    });
                  },
                ),
                const SizedBox(height: 16),
              ],

              // Sección: Añadir fotos
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Fotos de la mascota *',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Añade al menos una foto clara de la mascota',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            icon: const Icon(Icons.photo_library),
                            label: const Text('Galería'),
                            onPressed: _seleccionarImagen,
                          ),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('Cámara'),
                            onPressed: _tomarFoto,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Vista previa de imágenes
              _buildImagenesPreview(),

              // Sección: Añadir videos (opcional)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Videos (opcional)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Puedes añadir videos si los tienes',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.video_library),
                        label: const Text('Seleccionar Video'),
                        onPressed: _seleccionarVideo,
                      ),
                    ],
                  ),
                ),
              ),

              // Vista previa de videos
              _buildVideosPreview(),

              const SizedBox(height: 24),

              // Botón de guardar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  label: Text(
                    widget.reporteExistente != null
                      ? 'Actualizar Reporte'
                      : 'Reportar',
                    style: const TextStyle(fontSize: 18),
                  ),
                  onPressed: _guardarReporte,
                ),
              ),

              const SizedBox(height: 16),

              // Nota informativa
              Card(
                color: Colors.blue[50],
                child: const Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Los campos marcados con * son obligatorios. '
                          'La información será pública para ayudar en la búsqueda.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}