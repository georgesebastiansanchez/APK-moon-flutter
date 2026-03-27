import 'package:flutter/material.dart';
import 'package:moon_flutter/widgets/compras_form.dart';
import 'package:moon_flutter/widgets/compras_table.dart';
import '../services/auth_service.dart';
import '../services/compra_service.dart';
import '../services/proveedor_service.dart';
import '../widgets/navbar_admin.dart';

class ComprasPage extends StatefulWidget {
  const ComprasPage({super.key});

  @override
  State<ComprasPage> createState() => _ComprasPageState();
}

class _ComprasPageState extends State<ComprasPage> {
  bool loading = false;
  String? error;
  List<Map<String, dynamic>> compras = [];
  List<Map<String, dynamic>> proveedores = [];
  Map<String, dynamic>? compraEditada;
  
  Map<String, dynamic>? userData;
  String userRole = 'user';

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _cargarCompras();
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

  Future<void> _cargarCompras() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final data = await CompraService.getAllCompras();
      debugPrint('✅ Compras cargadas: ${data.length}');
      
      setState(() {
        compras = data;
        loading = false;
      });
    } catch (e) {
      debugPrint('❌ Error cargando compras: $e');
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> _cargarProveedores() async {
    try {
      final data = await ProveedorService.getAllProveedores();
      setState(() => proveedores = data);
    } catch (e) {
      debugPrint('❌ Error cargando proveedores: $e');
    }
  }

  void _handleEditar(Map<String, dynamic> compra) {
    setState(() {
      compraEditada = compra;
      error = null;
    });
  }

  void _handleCancelar() {
    setState(() => compraEditada = null);
  }

  Future<void> _handleEliminar(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text(
          '¿Estás seguro de eliminar la compra #$id?\n\nEsta acción no se puede deshacer.',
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
        await CompraService.deleteCompra(id);
        await _cargarCompras();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Compra eliminada exitosamente'),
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
    setState(() => compraEditada = null);
    await _cargarCompras();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: NavbarAdmin(
        userData: userData,
        userRole: userRole,
        activeSection: 'compras',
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
              CompraForm(
                compraEditada: compraEditada,
                proveedores: proveedores,
                onGuardado: _handleGuardado,
                onCancelar: _handleCancelar,
              ),
              const SizedBox(height: 20),
              CompraTable(
                compras: compras,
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
        Row(
          children: [
            Icon(
              Icons.shopping_cart,
              size: isMobile ? 32 : 40,
              color: Colors.green.shade700,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Gestión de Compras',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: isMobile ? 24 : 32,
                    ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          'Administra y registra todas las compras de tu empresa',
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