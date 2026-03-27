import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/proveedor_service.dart';
import '../widgets/navbar_admin.dart';

class ProveedoresPage extends StatefulWidget {
  const ProveedoresPage({super.key});

  @override
  State<ProveedoresPage> createState() => _ProveedoresPageState();
}

class _ProveedoresPageState extends State<ProveedoresPage> {
  bool loading = false;
  String? error;
  List<Map<String, dynamic>> proveedores = [];
  Map<String, dynamic>? proveedorEditado;
  
  Map<String, dynamic>? userData;
  String userRole = 'user';

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _cargarProveedores();
  }

  Future<void> _loadUserData() async {
    final data = await AuthService.getUserData();
    final role = await AuthService.getUserRole();
    
    setState(() {
      userData = data;
      userRole = role ?? 'user';
    });
  }

  Future<void> _cargarProveedores() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final data = await ProveedorService.getAllProveedores();
      debugPrint('✅ Proveedores cargados: ${data.length}');
      if (data.isNotEmpty) {
        debugPrint('📦 Primer proveedor: ${data[0]}');
      }
      
      setState(() {
        proveedores = data;
        loading = false;
      });
    } catch (e) {
      debugPrint('❌ Error cargando proveedores: $e');
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  void _handleEditar(Map<String, dynamic> proveedor) {
    setState(() {
      proveedorEditado = proveedor;
      error = null;
    });
  }

  void _handleCancelar() {
    setState(() => proveedorEditado = null);
  }

  Future<void> _handleEliminar(int id, String nombre) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text(
          '¿Estás seguro de eliminar el proveedor "$nombre"?\n\nEsta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ProveedorService.deleteProveedor(id);
        await _cargarProveedores();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Proveedor eliminado exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString()),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _handleGuardado() async {
    setState(() => proveedorEditado = null);
    await _cargarProveedores();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: NavbarAdmin(
        userData: userData,
        userRole: userRole,
        activeSection: 'proveedores',
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              if (error != null) _buildErrorAlert(),
              _ProveedorForm(
                proveedorEditado: proveedorEditado,
                onGuardado: _handleGuardado,
                onCancelar: _handleCancelar,
              ),
              const SizedBox(height: 20),
              _ProveedorTable(
                proveedores: proveedores,
                loading: loading,
                onEditar: _handleEditar,
                onEliminar: _handleEliminar,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gestión de Proveedores',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 5),
        Text(
          'Administra los proveedores de tu empresa de forma eficiente',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorAlert() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              error!,
              style: TextStyle(color: Colors.red.shade900),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => setState(() => error = null),
            color: Colors.red.shade700,
          ),
        ],
      ),
    );
  }
}

// Formulario de proveedor
class _ProveedorForm extends StatefulWidget {
  final Map<String, dynamic>? proveedorEditado;
  final VoidCallback onGuardado;
  final VoidCallback onCancelar;

  const _ProveedorForm({
    this.proveedorEditado,
    required this.onGuardado,
    required this.onCancelar,
  });

  @override
  State<_ProveedorForm> createState() => _ProveedorFormState();
}

class _ProveedorFormState extends State<_ProveedorForm> {
  final _formKey = GlobalKey<FormState>();
  bool loading = false;
  
  late TextEditingController nombreProveedorCtrl;
  late TextEditingController contactoCtrl;
  late TextEditingController telefonoCtrl;
  late TextEditingController emailCtrl;
  late TextEditingController direccionCtrl;
  
  bool activo = true;

  @override
  void initState() {
    super.initState();
    nombreProveedorCtrl = TextEditingController();
    contactoCtrl = TextEditingController();
    telefonoCtrl = TextEditingController();
    emailCtrl = TextEditingController();
    direccionCtrl = TextEditingController();
    _loadFormData();
  }

  @override
  void didUpdateWidget(_ProveedorForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.proveedorEditado != oldWidget.proveedorEditado) {
      _loadFormData();
    }
  }

  void _loadFormData() {
    if (widget.proveedorEditado != null) {
      final p = widget.proveedorEditado!;
      nombreProveedorCtrl.text = p['NombreProveedor']?.toString() ?? '';
      contactoCtrl.text = p['Contacto']?.toString() ?? '';
      telefonoCtrl.text = p['Telefono']?.toString() ?? '';
      emailCtrl.text = p['Email']?.toString() ?? '';
      direccionCtrl.text = p['Direccion']?.toString() ?? '';
      
      if (p['Activo'] != null) {
        final activoValue = p['Activo'];
        if (activoValue is bool) {
          activo = activoValue;
        } else if (activoValue is int) {
          activo = activoValue == 1;
        } else if (activoValue is String) {
          activo = activoValue == '1' || activoValue.toLowerCase() == 'true';
        } else {
          activo = true;
        }
      } else {
        activo = true;
      }
    } else {
      nombreProveedorCtrl.clear();
      contactoCtrl.clear();
      telefonoCtrl.clear();
      emailCtrl.clear();
      direccionCtrl.clear();
      activo = true;
    }
  }

  @override
  void dispose() {
    nombreProveedorCtrl.dispose();
    contactoCtrl.dispose();
    telefonoCtrl.dispose();
    emailCtrl.dispose();
    direccionCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      final data = {
        'NombreProveedor': nombreProveedorCtrl.text.trim(),
        'Contacto': contactoCtrl.text.trim(),
        'Telefono': telefonoCtrl.text.trim(),
        'Email': emailCtrl.text.trim(),
        'Direccion': direccionCtrl.text.trim(),
        'Activo': activo ? 1 : 0,
      };

      debugPrint('📤 Enviando datos: $data');

      if (widget.proveedorEditado != null) {
        final id = widget.proveedorEditado!['IdProveedor'] ?? widget.proveedorEditado!['id'];
        await ProveedorService.updateProveedor(id, data);
      } else {
        await ProveedorService.createProveedor(data);
      }

      widget.onGuardado();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.proveedorEditado != null
                ? 'Proveedor actualizado exitosamente'
                : 'Proveedor creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Error al guardar: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.proveedorEditado != null;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isEditing ? Icons.edit : Icons.add,
                      color: Colors.blue,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEditing ? 'Editar Proveedor' : 'Agregar Nuevo Proveedor',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          isEditing
                              ? 'Modifica los datos del proveedor'
                              : 'Completa los datos del nuevo proveedor',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: nombreProveedorCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre del Proveedor *',
                  hintText: 'Ej: Distribuciones ABC S.A.',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.business),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El nombre del proveedor es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: contactoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Contacto Principal',
                        hintText: 'Nombre del contacto',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: TextFormField(
                      controller: telefonoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Teléfono',
                        hintText: 'Ej: 3101234567',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.phone),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: emailCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        hintText: 'contacto@empresa.com',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.email),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                          if (!emailRegex.hasMatch(value)) {
                            return 'Email no válido';
                          }
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Estado',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile(
                          value: activo,
                          onChanged: (value) {
                            setState(() => activo = value);
                          },
                          title: Text(activo ? 'Activo' : 'Inactivo'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: direccionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Dirección',
                  hintText: 'Dirección completa',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                maxLines: 2,
              ),
              const Divider(height: 40),

              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: loading ? null : _handleSubmit,
                    icon: loading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save),
                    label: Text(
                      loading
                          ? 'Guardando...'
                          : isEditing
                              ? 'Actualizar'
                              : 'Crear Proveedor',
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 15,
                      ),
                    ),
                  ),
                  if (isEditing) ...[
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: loading ? null : widget.onCancelar,
                      icon: const Icon(Icons.close),
                      label: const Text('Cancelar'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 25,
                          vertical: 15,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Tabla de proveedores
class _ProveedorTable extends StatelessWidget {
  final List<Map<String, dynamic>> proveedores;
  final bool loading;
  final Function(Map<String, dynamic>) onEditar;
  final Function(int, String) onEliminar;

  const _ProveedorTable({
    required this.proveedores,
    required this.loading,
    required this.onEditar,
    required this.onEliminar,
  });

  bool _isActivo(dynamic activo) {
    if (activo == null) return false;
    if (activo is bool) return activo;
    if (activo is int) return activo == 1;
    if (activo is String) return activo == '1' || activo.toLowerCase() == 'true';
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(50),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              border: Border(
                bottom: BorderSide(color: Colors.grey.shade200),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.local_shipping, color: Colors.blue),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Lista de Proveedores',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${proveedores.length} ${proveedores.length == 1 ? "proveedor registrado" : "proveedores registrados"}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text('Total: ${proveedores.length}'),
                  backgroundColor: Colors.blue,
                  labelStyle: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),

          if (proveedores.isEmpty)
            Padding(
              padding: const EdgeInsets.all(50),
              child: Column(
                children: [
                  Icon(Icons.local_shipping_outlined,
                      size: 60, color: Colors.grey.shade400),
                  const SizedBox(height: 15),
                  Text(
                    'No hay proveedores registrados',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Agrega el primer proveedor usando el formulario de arriba',
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                ],
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: MaterialStateProperty.all(Colors.grey.shade50),
                columns: const [
                  DataColumn(label: Text('ID', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Proveedor', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Contacto', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Teléfono', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Email', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Estado', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Acciones', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: proveedores.map((proveedor) {
                  final id = proveedor['IdProveedor'] ?? proveedor['id'];
                  
                  return DataRow(
                    cells: [
                      DataCell(
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '$id',
                              style: const TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              proveedor['NombreProveedor'] ?? 'N/A',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            if (proveedor['Direccion'] != null && proveedor['Direccion'].toString().isNotEmpty)
                              Text(
                                proveedor['Direccion'],
                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      DataCell(Text(proveedor['Contacto'] ?? '-')),
                      DataCell(Text(proveedor['Telefono'] ?? '-')),
                      DataCell(Text(proveedor['Email'] ?? '-')),
                      DataCell(
                        Chip(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _isActivo(proveedor['Activo'])
                                    ? Icons.check_circle
                                    : Icons.cancel,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                _isActivo(proveedor['Activo']) ? 'Activo' : 'Inactivo',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                          backgroundColor: _isActivo(proveedor['Activo'])
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, size: 20),
                              color: Colors.blue,
                              onPressed: () => onEditar(proveedor),
                              tooltip: 'Editar',
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, size: 20),
                              color: Colors.red,
                              onPressed: () => onEliminar(
                                id,
                                proveedor['NombreProveedor'],
                              ),
                              tooltip: 'Eliminar',
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}