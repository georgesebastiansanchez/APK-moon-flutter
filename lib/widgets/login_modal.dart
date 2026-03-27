import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/auth_service.dart';

class LoginModal extends StatefulWidget {
  const LoginModal({super.key});

  @override
  State<LoginModal> createState() => _LoginModalState();
}

class _LoginModalState extends State<LoginModal> {
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passwordCtrl = TextEditingController();
  final TextEditingController forgotEmailCtrl = TextEditingController();

  bool loading = false;
  bool showForgotPassword = false;
  String error = "";
  String success = "";

  void clearMessages() {
    setState(() {
      error = "";
      success = "";
    });
  }

  Future<void> handleLogin() async {
    // Validación básica
    if (emailCtrl.text.trim().isEmpty || passwordCtrl.text.trim().isEmpty) {
      setState(() {
        error = "Por favor, completa todos los campos.";
      });
      return;
    }

    setState(() {
      loading = true;
      error = "";
      success = "";
    });

    try {
      debugPrint('🔐 Iniciando login...');
      
      final result = await AuthService.login(
        emailCtrl.text.trim(),
        passwordCtrl.text.trim(),
      );

      debugPrint('✅ Login exitoso, procesando resultado...');

      final String role = result["role"];
      final String userName = result["user"]["Nombre"] ?? 
                              result["user"]["name"] ?? 
                              result["user"]["Email"] ?? 
                              result["user"]["email"];

      debugPrint('👤 Usuario: $userName');
      debugPrint('🔑 Rol: $role');

      // Mostrar mensaje de éxito
      if (mounted) {
        setState(() {
          success = "¡Bienvenido $userName!";
          loading = false;
        });
      }

      // Limpiar campos ANTES de navegar
      emailCtrl.clear();
      passwordCtrl.clear();

      // Esperar para que el usuario vea el mensaje
      await Future.delayed(const Duration(milliseconds: 1500));

      // Navegar según el rol y cerrar modal
      if (mounted) {
        debugPrint('🚀 Navegando a la ruta correspondiente...');
        
        // Cerrar el modal primero
        Navigator.of(context).pop();
        
        // Pequeña pausa
        await Future.delayed(const Duration(milliseconds: 100));
        
        if (role == "admin" || role == "administrador") {
          debugPrint('➡️ Redirigiendo a /admin');
          Navigator.of(context, rootNavigator: true).pushReplacementNamed("/admin");
        } else if (role == "user" || role == "usuario") {
          debugPrint('➡️ Redirigiendo a /usuario');
          Navigator.of(context, rootNavigator: true).pushReplacementNamed("/usuario");
        } else {
          debugPrint('⚠️ Rol desconocido: $role. Redirigiendo a home.');
          await AuthService.logout();
          Navigator.of(context, rootNavigator: true).pushReplacementNamed("/");
        }
      }

    } on AuthException catch (e) {
      debugPrint('❌ AuthException: $e');
      if (mounted) {
        setState(() {
          error = e.message;
          loading = false;
        });
      }
    } on HttpException catch (e) {
      debugPrint('❌ HttpException: $e');
      if (mounted) {
        setState(() {
          error = e.message;
          loading = false;
        });
      }
    } catch (e) {
      debugPrint('❌ Error desconocido: $e');
      if (mounted) {
        setState(() {
          error = "Error al iniciar sesión. Verifica tus datos.";
          loading = false;
        });
      }
    }
  }

  Future<void> handleForgotPassword() async {
    if (forgotEmailCtrl.text.trim().isEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Error', style: TextStyle(color: Colors.black87)),
          content: const Text(
            '❌ Por favor ingresa tu correo electrónico',
            style: TextStyle(color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('OK', style: TextStyle(color: Colors.blue[600])),
            ),
          ],
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final response = await http.post(
        Uri.parse('https://deludingly-impregnable-paz.ngrok-free.dev/api/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': forgotEmailCtrl.text.trim()}),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Éxito', style: TextStyle(color: Colors.black87)),
              content: const Text(
                '✅ Se ha enviado un correo con instrucciones para restablecer tu contraseña',
                style: TextStyle(color: Colors.black87),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      showForgotPassword = false;
                      forgotEmailCtrl.clear();
                    });
                  },
                  child: Text('OK', style: TextStyle(color: Colors.blue[600])),
                ),
              ],
            ),
          );
        }
      } else {
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Error', style: TextStyle(color: Colors.black87)),
              content: Text(
                '❌ ${data['message'] ?? 'Error al enviar el correo'}',
                style: const TextStyle(color: Colors.black87),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('OK', style: TextStyle(color: Colors.blue[600])),
                ),
              ],
            ),
          );
        }
      }
    } catch (error) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Error', style: TextStyle(color: Colors.black87)),
            content: const Text(
              '❌ Error de conexión con el servidor',
              style: TextStyle(color: Colors.black87),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('OK', style: TextStyle(color: Colors.blue[600])),
              ),
            ],
          ),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    forgotEmailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 40,
        vertical: isMobile ? 24 : 40,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: isMobile ? screenWidth - 32 : 450,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 20 : 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // HEADER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Iniciar sesión",
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: isMobile ? 22 : 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.black54),
                          onPressed: () {
                            clearMessages();
                            Navigator.of(context).pop();
                          },
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    Text(
                      "Ingresa tus credenciales",
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // MENSAJE DE ERROR
                    if (error.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red[200]!),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline, color: Colors.red[700], size: 24),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                error,
                                style: TextStyle(
                                  color: Colors.red[900],
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: clearMessages,
                              child: Icon(Icons.close, color: Colors.red[700], size: 20),
                            ),
                          ],
                        ),
                      ),

                    // MENSAJE DE ÉXITO
                    if (success.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green[200]!),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.green[700], size: 24),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                success,
                                style: TextStyle(
                                  color: Colors.green[900],
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.green[700],
                              ),
                            ),
                          ],
                        ),
                      ),

                    // CAMPO EMAIL
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Correo electrónico",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: emailCtrl,
                          enabled: !loading && success.isEmpty,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            hintText: "ejemplo@correo.com",
                            hintStyle: TextStyle(color: Colors.grey[400]),
                            prefixIcon: Icon(Icons.email_outlined, color: Colors.blue[600]),
                            filled: true,
                            fillColor: Colors.grey[50],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.blue[600]!, width: 2),
                            ),
                            disabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey[200]!),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // CAMPO PASSWORD
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Contraseña",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: passwordCtrl,
                          obscureText: true,
                          enabled: !loading && success.isEmpty,
                          decoration: InputDecoration(
                            hintText: "••••••••",
                            hintStyle: TextStyle(color: Colors.grey[400]),
                            prefixIcon: Icon(Icons.lock_outlined, color: Colors.blue[600]),
                            filled: true,
                            fillColor: Colors.grey[50],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.blue[600]!, width: 2),
                            ),
                            disabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey[200]!),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 15,
                          ),
                          onSubmitted: (_) => handleLogin(),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    // BOTÓN DE LOGIN
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: loading || success.isNotEmpty ? null : handleLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[600],
                          disabledBackgroundColor: Colors.grey[300],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: loading
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    "Ingresando...",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              )
                            : success.isNotEmpty
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Icon(Icons.check_circle, color: Colors.white, size: 22),
                                      SizedBox(width: 8),
                                      Text(
                                        "Redirigiendo...",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  )
                                : const Text(
                                    "Ingresar",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // LINK DE OLVIDÉ CONTRASEÑA
                    TextButton(
                      onPressed: () {
                        setState(() => showForgotPassword = true);
                      },
                      child: const Text(
                        '🔑 ¿Olvidaste tu contraseña?',
                        style: TextStyle(
                          color: Color(0xFF007bff),
                          fontSize: 16,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Modal para recuperar contraseña
            if (showForgotPassword)
              Container(
                color: Colors.black54,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 25,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.lock_reset, color: Colors.blue[600], size: 28),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Recuperar Contraseña',
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ingresa tu correo electrónico y te enviaremos un enlace',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: forgotEmailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(color: Colors.black87),
                          decoration: InputDecoration(
                            hintText: 'ejemplo@correo.com',
                            hintStyle: TextStyle(color: Colors.grey[400]),
                            prefixIcon: Icon(Icons.email_outlined, color: Colors.blue[600]),
                            filled: true,
                            fillColor: Colors.grey[50],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.blue[600]!, width: 2),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: loading ? null : handleForgotPassword,
                            icon: Icon(
                              loading ? Icons.hourglass_empty : Icons.send,
                              size: 20,
                            ),
                            label: Text(
                              loading ? 'Enviando...' : 'Enviar correo',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue[600],
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: Colors.grey[300],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                showForgotPassword = false;
                                forgotEmailCtrl.clear();
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.grey[700],
                              side: BorderSide(color: Colors.grey[300]!),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Cancelar',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}