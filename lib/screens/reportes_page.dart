import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/reportes_service.dart';
import '../widgets/navbar_admin.dart';
import '../widgets/reportes_filters.dart';
import '../widgets/reportes_dashboard.dart';

class ReportesPage extends StatefulWidget {
  const ReportesPage({super.key});

  @override
  State<ReportesPage> createState() => _ReportesPageState();
}

class _ReportesPageState extends State<ReportesPage> {
  bool loading = false;
  String? error;
  Map<String, dynamic>? dashboardData;

  // Controladores de fecha
  DateTime fechaDesde = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime fechaHasta = DateTime.now();

  // Datos del usuario
  Map<String, dynamic>? userData;
  String userRole = 'user';
  bool isAdmin = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _fetchDashboard();
  }

Future<void> _loadUserData() async {
  final data = await AuthService.getUserData();
  final role = await AuthService.getUserRole();

  if (!mounted) return; // ✅ CLAVE

  setState(() {
    userData = data;
    userRole = role ?? 'user';
    isAdmin = role?.toLowerCase() == 'admin';
  });
}

  Future<void> _fetchDashboard() async {
    setState(() {
      loading = true;
      error = null;
      if (!mounted) return;
    });

    try {
      final data = await ReportesService.getDashboard(
        fechaDesde: fechaDesde,
        fechaHasta: fechaHasta,
      );

      setState(() {
        dashboardData = data;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  void _handleDateChange(DateTime desde, DateTime hasta) {
    setState(() {
      fechaDesde = desde;
      fechaHasta = hasta;
    });
  }

  Future<void> _handleDownloadPDF() async {
    try {
      await ReportesService.downloadPDF(
        fechaDesde: fechaDesde,
        fechaHasta: fechaHasta,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reporte descargado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al descargar: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: NavbarAdmin(
        userData: userData,
        userRole: userRole,
        activeSection: 'reportes',
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 12 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(context),
              const SizedBox(height: 20),

              // Filtros de fecha
              ReportesFilters(
                fechaDesde: fechaDesde,
                fechaHasta: fechaHasta,
                loading: loading,
                onDateChange: _handleDateChange,
                onRefresh: _fetchDashboard,
              ),
              const SizedBox(height: 20),

              // Mensaje de error
              if (error != null) _buildErrorAlert(),

              // Alerta si no es admin
              if (!isAdmin && !loading) _buildWarningAlert(),

              // Loading
              if (loading) _buildLoading(),

              // Dashboard content
              if (!loading && dashboardData != null)
                ReportesDashboard(
                  dashboardData: dashboardData!,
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
              Icons.bar_chart,
              size: isMobile ? 32 : 40,
              color: Colors.blue.shade700,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Dashboard de Reportes',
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
          'Análisis y estadísticas de tu negocio',
          style: TextStyle(
            fontSize: isMobile ? 14 : 16,
            color: Colors.grey.shade600,
          ),
        ),
        if (!isMobile) ...[
          const SizedBox(height: 15),
          ElevatedButton.icon(
            onPressed: _handleDownloadPDF,
            icon: const Icon(Icons.download),
            label: const Text('Descargar PDF'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade700,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            ),
          ),
        ],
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

  Widget _buildWarningAlert() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        border: Border.all(color: Colors.orange.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber, color: Colors.orange.shade700),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Solo los administradores tienen acceso completo a todos los reportes.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(50),
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 15),
            Text('Obteniendo datos...'),
          ],
        ),
      ),
    );
  }
}