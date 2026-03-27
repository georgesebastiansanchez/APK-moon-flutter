import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/modulo_service.dart';
import '../services/solicitud_service.dart';
import '../widgets/navbar_admin.dart';
import '../services/permiso_service.dart';
import '../widgets/permisos_activos_widget.dart';
import '../widgets/solicitudes_pendientes_widget.dart';
import '../widgets/modulos_disponibles_widget.dart';

class MisPermisosPage extends StatefulWidget {
  const MisPermisosPage({super.key});

  @override
  State<MisPermisosPage> createState() => _MisPermisosPageState();
}

class _MisPermisosPageState extends State<MisPermisosPage> {
  bool loading = false;
  String? error;
  List<Map<String, dynamic>> modulos = [];
  List<Map<String, dynamic>> misPermisos = [];
  List<Map<String, dynamic>> misSolicitudes = [];
  
  Map<String, dynamic>? userData;
  String userRole = 'user';

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _fetchData();
  }

  Future<void> _loadUserData() async {
    final data = await AuthService.getUserData();
    final role = await AuthService.getUserRole();
    
    setState(() {
      userData = data;
      userRole = role ?? 'user';
    });
  }

  Future<void> _fetchData() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final results = await Future.wait<List<Map<String, dynamic>>>([
        ModuloService.getAllModulos(),
        PermisoService.getMisPermisos(),
        SolicitudService.getMisSolicitudes(),
      ]);

      setState(() {
        modulos = results[0];
        misPermisos = results[1];
        misSolicitudes = results[2];
        loading = false;
      });

      debugPrint('✅ Módulos: ${modulos.length}');
      debugPrint('✅ Permisos: ${misPermisos.length}');
      debugPrint('✅ Solicitudes: ${misSolicitudes.length}');
    } catch (e) {
      debugPrint('❌ Error cargando datos: $e');
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  bool _tieneAcceso(int idModulo) {
    return misPermisos.any((p) =>
        p['IdModulo'] == idModulo &&
        (p['TieneAcceso'] == true || p['TieneAcceso'] == 1));
  }

  bool _tieneSolicitudPendiente(int idModulo) {
    return misSolicitudes.any((s) =>
        s['IdModulo'] == idModulo && s['Estado'] == 'pendiente');
  }

  Future<void> _solicitarPermiso(Map<String, dynamic> modulo) async {
    final justificacion = await _mostrarDialogoJustificacion(modulo);
    
    if (justificacion == null || justificacion.isEmpty) return;

    setState(() => loading = true);

    try {
      await SolicitudService.crearSolicitud(
        modulo['IdModulo'],
        justificacion,
      );

      await _fetchData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Solicitud enviada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  Future<String?> _mostrarDialogoJustificacion(Map<String, dynamic> modulo) async {
    final controller = TextEditingController();

    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Solicitar acceso a ${modulo['NombreModulo']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¿Por qué necesitas acceso a este módulo?',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Ej: Necesito gestionar el inventario de mi área...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(context, controller.text.trim());
              }
            },
            child: const Text('Enviar Solicitud'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: NavbarAdmin(
        userData: userData,
        userRole: userRole,
        activeSection: 'permisos',
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 12 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(isMobile),
              const SizedBox(height: 24),
              if (error != null) _buildErrorAlert(),
              if (loading && modulos.isEmpty)
                _buildLoadingIndicator()
              else ...[
                PermisosActivosWidget(
                  modulos: modulos,
                  tieneAcceso: _tieneAcceso,
                ),
                const SizedBox(height: 32),
                SolicitudesPendientesWidget(
                  solicitudes: misSolicitudes,
                  modulos: modulos,
                ),
                const SizedBox(height: 32),
                ModulosDisponiblesWidget(
                  modulos: modulos,
                  tieneAcceso: _tieneAcceso,
                  tieneSolicitudPendiente: _tieneSolicitudPendiente,
                  onSolicitarPermiso: _solicitarPermiso,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade700, Colors.blue.shade900],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isMobile ? 8 : 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.vpn_key,
                  color: Colors.white,
                  size: isMobile ? 24 : 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Mis Permisos',
                  style: TextStyle(
                    fontSize: isMobile ? 22 : 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Consulta tus permisos actuales y solicita acceso a nuevos módulos del sistema',
            style: TextStyle(
              fontSize: isMobile ? 13 : 15,
              color: Colors.white,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorAlert() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700),
          const SizedBox(width: 12),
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

  Widget _buildLoadingIndicator() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: CircularProgressIndicator(),
      ),
    );
  }
}