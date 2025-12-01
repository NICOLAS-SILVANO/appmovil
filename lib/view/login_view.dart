import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tahoe/controller/auth_controller.dart';
import 'package:tahoe/theme/tema.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key, required this.title});

  final String title;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController _ctrlUsuario = TextEditingController();
  final TextEditingController _ctrlPassword = TextEditingController();
  final AuthController _authController = AuthController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _biometricAvailable = false;
  int _failedAttempts = 0;
  bool _isLocked = false;
  DateTime? _lockoutTime;

  @override
  void initState() {
    super.initState();
    // Inicialización simple sin biométricos
    _initializeSecurityFeatures();
  }

  // 🔐 INICIALIZACIÓN SIMPLIFICADA - SIN BIOMÉTRICOS
  Future<void> _initializeSecurityFeatures() async {
    await _updateSecurityStatus();
    // Deshabilitar completamente Face ID para evitar errores
    _biometricAvailable = false;
  }

  // ⚠️ ACTUALIZAR ESTADO DE SEGURIDAD - SIMPLIFICADO
  Future<void> _updateSecurityStatus() async {
    if (!mounted || _ctrlUsuario.text.isEmpty) return;

    try {
      final status = await _authController.getSecurityStatus(_ctrlUsuario.text)
          .timeout(const Duration(seconds: 2))
          .catchError((error) {
        print('Error obteniendo estado de seguridad: $error');
        return null;
      });

      if (status != null && mounted) {
        setState(() {
          _failedAttempts = status.failedAttempts;
          _isLocked = status.isLocked;
          _lockoutTime = status.lockoutTime;
        });
      }
    } catch (e) {
      print('Error en updateSecurityStatus: $e');
      if (mounted) {
        setState(() {
          _failedAttempts = 0;
          _isLocked = false;
          _lockoutTime = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/fondo.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color.fromARGB(255, 17, 115, 69).withOpacity(0.1),
                const Color.fromARGB(70, 149, 174, 159).withOpacity(0.5),
                const Color.fromARGB(92, 240, 220, 220).withOpacity(0.1),
              ],
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildLogo(),
                  const SizedBox(height: 40),
                  _buildSecurityStatus(),
                  const SizedBox(height: 20),
                  _buildCardLogin(),
                  const SizedBox(height: 30),
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 🛡️ INDICADOR DE ESTADO DE SEGURIDAD - SIMPLIFICADO
  Widget _buildSecurityStatus() {
    final hasSecurityInfo = _failedAttempts > 0 || _isLocked;

    if (!hasSecurityInfo) return const SizedBox();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          if (_isLocked)
            _buildSecurityIndicator('Cuenta Bloqueada', Icons.lock, Colors.red),

          if (_failedAttempts > 0)
            _buildSecurityIndicator('Intentos: $_failedAttempts', Icons.warning, Colors.orange),
        ],
      ),
    );
  }

  Widget _buildSecurityIndicator(String text, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/Icono.jpg',
              width: 100,
              height: 100,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Tahoe',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            shadows: [
              const Shadow(
                blurRadius: 10,
                color: Colors.black,
                offset: Offset(2, 2),
              ),
            ],
          ),
        ),
        Text(
          'explora las bellezas de chiapas',
          style: TextStyle(
            fontSize: 16,
            color: Colors.white.withOpacity(0.9),
            fontWeight: FontWeight.w300,
          ),
        ),
      ],
    );
  }

  Widget _buildCardLogin() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: const Color.fromARGB(186, 255, 255, 255),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Iniciar Sesión',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: MiTema.verde,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Ingresa tus credenciales',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 30),
          _buildTextFieldUsuario(),
          const SizedBox(height: 20),
          _buildTextFieldPassword(),
          const SizedBox(height: 20),
          _buildBotonLogin(),
        ],
      ),
    );
  }

  Widget _buildTextFieldUsuario() {
    return TextField(
      controller: _ctrlUsuario,
      onChanged: (value) => _updateSecurityStatus(),
      style: const TextStyle(color: Colors.black, fontSize: 16),
      decoration: InputDecoration(
        labelText: "Usuario",
        labelStyle: TextStyle(color: MiTema.verde, fontSize: 16),
        prefixIcon: Icon(Icons.person, color: MiTema.verde),
        filled: true,
        fillColor: const Color.fromARGB(255, 250, 250, 250),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: MiTema.verde, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
    );
  }

  Widget _buildTextFieldPassword() {
    return TextField(
      controller: _ctrlPassword,
      obscureText: _obscurePassword,
      style: TextStyle(color: Colors.grey[800], fontSize: 16),
      decoration: InputDecoration(
        labelText: "Contraseña",
        labelStyle: TextStyle(color: MiTema.verde, fontSize: 16),
        prefixIcon: Icon(Icons.lock, color: MiTema.verde),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility : Icons.visibility_off,
            color: MiTema.verde,
          ),
          onPressed: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ),
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: MiTema.verde, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
    );
  }

  Widget _buildBotonLogin() {
    final isLocked = _isLocked;

    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: (_isLoading || isLocked) ? null : _handleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: isLocked ? Colors.grey : MiTema.verde,
          foregroundColor: Colors.white,
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 15),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : isLocked
                ? Text('Cuenta Bloqueada (${_getRemainingLockTime()})')
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Ingresar",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 10),
                    ],
                  ),
      ),
    );
  }

  String _getRemainingLockTime() {
    if (_lockoutTime == null) return '';

    final remaining = _lockoutTime!.difference(DateTime.now());
    if (remaining.isNegative) return '00:00';

    return '${remaining.inMinutes}:${(remaining.inSeconds % 60).toString().padLeft(2, '0')}';
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Text(
          '¿Problemas para ingresar?',
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: _mostrarInfoContacto,
          child: Text(
            'Contacta al administrador',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleLogin() async {
    if (!_authController.validarCampos(_ctrlUsuario.text, _ctrlPassword.text)) {
      _mostrarError('Por favor, complete todos los campos');
      return;
    }

    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      final result = await _authController.loginSecure(
        _ctrlUsuario.text,
        _ctrlPassword.text
      ).timeout(const Duration(seconds: 10));

      if (!mounted) return;

      switch (result) {
        case AuthResult.success:
          _mostrarExito();
          break;
        case AuthResult.invalidCredentials:
          _mostrarError('Credenciales incorrectas. Intentos: ${_failedAttempts + 1}/5');
          break;
        case AuthResult.invalidInput:
          _mostrarError('Formato de usuario o contraseña inválido');
          break;
        case AuthResult.locked:
          _mostrarError('Cuenta temporalmente bloqueada. Intente más tarde.');
          break;
        case AuthResult.error:
          _mostrarError('Error de conexión. Intente nuevamente.');
          break;
      }
    } catch (e) {
      if (mounted) {
        _mostrarError('Error de conexión. Intente nuevamente.');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        await _updateSecurityStatus();
      }
    }
  }

  void _mostrarInfoContacto() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Soporte Técnico"),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Para problemas de acceso contacta a:"),
              SizedBox(height: 10),
              Text("📧 nicolas@gmail.com"),
              SizedBox(height: 5),
              Text("📞 960-123-456"),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cerrar"),
            ),
          ],
        );
      },
    );
  }

  void _mostrarError(String mensaje) {
    if (!mounted) return;
    _mostrarDialogo('Error', mensaje, Icons.error_outline, Colors.amber[700]!);
  }

  void _mostrarExito() {
    if (!mounted) return;
    _mostrarDialogo('¡Bienvenido!', 'Has iniciado sesión correctamente.',
        Icons.check_circle, MiTema.verde);
  }

  void _mostrarDialogo(String titulo, String mensaje, IconData icon, Color color) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 60),
                const SizedBox(height: 15),
                Text(
                  titulo,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  mensaje,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 120,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (titulo == '¡Bienvenido!' && mounted) {
                        Navigator.of(context).pushNamed('/inicio');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MiTema.verde,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text("Aceptar"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _ctrlUsuario.dispose();
    _ctrlPassword.dispose();
    super.dispose();
  }
}