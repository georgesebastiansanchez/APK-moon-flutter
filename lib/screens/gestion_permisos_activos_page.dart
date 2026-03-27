import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/modulo_service.dart';
import '../services/permiso_service.dart';
import '../widgets/navbar_admin.dart';

class GestionPermisosActivosPage extends StatefulWidget {
  const GestionPermisosActivosPage({super.key});

  @override
  State<GestionPermisosActivosPage> createState() => _GestionPermisosActivosPageState();
}

class _GestionPermisosActivosPageState extends State<GestionPermisosActivosPage> {
  bool loading = false;
  String? error;
  List<Map<String, dynamic>> permisos = [];
  List<Map<String, dynamic>> modulos = [];
  
  Map<String, dynamic>? userData;
  String userRole = 'user';
  
  String filtroModulo = 'todos';
  String searchQuery = '';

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
        PermisoService.getAllPermisos(),
        ModuloService.getAllModulos(),
      ]);

      setState(() {
        permisos = results[0];
        modulos = results[1];
        loading = false;
      });

      debugPrint('✅ Permisos activos: ${permisos.length}');
      debugPrint('✅ Módulos: ${modulos.length}');
    } catch (e) {
      debugPrint('❌ Error cargando datos: $e');
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  List<Map<String, dynamic>> get permisosFiltrados {
    var filtered = permisos.where((p) => p['TieneAcceso'] == true || p['TieneAcceso'] == 1).toList();
    
    if (filtroModulo != 'todos') {
      final idModulo = int.tryParse(filtroModulo);
      if (idModulo != null) {
        filtered = filtered.where((p) => p['IdModulo'] == idModulo).toList();
      }
    }
    
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((p) {
        final email = (p['EmailUsuario'] ?? p['Email'] ?? '').toString().toLowerCase();
        final nombre = (p['NombreUsuario'] ?? p['Nombre'] ?? '').toString().toLowerCase();
        final documento = (p['NumeroDocumento'] ?? '').toString().toLowerCase();
        final query = searchQuery.toLowerCase();
        
        return email.contains(query) || nombre.contains(query) || documento.contains(query);
      }).toList();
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

  String _getNombreUsuario(Map<String, dynamic> permiso) {
    return permiso['NombreUsuario'] ?? 
           permiso['Nombre'] ?? 
           permiso['EmailUsuario'] ??
           permiso['Email'] ?? 
           'Usuario ${permiso['NumeroDocumento'] ?? 'desconocido'}';
  }

  String _getEmailUsuario(Map<String, dynamic> permiso) {
    return permiso['EmailUsuario'] ?? 
           permiso['Email'] ?? 
           '';
  }

  Future<void> _revocarPermiso(Map<String, dynamic> permiso) async {
    final confirmar = await _mostrarDialogoConfirmacion(
      'Revocar Permiso',
      '¿Estás seguro de que deseas revocar el acceso de ${_getNombreUsuario(permiso)} al módulo ${_getNombreModulo(permiso['IdModulo'])}?\n\nEl usuario dejará de tener acceso inmediatamente.',
      Colors.red,
      Icons.block,
    );

    if (confirmar != true) return;

    setState(() => loading = true);

    try {
      await PermisoService.revocarPermiso(
        permiso['NumeroDocumento'].toString(),
        permiso['IdModulo'],
      );
      
      await _fetchData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permiso revocado exitosamente'),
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

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: NavbarAdmin(
        userData: userData,
        userRole: userRole,
        activeSection: 'permisos_activos',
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
              _buildFiltrosYBusqueda(isMobile),
              const SizedBox(height: 24),
              if (loading && permisos.isEmpty)
                _buildLoadingIndicator()
              else
                _buildPermisosList(isMobile),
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
                  Icons.verified_user,
                  color: Colors.white,
                  size: isMobile ? 24 : 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Permisos Activos',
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
            'Gestiona los permisos de acceso activos de los usuarios a los módulos del sistema',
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

  Widget _buildEstadisticas(bool isMobile) {
    final totalPermisos = permisos.where((p) => p['TieneAcceso'] == true || p['TieneAcceso'] == 1).length;
    
    final usuariosUnicos = permisos
        .where((p) => p['TieneAcceso'] == true || p['TieneAcceso'] == 1)
        .map((p) => p['NumeroDocumento'])
        .toSet()
        .length;
    
    final modulosActivos = permisos
        .where((p) => p['TieneAcceso'] == true || p['TieneAcceso'] == 1)
        .map((p) => p['IdModulo'])
        .toSet()
        .length;

    if (isMobile) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildEstadisticaCard('Total Permisos', totalPermisos.toString(), Icons.security, Colors.blue, isMobile)),
              const SizedBox(width: 12),
              Expanded(child: _buildEstadisticaCard('Usuarios', usuariosUnicos.toString(), Icons.people, Colors.green, isMobile)),
            ],
          ),
          const SizedBox(height: 12),
          _buildEstadisticaCard('Módulos Activos', modulosActivos.toString(), Icons.apps, Colors.purple, isMobile),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: _buildEstadisticaCard('Total Permisos', totalPermisos.toString(), Icons.security, Colors.blue, isMobile)),
        const SizedBox(width: 16),
        Expanded(child: _buildEstadisticaCard('Usuarios', usuariosUnicos.toString(), Icons.people, Colors.green, isMobile)),
        const SizedBox(width: 16),
        Expanded(child: _buildEstadisticaCard('Módulos Activos', modulosActivos.toString(), Icons.apps, Colors.purple, isMobile)),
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

  Widget _buildFiltrosYBusqueda(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: 'Buscar por nombre, email o documento...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: isMobile ? 10 : 12,
              ),
            ),
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Filtrar por módulo:',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
              fontSize: isMobile ? 12 : 14,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFiltroChip('Todos', 'todos', Colors.blue, isMobile),
                const SizedBox(width: 8),
                ...modulos.map((modulo) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _buildFiltroChip(
                    modulo['NombreModulo'] ?? 'Desconocido',
                    modulo['IdModulo'].toString(),
                    Colors.purple,
                    isMobile,
                  ),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltroChip(String label, String value, Color color, bool isMobile) {
    final isSelected = filtroModulo == value;
    
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(fontSize: isMobile ? 12 : 14),
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          filtroModulo = value;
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

  Widget _buildPermisosList(bool isMobile) {
    final permisosMostrar = permisosFiltrados;

    if (permisosMostrar.isEmpty) {
      return _buildEmptyState(isMobile);
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: permisosMostrar.length,
      itemBuilder: (context, index) {
        final permiso = permisosMostrar[index];
        return _buildPermisoCard(permiso, isMobile);
      },
    );
  }

  Widget _buildPermisoCard(Map<String, dynamic> permiso, bool isMobile) {
    return Card(
      margin: EdgeInsets.only(bottom: isMobile ? 12 : 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Colors.green.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 14 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.check_circle,
                    color: Colors.green.shade700,
                    size: isMobile ? 18 : 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getNombreUsuario(permiso),
                        style: TextStyle(
                          fontSize: isMobile ? 14 : 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (_getEmailUsuario(permiso).isNotEmpty)
                        Text(
                          _getEmailUsuario(permiso),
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
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified, color: Colors.white, size: isMobile ? 14 : 16),
                      const SizedBox(width: 6),
                      Text(
                        'ACTIVO',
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
                          text: _getNombreModulo(permiso['IdModulo']),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.badge, color: Colors.grey.shade600, size: isMobile ? 14 : 16),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Doc: ${permiso['NumeroDocumento'] ?? 'N/A'}',
                        style: TextStyle(
                          fontSize: isMobile ? 11 : 12,
                          color: Colors.grey.shade600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.person, color: Colors.grey.shade600, size: isMobile ? 14 : 16),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Por: ${permiso['AsignadoPor'] ?? 'Sistema'}',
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
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: loading ? null : () => _revocarPermiso(permiso),
                icon: const Icon(Icons.block),
                label: const Text('Revocar Permiso'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: EdgeInsets.symmetric(vertical: isMobile ? 10 : 12),
                ),
              ),
            ),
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
          Icon(Icons.shield_outlined, size: isMobile ? 60 : 80, color: Colors.grey.shade400),
          const SizedBox(height: 20),
          Text(
            'No hay permisos activos',
            style: TextStyle(
              fontSize: isMobile ? 18 : 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No se encontraron permisos con los filtros seleccionados',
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
}