import 'dart:async';
import 'package:flutter/material.dart';
import 'package:tahoe/controller/AuthController.dart';
import 'package:tahoe/theme/tema.dart';
import 'package:tahoe/view/RegistroView.dart';
import 'package:provider/provider.dart'; // AÑADE ESTA IMPORTACIÓN
import 'package:tahoe/controller/AuthProvider.dart'; // AÑADE ESTA IMPORTACIÓN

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
  Timer? _lockTimer;

  @override
  void initState() {
    super.initState();
    // Iniciar un timer que refresque la pantalla cada segundo si hay un bloqueo
    _lockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_authController.getSecurityStatus()['isLocked']) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ctrlUsuario.dispose();
    _ctrlPassword.dispose();
    _lockTimer?.cancel();
    super.dispose();
  }

  // --- LÓGICA DE LOGIN CORREGIDA ---
  Future<void> _handleLogin() async {
    if (_ctrlUsuario.text.trim().isEmpty || _ctrlPassword.text.isEmpty) {
      _mostrarError('Por favor, complete todos los campos');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final resultado = await _authController.loginSecure(
        _ctrlUsuario.text.trim(),
        _ctrlPassword.text.trim(),
      );

      if (!mounted) return;

      if (resultado == AuthResult.success) {
        _mostrarExito();
      } else if (resultado == AuthResult.locked) {
        _mostrarError('Cuenta bloqueada temporalmente por demasiados intentos.');
      } else if (resultado == AuthResult.invalidCredentials) {
        _mostrarError('Usuario o contraseña incorrectos.');
      } else {
        _mostrarError('Ocurrió un error inesperado.');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _authController.getSecurityStatus();
    final bool isLocked = status['isLocked'];

    return Scaffold(
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF464324), Color(0xFFA4A169), Color(0xFF704A0C)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(30),
            child: Column(
              children: [
                _buildCardLogin(isLocked),
                const SizedBox(height: 25),
                _buildRegisterOption(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _indicator(String t, IconData i, Color c) => Column(
    children: [Icon(i, color: c, size: 20), Text(t, style: const TextStyle(color: Colors.white, fontSize: 10))],
  );

  Widget _buildCardLogin(bool isLocked) {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text('Iniciar Sesión', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: MiTema.verde)),
          const SizedBox(height: 30),
          _input("Usuario", Icons.person, _ctrlUsuario, false),
          const SizedBox(height: 20),
          _input("Contraseña", Icons.lock, _ctrlPassword, true),
          const SizedBox(height: 30),
          _buildBotonLogin(isLocked),
        ],
      ),
    );
  }

  Widget _input(String label, IconData icon, TextEditingController ctrl, bool isPass) {
    return TextField(
      controller: ctrl,
      obscureText: isPass && _obscurePassword,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: MiTema.verde),
        suffixIcon: isPass ? IconButton(
          icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        ) : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildBotonLogin(bool isLocked) {
    String timerText = _getRemainingLockTime();
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: (_isLoading || isLocked) ? null : _handleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: isLocked ? Colors.grey : MiTema.verde,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: _isLoading
          ? const CircularProgressIndicator(color: Colors.white)
          : Text(isLocked ? "Bloqueado ($timerText)" : "Ingresar",
              style: const TextStyle(fontSize: 18, color: Colors.white)),
      ),
    );
  }

  String _getRemainingLockTime() {
    final status = _authController.getSecurityStatus();
    if (status['lockoutTime'] == null) return "00:00";
    final diff = status['lockoutTime'].difference(DateTime.now());
    if (diff.isNegative) return "00:00";
    return "${diff.inMinutes}:${(diff.inSeconds % 60).toString().padLeft(2, '0')}";
  }

  void _mostrarError(String m) {
    showDialog(context: context, builder: (c) => AlertDialog(
      title: const Text("Atención"), content: Text(m),
      actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text("OK"))],
    ));
  }

  void _mostrarExito() {
    // NOTIFICAR AL AuthProvider QUE HAY SESIÓN
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Forzar actualización del provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      authProvider.login(_ctrlUsuario.text.trim(), _ctrlPassword.text.trim());
    });

    // Redirigir correctamente
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/inicio', // Según tu main.dart, esto es a donde debe ir
      (route) => false, // Esto elimina todas las rutas anteriores
    );
  }

  Widget _buildRegisterOption() {
    return TextButton(
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const RegistroView())),
      child: const Text("¿No tienes cuenta? Regístrate aquí", style: TextStyle(color: Colors.white)),
    );
  }
}