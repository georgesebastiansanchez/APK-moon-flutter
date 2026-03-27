import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;

  // Controladores de texto
  final _numeroDocumentoController = TextEditingController();
  final _primerNombreController = TextEditingController();
  final _segundoNombreController = TextEditingController();
  final _primerApellidoController = TextEditingController();
  final _segundoApellidoController = TextEditingController();
  final _direccionController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _fechaNacimientoController = TextEditingController();
  final _edadController = TextEditingController();
  final _adminSecretController = TextEditingController();

  String _role = 'usuario';
  int _idTipoDocumento = 1; // Por defecto: CC
  DateTime? _selectedDate;

  // Tipos de documento disponibles
  final List<Map<String, dynamic>> _tiposDocumento = [
    {'id': 1, 'nombre': 'Cédula de Ciudadanía (CC)'},
    {'id': 2, 'nombre': 'Tarjeta de Identidad (TI)'},
    {'id': 3, 'nombre': 'Tarjeta de Extranjería (TE)'},
  ];

  @override
  void dispose() {
    _numeroDocumentoController.dispose();
    _primerNombreController.dispose();
    _segundoNombreController.dispose();
    _primerApellidoController.dispose();
    _segundoApellidoController.dispose();
    _direccionController.dispose();
    _telefonoController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _fechaNacimientoController.dispose();
    _edadController.dispose();
    _adminSecretController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 6570)), // 18 años atrás
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue[600]!,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _fechaNacimientoController.text =
            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    String roleToSend = 'user';
    if (_role == 'admin') {
      if (_adminSecretController.text == 'Alirio120120\$') {
        roleToSend = 'admin';
      } else {
        _showDialog('Error', '❌ Clave de administrador incorrecta');
        setState(() => _loading = false);
        return;
      }
    }

    final payload = {
      'NumeroDocumento': _numeroDocumentoController.text,
      'Nombre1': _primerNombreController.text,
      'Nombre2': _segundoNombreController.text,
      'Apellido1': _primerApellidoController.text,
      'Apellido2': _segundoApellidoController.text,
      'Email': _emailController.text,
      'Contrasena': _passwordController.text,
      'password_confirmation': _passwordController.text,
      'FechaNacimiento': _fechaNacimientoController.text,
      'Direccion': _direccionController.text,
      'Telefono': _telefonoController.text,
      'Edad': _edadController.text,
      'Role': roleToSend,
      'IdTipoDocumento': _idTipoDocumento,
    };

    try {
      final response = await http.post(
        Uri.parse('https://web-production-d9e15.up.railway.app/api/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(payload),
      );

      Map<String, dynamic> data = {};

      try {
        data = json.decode(response.body);
      } catch (e) {
        if (response.statusCode != 200) {
          _showDialog(
            'Error del Servidor',
            '❌ Error ${response.statusCode}. El servidor respondió de forma inesperada.',
          );
          setState(() => _loading = false);
          return;
        }
      }

      if (response.statusCode == 200) {
        _showDialog(
          '✅ Registro Exitoso',
          'Usuario registrado correctamente. Ya puedes iniciar sesión.',
          onClose: () {
            _clearForm();
            Navigator.pushReplacementNamed(context, '/login');
          },
        );
      } else {
        String errorMessage = '❌ Error al registrar usuario';
        if (data['errors'] != null) {
          errorMessage = '❌ Errores de validación:\n\n';
          data['errors'].forEach((field, errors) {
            errorMessage += '$field: ${errors.join(", ")}\n';
          });
        } else if (data['message'] != null) {
          errorMessage = '❌ ${data['message']}';
        }
        _showDialog('Error', errorMessage);
      }
    } catch (error) {
      _showDialog('Error', '❌ Fallo en la conexión de red.');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _clearForm() {
    _numeroDocumentoController.clear();
    _primerNombreController.clear();
    _segundoNombreController.clear();
    _primerApellidoController.clear();
    _segundoApellidoController.clear();
    _direccionController.clear();
    _telefonoController.clear();
    _emailController.clear();
    _passwordController.clear();
    _fechaNacimientoController.clear();
    _edadController.clear();
    _adminSecretController.clear();
    setState(() {
      _role = 'usuario';
      _idTipoDocumento = 1;
      _selectedDate = null;
    });
  }

  void _showDialog(String title, String message, {VoidCallback? onClose}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        content: Text(message, style: const TextStyle(color: Colors.black87)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (onClose != null) onClose();
            },
            child: Text('OK', style: TextStyle(color: Colors.blue[600], fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    bool required = false,
    TextInputType? keyboardType,
    bool obscureText = false,
    int? maxLength,
    String? Function(String?)? validator,
    VoidCallback? onTap,
    bool readOnly = false,
    IconData? icon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      maxLength: maxLength,
      readOnly: readOnly,
      onTap: onTap,
      style: const TextStyle(color: Colors.black87, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[700], fontSize: 14, fontWeight: FontWeight.w600),
        prefixIcon: icon != null ? Icon(icon, color: Colors.blue[600]) : null,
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
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red[400]!),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red[600]!, width: 2),
        ),
        counterStyle: TextStyle(color: Colors.grey[600]),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      validator: validator ??
          (required
              ? (value) {
                  if (value == null || value.isEmpty) {
                    return 'Este campo es requerido';
                  }
                  return null;
                }
              : null),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, bool isMobile) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.blue[600], size: isMobile ? 20 : 24),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              color: Colors.black87,
              fontSize: isMobile ? 16 : 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.person_add, color: Colors.white, size: isMobile ? 20 : 24),
            const SizedBox(width: 8),
            Text(
              'Registro de Usuario',
              style: TextStyle(fontSize: isMobile ? 18 : 20, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        backgroundColor: Colors.blue[700],
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            padding: EdgeInsets.all(isMobile ? 20 : 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Sección: Tipo y Número de Documento
                  _buildSectionHeader('Documento de Identidad', Icons.badge, isMobile),

                  // Tipo de Documento (Dropdown)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: _idTipoDocumento,
                        isExpanded: true,
                        dropdownColor: Colors.white,
                        style: const TextStyle(color: Colors.black87, fontSize: 15),
                        icon: Icon(Icons.arrow_drop_down, color: Colors.blue[600]),
                        items: _tiposDocumento.map((tipo) {
                          return DropdownMenuItem<int>(
                            value: tipo['id'],
                            child: Text(tipo['nombre']),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => _idTipoDocumento = value!);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Número de Documento
                  _buildTextField(
                    controller: _numeroDocumentoController,
                    label: 'Número de Documento',
                    icon: Icons.numbers,
                    keyboardType: TextInputType.number,
                    required: true,
                  ),
                  const SizedBox(height: 24),

                  // Sección: Información Personal
                  _buildSectionHeader('Información Personal', Icons.person, isMobile),

                  _buildTextField(
                    controller: _primerNombreController,
                    label: 'Primer Nombre',
                    icon: Icons.person_outline,
                    required: true,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _segundoNombreController,
                    label: 'Segundo Nombre (Opcional)',
                    icon: Icons.person_outline,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _primerApellidoController,
                    label: 'Primer Apellido',
                    icon: Icons.person_outline,
                    required: true,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _segundoApellidoController,
                    label: 'Segundo Apellido (Opcional)',
                    icon: Icons.person_outline,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _fechaNacimientoController,
                    label: 'Fecha de Nacimiento',
                    icon: Icons.calendar_today,
                    readOnly: true,
                    required: true,
                    onTap: () => _selectDate(context),
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _edadController,
                    label: 'Edad',
                    icon: Icons.cake,
                    keyboardType: TextInputType.number,
                    required: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Este campo es requerido';
                      }
                      final edad = int.tryParse(value);
                      if (edad == null || edad < 1 || edad > 120) {
                        return 'Ingresa una edad válida (1-120)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Sección: Contacto
                  _buildSectionHeader('Información de Contacto', Icons.contact_phone, isMobile),

                  _buildTextField(
                    controller: _direccionController,
                    label: 'Dirección',
                    icon: Icons.home_outlined,
                    required: true,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _telefonoController,
                    label: 'Teléfono',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    required: true,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _emailController,
                    label: 'Correo electrónico',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    required: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Este campo es requerido';
                      }
                      if (!value.contains('@')) {
                        return 'Ingresa un correo válido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _passwordController,
                    label: 'Contraseña (mínimo 6 caracteres)',
                    icon: Icons.lock_outlined,
                    obscureText: true,
                    required: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Este campo es requerido';
                      }
                      if (value.length < 6) {
                        return 'La contraseña debe tener al menos 6 caracteres';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Sección: Tipo de Usuario
                  _buildSectionHeader('Tipo de Usuario', Icons.admin_panel_settings, isMobile),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _role,
                        isExpanded: true,
                        dropdownColor: Colors.white,
                        style: const TextStyle(color: Colors.black87, fontSize: 15),
                        icon: Icon(Icons.arrow_drop_down, color: Colors.blue[600]),
                        items: const [
                          DropdownMenuItem(value: 'usuario', child: Text('👤 Usuario')),
                          DropdownMenuItem(value: 'admin', child: Text('👨‍💼 Administrador')),
                        ],
                        onChanged: (value) {
                          setState(() => _role = value!);
                        },
                      ),
                    ),
                  ),
                  if (_role == 'admin') ...[
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _adminSecretController,
                      label: 'Clave secreta de administrador',
                      icon: Icons.key,
                      obscureText: true,
                      required: true,
                    ),
                  ],
                  const SizedBox(height: 32),

                  // Botón de Registro
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[600],
                        disabledBackgroundColor: Colors.grey[300],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: _loading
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
                                  'Registrando...',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            )
                          : const Text(
                              'Registrar Usuario',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Botón para ir al Login
                  TextButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                    child: Text(
                      '¿Ya tienes cuenta? Inicia sesión',
                      style: TextStyle(
                        color: Colors.blue[700],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}