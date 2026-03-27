import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/producto_service.dart';
import '../widgets/navbar_admin.dart';
import '../widgets/producto_form.dart';
import '../widgets/producto_table.dart';

class InventarioPage extends StatefulWidget {
  const InventarioPage({super.key});

  @override
  State<InventarioPage> createState() => _InventarioPageState();
}

class _InventarioPageState extends State<InventarioPage> {
  bool loading = false;
  String? error;
  List<Map<String, dynamic>> productos = [];
  Map<String, dynamic>? productoEditado;
  
  Map<String, dynamic>? userData;
  String userRole = 'user';

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _cargarProductos();
  }

  Future<void> _loadUserData() async {
    final data = await AuthService.getUserData();
    final role = await AuthService.getUserRole();
    
    setState(() {
      userData = data;
      userRole = role ?? 'user';
    });
  }

  Future<void> _cargarProductos() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final data = await ProductoService.getAllProductos();
      debugPrint('✅ Productos cargados: ${data.length}');
      if (data.isNotEmpty) {
        debugPrint('📦 Primer producto: ${data[0]}');
      }
      
      setState(() {
        productos = data;
        loading = false;
      });
    } catch (e) {
      debugPrint('❌ Error cargando productos: $e');
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  void _handleEditar(Map<String, dynamic> producto) {
    setState(() {
      productoEditado = producto;
      error = null;
    });
  }

  void _handleCancelar() {
    setState(() => productoEditado = null);
  }

  Future<void> _handleEliminar(int id, String nombre) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text(
          '¿Estás seguro de eliminar el producto "$nombre"?\n\nEsta acción no se puede deshacer.',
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
        await ProductoService.deleteProducto(id);
        await _cargarProductos();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Producto eliminado exitosamente'),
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
    setState(() => productoEditado = null);
    await _cargarProductos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: NavbarAdmin(
        userData: userData,
        userRole: userRole,
        activeSection: 'inventario',
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 20),
              if (error != null) _buildErrorAlert(),
              ProductoForm(
                productoEditado: productoEditado,
                onGuardado: _handleGuardado,
                onCancelar: _handleCancelar,
              ),
              const SizedBox(height: 20),
              ProductoTable(
                productos: productos,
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

  Widget _buildHeader(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gestión de Productos',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: isMobile ? 24 : 32,
              ),
        ),
        const SizedBox(height: 5),
        Text(
          'Administra el inventario de productos de tu empresa de forma eficiente',
          style: TextStyle(
            fontSize: isMobile ? 14 : 16,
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