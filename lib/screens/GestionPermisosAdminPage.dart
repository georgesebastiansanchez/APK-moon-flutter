import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/modulo_service.dart';
import '../services/solicitud_service.dart';
import '../widgets/navbar_admin.dart';
import 'gestion_permisos_activos_page.dart';

class GestionPermisosAdminPage extends StatefulWidget {
  const GestionPermisosAdminPage({super.key});

  @override
  State<GestionPermisosAdminPage> createState() => _GestionPermisosAdminPageState();
}

class _GestionPermisosAdminPageState extends State<GestionPermisosAdminPage> {
  bool loading = false;
  String? error;
  List<Map<String, dynamic>> modulos = [];
  List<Map<String, dynamic>> solicitudes = [];
  
  Map<String, dynamic>? userData;
  String userRole = 'user';
  
  String filtroEstado = 'todas';
  String filtroModulo = 'todos';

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
      final results = await Future.wait([
        ModuloService.getAllModulos(),
        SolicitudService.getAllSolicitudes(),
      ]);

      setState(() {
        modulos = results[0];
        solicitudes = results[1];
        loading = false;
      });

      debugPrint('✅ Módulos: ${modulos.length}');
      debugPrint('✅ Solicitudes: ${solicitudes.length}');
    } catch (e) {
      debugPrint('❌ Error cargando datos: $e');
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  List<Map<String, dynamic>> get solicitudesFiltradas {
    var filtered = solicitudes;
    
    // Filtrar por estado
    if (filtroEstado != 'todas') {
      String estadoBuscado;
      switch (filtroEstado) {
        case 'pendientes':
          estadoBuscado = 'pendiente';
          break;
        case 'aprobadas':
          estadoBuscado = 'aprobada';
          break;
        case 'rechazadas':
          estadoBuscado = 'rechazada';
          break;
        default:
          estadoBuscado = '';
      }
      
      if (estadoBuscado.isNotEmpty) {
        filtered = filtered.where((s) {
          final estado = s['Estado']?.toString().toLowerCase() ?? '';
          return estado == estadoBuscado;
        }).toList();
      }
    }
    
    // Filtrar por módulo
    if (filtroModulo != 'todos') {
      final idModulo = int.tryParse(filtroModulo);
      if (idModulo != null) {
        filtered = filtered.where((s) => s['IdModulo'] == idModulo).toList();
      }
    }
    
    return filtered;
  }

  String _getNombreModulo(int idModulo) {
    final modulo = modulos.firstWhere(
      (m) => m['IdModulo'] == idModulo,
      orElse: () => {'NombreModulo': 'Módulo desconocido'},
    );
    return modulo['NombreModulo'] ?? 'Desconocido';
  }

  String _getNombreUsuario(Map<String, dynamic> solicitud) {
    if (solicitud['usuario'] != null) {
      final usuario = solicitud['usuario'];
      final nombre = usuario['Nombre'] ?? 
                     usuario['nombre'] ?? 
                     usuario['NombreCompleto'] ?? 
                     usuario['nombre_completo'] ??
                     usuario['Email'] ??
                     usuario['email'];
      
      if (nombre != null && nombre.toString().isNotEmpty) {
        return nombre.toString();
      }
    }
    
    final nombre = solicitud['NombreUsuario'] ?? 
                   solicitud['Nombre'] ?? 
                   solicitud['nombre'] ?? 
                   solicitud['NombreCompleto'] ?? 
                   solicitud['nombre_completo'] ?? 
                   null;
    
    if (nombre != null && nombre.toString().isNotEmpty) {
      return nombre.toString();
    }
    
    final documento = solicitud['NumeroDocumento'] ?? 
                     solicitud['numero_documento'] ??
                     null;
    
    if (documento != null) {
      return 'Usuario $documento';
    }
    
    return 'Usuario desconocido';
  }

  String _getEmailUsuario(Map<String, dynamic> solicitud) {
    if (solicitud['usuario'] != null) {
      final usuario = solicitud['usuario'];
      final email = usuario['Email'] ?? 
                    usuario['email'] ?? 
                    usuario['CorreoElectronico'] ?? 
                    usuario['correo_electronico'];
      
      if (email != null && email.toString().isNotEmpty) {
        return email.toString();
      }
    }
    
    final email = solicitud['EmailUsuario'] ?? 
                  solicitud['Email'] ?? 
                  solicitud['email'] ?? 
                  solicitud['CorreoElectronico'] ?? 
                  solicitud['correo_electronico'] ?? 
                  solicitud['correo'] ??
                  null;
    
    if (email != null && email.toString().isNotEmpty) {
      return email.toString();
    }
    
    return '';
  }

  Future<void> _aprobarSolicitud(Map<String, dynamic> solicitud) async {
    final confirmar = await _mostrarDialogoConfirmacion(
      'Aprobar Solicitud',
      '¿Deseas aprobar el acceso de ${_getNombreUsuario(solicitud)} al módulo ${_getNombreModulo(solicitud['IdModulo'])}?',
      Colors.green,
      Icons.check_circle,
    );

    if (confirmar != true) return;

    setState(() => loading = true);

    try {
      await SolicitudService.aprobarSolicitud(solicitud['IdSolicitud']);
      await _fetchData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Solicitud aprobada exitosamente'),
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

  Future<void> _rechazarSolicitud(Map<String, dynamic> solicitud) async {
    final motivo = await _mostrarDialogoRechazo(solicitud);

    if (motivo == null || motivo.isEmpty) return;

    setState(() => loading = true);

    try {
      await SolicitudService.rechazarSolicitud(
        solicitud['IdSolicitud'],
        motivo,
      );
      await _fetchData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Solicitud rechazada'),
            backgroundColor: Colors.orange,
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

  Future<bool?> _mostrarDialogoConfirmacion(
    String titulo,
    String mensaje,
    Color color,
    IconData icon,
  ) async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(child: Text(titulo)),
          ],
        ),
        content: Text(mensaje),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  Future<String?> _mostrarDialogoRechazo(Map<String, dynamic> solicitud) async {
    final controller = TextEditingController();

    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.cancel, color: Colors.red.shade700),
            const SizedBox(width: 12),
            const Expanded(child: Text('Rechazar Solicitud')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¿Por qué rechazas esta solicitud?',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Usuario: ${_getNombreUsuario(solicitud)}',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            Text(
              'Módulo: ${_getNombreModulo(solicitud['IdModulo'])}',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Motivo del rechazo...',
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
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Rechazar'),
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
        activeSection: 'gestion_permisos',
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
              _buildEstadisticas(isMobile),
              const SizedBox(height: 24),
              _buildFiltros(isMobile),
              const SizedBox(height: 24),
              if (loading && solicitudes.isEmpty)
                _buildLoadingIndicator()
              else
                _buildSolicitudesList(isMobile),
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
          colors: [Colors.purple.shade700, Colors.purple.shade900],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.3),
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
                  Icons.admin_panel_settings,
                  color: Colors.white,
                  size: isMobile ? 24 : 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Gestión de Permisos',
                  style: TextStyle(
                    fontSize: isMobile ? 22 : 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              if (!isMobile)
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const GestionPermisosActivosPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.verified_user, size: 18),
                  label: const Text('Permisos Activos'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.purple.shade700,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 2,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Administra las solicitudes de acceso a los módulos del sistema',
            style: TextStyle(
              fontSize: isMobile ? 13 : 15,
              color: Colors.white,
              height: 1.5,
            ),
          ),
          if (isMobile) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const GestionPermisosActivosPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.verified_user, size: 18),
                label: const Text('Ver Permisos Activos'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.purple.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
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

  Widget _buildEstadisticas(bool isMobile) {
    final pendientes = solicitudes.where((s) => s['Estado'] == 'pendiente').length;
    final aprobadas = solicitudes.where((s) => s['Estado'] == 'aprobada').length;
    final rechazadas = solicitudes.where((s) => s['Estado'] == 'rechazada').length;

    if (isMobile) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildEstadisticaCard('Pendientes', pendientes.toString(), Icons.schedule, Colors.orange, isMobile)),
              const SizedBox(width: 12),
              Expanded(child: _buildEstadisticaCard('Aprobadas', aprobadas.toString(), Icons.check_circle, Colors.green, isMobile)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildEstadisticaCard('Rechazadas', rechazadas.toString(), Icons.cancel, Colors.red, isMobile)),
              const SizedBox(width: 12),
              Expanded(child: _buildEstadisticaCard('Total', solicitudes.length.toString(), Icons.list_alt, Colors.blue, isMobile)),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: _buildEstadisticaCard('Pendientes', pendientes.toString(), Icons.schedule, Colors.orange, isMobile)),
        const SizedBox(width: 16),
        Expanded(child: _buildEstadisticaCard('Aprobadas', aprobadas.toString(), Icons.check_circle, Colors.green, isMobile)),
        const SizedBox(width: 16),
        Expanded(child: _buildEstadisticaCard('Rechazadas', rechazadas.toString(), Icons.cancel, Colors.red, isMobile)),
        const SizedBox(width: 16),
        Expanded(child: _buildEstadisticaCard('Total', solicitudes.length.toString(), Icons.list_alt, Colors.blue, isMobile)),
      ],
    );
  }

  Widget _buildEstadisticaCard(String label, String valor, IconData icon, Color color, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: isMobile ? 24 : 32),
          SizedBox(height: isMobile ? 8 : 12),
          Text(
            valor,
            style: TextStyle(
              fontSize: isMobile ? 22 : 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: isMobile ? 11 : 14,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFiltros(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filtrar solicitudes:',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
              fontSize: isMobile ? 13 : 14,
            ),
          ),
          const SizedBox(height: 16),
          
          // Filtro por estado
          Text(
            'Por estado:',
            style: TextStyle(
              fontSize: isMobile ? 12 : 13,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFiltroChip('Todas', 'todas', Colors.blue, isMobile, true),
                const SizedBox(width: 8),
                _buildFiltroChip('Pendientes', 'pendientes', Colors.orange, isMobile, true),
                const SizedBox(width: 8),
                _buildFiltroChip('Aprobadas', 'aprobadas', Colors.green, isMobile, true),
                const SizedBox(width: 8),
                _buildFiltroChip('Rechazadas', 'rechazadas', Colors.red, isMobile, true),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Filtro por módulo
          Text(
            'Por módulo:',
            style: TextStyle(
              fontSize: isMobile ? 12 : 13,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFiltroChip('Todos', 'todos', Colors.purple, isMobile, false),
                const SizedBox(width: 8),
                ...modulos.map((modulo) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _buildFiltroChip(
                    modulo['NombreModulo'] ?? 'Desconocido',
                    modulo['IdModulo'].toString(),
                    Colors.purple,
                    isMobile,
                    false,
                  ),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltroChip(String label, String value, Color color, bool isMobile, bool isEstado) {
    final isSelected = isEstado 
        ? filtroEstado == value 
        : filtroModulo == value;
    
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(fontSize: isMobile ? 12 : 14),
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          if (isEstado) {
            filtroEstado = value;
          } else {
            filtroModulo = value;
          }
        });
      },
      selectedColor: color.withOpacity(0.2),
      checkmarkColor: color,
      labelStyle: TextStyle(
        color: isSelected ? color : Colors.grey.shade700,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      side: BorderSide(
        color: isSelected ? color : Colors.grey.shade300,
        width: isSelected ? 2 : 1,
      ),
    );
  }

  Widget _buildSolicitudesList(bool isMobile) {
    final solicitudesMostrar = solicitudesFiltradas;

    if (solicitudesMostrar.isEmpty) {
      return _buildEmptyState(isMobile);
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: solicitudesMostrar.length,
      itemBuilder: (context, index) {
        final solicitud = solicitudesMostrar[index];
        return _buildSolicitudCard(solicitud, isMobile);
      },
    );
  }

  Widget _buildSolicitudCard(Map<String, dynamic> solicitud, bool isMobile) {
    final estado = solicitud['Estado'];
    Color estadoColor;
    IconData estadoIcon;

    switch (estado) {
      case 'pendiente':
        estadoColor = Colors.orange;
        estadoIcon = Icons.schedule;
        break;
      case 'aprobada':
        estadoColor = Colors.green;
        estadoIcon = Icons.check_circle;
        break;
      case 'rechazada':
        estadoColor = Colors.red;
        estadoIcon = Icons.cancel;
        break;
      default:
        estadoColor = Colors.grey;
        estadoIcon = Icons.help;
    }

    return Card(
      margin: EdgeInsets.only(bottom: isMobile ? 12 : 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: estadoColor.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 14 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.person,
                    color: Colors.blue.shade700,
                    size: isMobile ? 18 : 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getNombreUsuario(solicitud),
                        style: TextStyle(
                          fontSize: isMobile ? 14 : 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (_getEmailUsuario(solicitud).isNotEmpty)
                        Text(
                          _getEmailUsuario(solicitud),
                          style: TextStyle(
                            fontSize: isMobile ? 11 : 12,
                            color: Colors.grey.shade600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 8 : 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: estadoColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(estadoIcon, color: Colors.white, size: isMobile ? 14 : 16),
                      const SizedBox(width: 6),
                      Text(
                        estado.toUpperCase(),
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: isMobile ? 10 : 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            
            // Módulo
            Row(
              children: [
                Icon(Icons.apps, color: Colors.grey.shade600, size: isMobile ? 16 : 18),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: isMobile ? 12 : 14,
                        color: Colors.grey.shade700,
                      ),
                      children: [
                        const TextSpan(
                          text: 'Módulo: ',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        TextSpan(
                          text: _getNombreModulo(solicitud['IdModulo']),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Justificación
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(isMobile ? 10 : 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Justificación:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                      fontSize: isMobile ? 11 : 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    solicitud['Justificacion'] ?? 'Sin justificación',
                    style: TextStyle(
                      color: Colors.grey.shade800,
                      fontSize: isMobile ? 12 : 13,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            
            // Fechas
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calendar_today, color: Colors.grey.shade600, size: isMobile ? 14 : 16),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Solicitado: ${_formatDate(solicitud['FechaSolicitud'])}',
                        style: TextStyle(
                          fontSize: isMobile ? 11 : 12,
                          color: Colors.grey.shade600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (solicitud['FechaRespuesta'] != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.event_available, color: Colors.grey.shade600, size: isMobile ? 14 : 16),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Respondido: ${_formatDate(solicitud['FechaRespuesta'])}',
                          style: TextStyle(
                            fontSize: isMobile ? 11 : 12,
                            color: Colors.grey.shade600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            
            // Motivo de rechazo
            if (solicitud['MotivoRechazo'] != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isMobile ? 10 : 12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: Colors.red.shade700, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Motivo de rechazo:',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.red.shade900,
                              fontSize: isMobile ? 11 : 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            solicitud['MotivoRechazo'],
                            style: TextStyle(
                              color: Colors.red.shade800,
                              fontSize: isMobile ? 12 : 13,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            // Botones de acción
            if (estado == 'pendiente') ...[
              const SizedBox(height: 16),
              isMobile
                  ? Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: loading ? null : () => _rechazarSolicitud(solicitud),
                            icon: const Icon(Icons.cancel),
                            label: const Text('Rechazar'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: loading ? null : () => _aprobarSolicitud(solicitud),
                            icon: const Icon(Icons.check_circle),
                            label: const Text('Aprobar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: loading ? null : () => _rechazarSolicitud(solicitud),
                            icon: const Icon(Icons.cancel),
                            label: const Text('Rechazar'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: loading ? null : () => _aprobarSolicitud(solicitud),
                            icon: const Icon(Icons.check_circle),
                            label: const Text('Aprobar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 40 : 60),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox, size: isMobile ? 60 : 80, color: Colors.grey.shade400),
          const SizedBox(height: 20),
          Text(
            'No hay solicitudes',
            style: TextStyle(
              fontSize: isMobile ? 18 : 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No se encontraron solicitudes con los filtros seleccionados',
            style: TextStyle(
              fontSize: isMobile ? 12 : 14,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return '';
    try {
      final dateTime = DateTime.parse(date.toString());
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return date.toString();
    }
  }
}