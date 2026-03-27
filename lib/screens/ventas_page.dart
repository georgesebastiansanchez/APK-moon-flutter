import 'package:flutter/material.dart';
import 'package:moon_flutter/widgets/venta_form.dart';
import 'package:moon_flutter/widgets/venta_table.dart';
import '../services/auth_service.dart';
import '../services/ventas_service.dart';
import '../widgets/navbar_admin.dart';
import 'package:intl/intl.dart';


class VentasPage extends StatefulWidget {
  const VentasPage({super.key});

  @override
  State<VentasPage> createState() => _VentasPageState();
}

class _VentasPageState extends State<VentasPage> {
  bool loading = false;
  String? error;
  List<Map<String, dynamic>> ventas = [];
  Map<String, dynamic>? userData;
  String userRole = 'user';
  bool isAdmin = false;
  Map<String, dynamic>? ventaEditada;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _fetchVentas();
  }

  Future<void> _loadUserData() async {
    final data = await AuthService.getUserData();
    final role = await AuthService.getUserRole();
    setState(() {
      userData = data;
      userRole = role ?? 'user';
      isAdmin = role?.toLowerCase() == 'admin';
    });
  }

  Future<void> _fetchVentas() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final data = await VentasService.getAllVentas();
      setState(() {
        ventas = data;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString().replaceAll('Exception: ', '');
        loading = false;
      });
    }
  }

  void _handleEditar(Map<String, dynamic> venta) {
    setState(() {
      ventaEditada = venta;
      error = null;
    });
  }

  void _handleCancelar() {
    setState(() => ventaEditada = null);
  }

  Future<void> _handleGuardado() async {
    setState(() => ventaEditada = null);
    await _fetchVentas();
  }

  Future<void> _eliminarVenta(int id, String? cliente) async {
    final conf = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
            SizedBox(width: 10),
            Expanded(child: Text('Confirmar Eliminación')),
          ],
        ),
        content: Text(
          '¿Estás seguro de que deseas eliminar la venta del cliente ${cliente ?? "N/A"}?\n\nEsta acción no se puede deshacer.',
          style: const TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(c, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (conf != true) return;

    setState(() => loading = true);

    try {
      await VentasService.deleteVenta(id);
      await _fetchVentas();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Venta eliminada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final errorMsg = e.toString().replaceAll('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ $errorMsg'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  double get _totalVentas {
    return ventas.fold(0.0, (sum, v) {
      final total = v['Total'];
      if (total is num) return sum + total.toDouble();
      if (total is String) return sum + (double.tryParse(total) ?? 0.0);
      return sum;
    });
  }

  String _formatCurrency(dynamic v) {
    try {
      return NumberFormat.currency(
        locale: 'es_CO',
        symbol: '\$',
        decimalDigits: 0,
      ).format(v ?? 0);
    } catch (e) {
      return '\$0';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: NavbarAdmin(
        userData: userData,
        userRole: userRole,
        activeSection: 'ventas',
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
              VentaForm(
                ventaEditada: ventaEditada,
                onGuardado: _handleGuardado,
                onCancelar: _handleCancelar,
              ),
              const SizedBox(height: 20),
              VentaTable(
                ventas: ventas,
                loading: loading,
                onEditar: _handleEditar,
                onEliminar: _eliminarVenta,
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
          'Gestión de Ventas',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: isMobile ? 24 : 32,
              ),
        ),
        const SizedBox(height: 5),
        Text(
          'Administra y registra todas las ventas',
          style: TextStyle(
            fontSize: isMobile ? 14 : 16,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 15),
        Card(
          elevation: 2,
          color: Colors.green,
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 12 : 15),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.attach_money,
                  color: Colors.white,
                  size: isMobile ? 24 : 32,
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Ventas',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: isMobile ? 11 : 12,
                      ),
                    ),
                    Text(
                      _formatCurrency(_totalVentas),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isMobile ? 16 : 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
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
            child: Text(error!, style: TextStyle(color: Colors.red.shade900)),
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