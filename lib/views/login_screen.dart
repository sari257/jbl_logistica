import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../main.dart'; // Importación necesaria para navegar a NavegacionPrincipal
import 'recuperar_screen.dart'; // Importación de la pantalla de recuperación
import 'cambiar_password_screen.dart'; // Importación de la pantalla de cambio de contraseña
import 'registro_screen.dart'; // Importación de la pantalla de registro
import '../models/user_session.dart'; // Importación de la sesión global

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _fichaController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _rememberUser = false;
  bool _isLoading = false;
  
  // Estados para el Captcha Interactivo
  bool _isCaptchaVerifying = false;
  bool _isCaptchaValidated = false;

  @override
  void dispose() {
    _fichaController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Lógica del Captcha Interactivo
  Future<void> _verificarCaptcha() async {
    if (_isCaptchaValidated || _isCaptchaVerifying) return;

    setState(() {
      _isCaptchaVerifying = true;
    });

    // Simular verificación por 1.2 segundos
    await Future.delayed(const Duration(milliseconds: 1200));

    if (mounted) {
      setState(() {
        _isCaptchaVerifying = false;
        _isCaptchaValidated = true;
      });
    }
  }

  // Diálogo de Ayuda Pop-up
  void _mostrarAyuda() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contáctanos', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF7B2437))),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Si tienes problemas para acceder, contacta a soporte técnico:', style: TextStyle(fontSize: 14)),
            SizedBox(height: 16),
            Text('• CME: 2-80-45', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('• DB: 7-92-86', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('• Logística: 3-55-12', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('• Administración: 4-11-90', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Text('Horario: Lun-Vie 8:00 AM - 6:00 PM', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CERRAR', style: TextStyle(color: Color(0xFF7B2437))),
          ),
        ],
      ),
    );
  }

  Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // Simular un retraso de red
      await Future.delayed(const Duration(milliseconds: 1500));

      // Credenciales dinámicas: Validadas contra UserSession.registeredUsers
      final String ficha = _fichaController.text.trim();
      final String password = _passwordController.text.trim();

      if (UserSession.registeredUsers.containsKey(ficha) && 
          UserSession.registeredUsers[ficha] == password) {
        
        if (!mounted) return;
        
        // Guardar usuario logueado
        UserSession.loggedInUser = ficha;
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const NavegacionPrincipal()),
        );
      } else {
        if (!mounted) return;
        
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Usuario o contraseña incorrectos. Verifique sus datos.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE0E0E0),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Card(
              elevation: 8.0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
              child: Container(
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(16.0), topRight: Radius.circular(16.0)),
                  border: Border(top: BorderSide(color: Color(0xFF7B2437), width: 4.0)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'JBL Logística',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                        const SizedBox(height: 16.0),
                        Text('¡Bienvenido/a!', style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
                        const SizedBox(height: 24.0),

                        // Campo Ficha Multiformato
                        TextFormField(
                          controller: _fichaController,
                          enabled: !_isLoading,
                          decoration: InputDecoration(
                            labelText: 'Ingrese su ficha',
                            border: const OutlineInputBorder(),
                            suffixIcon: Container(
                              color: Colors.grey[200],
                              padding: const EdgeInsets.all(12.0),
                              margin: const EdgeInsets.only(left: 8.0),
                              child: const Icon(Icons.person, color: Colors.grey),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Por favor, introduce tu ficha';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16.0),

                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          enabled: !_isLoading,
                          decoration: InputDecoration(
                            labelText: 'Ingrese su contraseña',
                            border: const OutlineInputBorder(),
                            suffixIcon: Container(
                              color: Colors.grey[200],
                              padding: const EdgeInsets.all(12.0),
                              margin: const EdgeInsets.only(left: 8.0),
                              child: const Icon(Icons.vpn_key, color: Colors.grey),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Por favor, introduce tu contraseña';
                            return null;
                          },
                        ),
                        const SizedBox(height: 8.0),

                        Row(
                          children: [
                            Checkbox(
                              value: _rememberUser,
                              onChanged: _isLoading ? null : (bool? newValue) {
                                setState(() {
                                  _rememberUser = newValue ?? false;
                                });
                              },
                            ),
                            Text('Recordar mi usuario', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                          ],
                        ),
                        const SizedBox(height: 16.0),

                        // Captcha Interactivo
                        GestureDetector(
                          onTap: _verificarCaptcha,
                          child: Container(
                            padding: const EdgeInsets.all(12.0),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(
                                color: _isCaptchaValidated ? Colors.green.shade700 : Colors.grey.shade400,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (_isCaptchaVerifying)
                                  const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF7B2437)),
                                  )
                                else if (_isCaptchaValidated)
                                  Icon(Icons.check_circle, color: Colors.green[700], size: 28.0)
                                else
                                  Icon(Icons.security, color: Colors.grey[600], size: 28.0),
                                const SizedBox(width: 10.0),
                                Text(
                                  _isCaptchaValidated ? 'Operación exitosa' : 'Haga clic para verificar',
                                  style: TextStyle(
                                    fontSize: 16.0,
                                    color: _isCaptchaValidated ? Colors.black87 : Colors.grey[700],
                                    fontWeight: _isCaptchaValidated ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24.0),

                        Center(
                          child: SizedBox(
                            width: 250,
                            child: ElevatedButton(
                              // Bloqueado hasta que el captcha sea validado
                              onPressed: (_isLoading || !_isCaptchaValidated) ? null : _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF7B2437),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16.0),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
                              ),
                              child: _isLoading
                                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Text('INGRESAR', style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24.0),

                        Column(
                          children: [
                            TextButton.icon(
                              onPressed: _isLoading ? null : _mostrarAyuda,
                              icon: const Icon(Icons.help_outline, color: Colors.blue),
                              label: const Text('¿Necesitas Ayuda?', style: TextStyle(color: Colors.blue)),
                            ),
                            TextButton.icon(
                              onPressed: _isLoading ? null : () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const RecuperarScreen()),
                                );
                              },
                              icon: const Icon(Icons.lock_reset, color: Color(0xFFB71C1C)),
                              label: const Text('No recuerdo mi contraseña', style: TextStyle(color: Color(0xFFB71C1C))),
                            ),
                            TextButton.icon(
                              onPressed: _isLoading ? null : () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const CambiarPasswordScreen()),
                                );
                              },
                              icon: const Icon(Icons.vpn_key_outlined, color: Colors.blue),
                              label: const Text('Cambiar mi contraseña', style: TextStyle(color: Colors.blue)),
                            ),
                            TextButton.icon(
                              onPressed: _isLoading ? null : () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const RegistroScreen()),
                                );
                              },
                              icon: const Icon(Icons.assignment_ind_outlined, color: Colors.blue),
                              label: const Text('Registrarse', style: TextStyle(color: Colors.blue)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24.0),

                        Text(
                          '© 2024 JBL Logística. Todos los derechos reservados.',
                          style: TextStyle(color: Colors.brown.shade300, fontSize: 12.0),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
