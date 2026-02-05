import 'package:flutter/material.dart';
import 'package:tahoe/controller/RegistroController.dart';
import 'package:tahoe/theme/tema.dart';

class RegistroView extends StatefulWidget {
  const RegistroView({super.key});

  @override
  State<RegistroView> createState() => _RegistroViewState();
}

class _RegistroViewState extends State<RegistroView> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final RegistroController _controller = RegistroController();

  // Controladores de texto
  final _ctrlNombre = TextEditingController();
  final _ctrlUsuario = TextEditingController();
  final _ctrlEmail = TextEditingController();
  final _ctrlPass = TextEditingController();
  final _ctrlConfirmPass = TextEditingController();

  bool _isLoading = false;
  bool _obscurePass = true;
  bool _obscureConfirmPass = true;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800)
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _ctrlNombre.dispose();
    _ctrlUsuario.dispose();
    _ctrlEmail.dispose();
    _ctrlPass.dispose();
    _ctrlConfirmPass.dispose();
    _animController.dispose();
    super.dispose();
  }

  // --- LÓGICA DE REGISTRO ---
  Future<void> _ejecutarRegistro() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        // El controlador ahora interactúa con DatabaseHelper
        bool exito = await _controller.registrarUsuario(
          nombre: _ctrlNombre.text.trim(),
          usuario: _ctrlUsuario.text.trim(),
          email: _ctrlEmail.text.trim(),
          password: _ctrlPass.text,
        );

        if (exito && mounted) {
          _mostrarModalExito();
        } else if (mounted) {
          _mostrarError('El usuario o email ya existen, o hubo un error en la base de datos.');
        }
      } catch (e) {
        if (mounted) _mostrarError('Error inesperado: $e');
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  // --- COMPONENTES DE INTERFAZ ---

  void _mostrarModalExito() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black87,
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Scaffold(
          backgroundColor: MiTema.verde,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_outline, color: Colors.white, size: 100),
                  const SizedBox(height: 25),
                  const Text("¡Registro Exitoso!",
                    style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  const Text("Tu cuenta ha sido creada. Ahora puedes iniciar sesión.",
                    textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 16)),
                  const SizedBox(height: 50),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: MiTema.verde,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false),
                      child: const Text("IR AL LOGIN", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _mostrarError(String mensaje) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error de Registro'),
        content: Text(mensaje),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF464324), Color(0xFF704A0C)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 60),
            child: FadeTransition(
              opacity: _fadeAnim,
              child: _buildRegisterCard(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRegisterCard() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(25),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, 5))],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            Text('Crear Cuenta',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: MiTema.verde)),
            const SizedBox(height: 25),
            _inputCustom(label: "Nombre Completo", controller: _ctrlNombre, icon: Icons.person_outline, validator: _controller.validarNombre),
            const SizedBox(height: 15),
            _inputCustom(label: "Usuario", controller: _ctrlUsuario, icon: Icons.alternate_email, validator: _controller.validarUsuario),
            const SizedBox(height: 15),
            _inputCustom(label: "Correo Electrónico", controller: _ctrlEmail, icon: Icons.email_outlined, validator: _controller.validarEmail),
            const SizedBox(height: 15),
            _inputCustom(
              label: "Contraseña",
              controller: _ctrlPass,
              icon: Icons.lock_outline,
              isPass: true,
              obscure: _obscurePass,
              onToggleObscure: () => setState(() => _obscurePass = !_obscurePass),
              validator: _controller.validarPassword,
              helperText: 'Mínimo 6 caracteres'
            ),
            const SizedBox(height: 15),
            _inputCustom(
              label: "Confirmar Contraseña",
              controller: _ctrlConfirmPass,
              icon: Icons.lock_reset,
              isPass: true,
              obscure: _obscureConfirmPass,
              onToggleObscure: () => setState(() => _obscureConfirmPass = !_obscureConfirmPass),
              validator: (v) => _controller.validarConfirmPassword(v, _ctrlPass.text),
            ),
            const SizedBox(height: 30),
            _buildBotonRegistro(),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("¿Ya tienes cuenta? Inicia sesión", style: TextStyle(color: MiTema.verde)),
            )
          ],
        ),
      ),
    );
  }

  Widget _inputCustom({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool isPass = false,
    bool obscure = false,
    String? Function(String?)? validator,
    String? helperText,
    VoidCallback? onToggleObscure,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPass && obscure,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: MiTema.verde),
        suffixIcon: isPass ? IconButton(
          icon: Icon(obscure ? Icons.visibility : Icons.visibility_off, color: MiTema.verde),
          onPressed: onToggleObscure,
        ) : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[50],
        helperText: helperText,
      ),
    );
  }

  Widget _buildBotonRegistro() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: MiTema.verde,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: _isLoading ? null : _ejecutarRegistro,
        child: _isLoading
            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : const Text("Registrarse", style: TextStyle(fontSize: 18, color: Colors.white)),
      ),
    );
  }
}