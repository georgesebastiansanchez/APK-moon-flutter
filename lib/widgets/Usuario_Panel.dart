import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/modulo_service.dart';
import '../services/permiso_service.dart';
import '../widgets/navbar_admin.dart';

class UsuarioPanel extends StatefulWidget {
  const UsuarioPanel({super.key});

  @override
  State<UsuarioPanel> createState() => _UsuarioPanelState();
}

class _UsuarioPanelState extends State<UsuarioPanel> {
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> modulos = [];
  List<Map<String, dynamic>> permisos = [];
  
  Map<String, dynamic>? userData;
  String userName = 'Usuario';
  String userRole = 'user';

  final Map<String, String> rutasModulos = {
    'inventario': '/inventario',
    'reportes': '/reportes',
    'proveedores': '/proveedores',
    'compras': '/compras',
    'factura': '/factura',
    'ventas': '/facturas',
    'permisos': '/permisos',
    'usuarios': '/admin',
    'productos': '/inventario',
    'categorias': '/inventario',
  };

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _fetchModulosYPermisos();
  }

  Future<void> _loadUserData() async {
    final data = await AuthService.getUserData();
    final role = await AuthService.getUserRole();
    
    setState(() {
      userData = data;
      userRole = role ?? 'user';
      userName = data?['Nombre1']?.toString() ??
          data?['name']?.toString() ??
          data?['username']?.toString() ??
          data?['email']?.toString() ??
          'Usuario';
    });
  }

  String _getRutaModulo(Map<String, dynamic> modulo) {
    final nombreLower = modulo['NombreModulo']?.toString().toLowerCase();
    
    if (nombreLower != null && rutasModulos.containsKey(nombreLower)) {
      return rutasModulos[nombreLower]!;
    }
    
    if (modulo['Ruta'] != null && modulo['Ruta'].toString().isNotEmpty) {
      return modulo['Ruta'];
    }
    
    return '/modulo/${modulo['IdModulo']}';
  }

  Future<void> _fetchModulosYPermisos() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final results = await Future.wait([
        ModuloService.getAllModulos(),
        PermisoService.getMisPermisos(),
      ]);

      setState(() {
        modulos = results[0];
        permisos = results[1];
        loading = false;
      });

      debugPrint('✅ Módulos cargados: ${modulos.length}');
      debugPrint('✅ Permisos cargados: ${permisos.length}');
    } catch (e) {
      debugPrint('❌ Error al cargar módulos y permisos: $e');
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  List<Map<String, dynamic>> get modulosPermitidos {
    return modulos.where((modulo) {
      return permisos.any((p) =>
          p['IdModulo'] == modulo['IdModulo'] &&
          (p['TieneAcceso'] == true || p['TieneAcceso'] == 1));
    }).toList();
  }

  int _getCrossAxisCount(double width) {
    if (width < 600) return 1; // Móvil
    if (width < 900) return 2; // Tablet
    return 3; // Desktop
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: NavbarAdmin(
        userData: userData,
        userRole: userRole,
        activeSection: 'dashboard',
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeSection(isMobile),
              SizedBox(height: isMobile ? 20 : 24),
              if (error != null) _buildErrorAlert(),
              if (loading) _buildLoadingIndicator(),
              if (!loading) ...[
                _buildModulosPredeterminados(width),
                SizedBox(height: isMobile ? 32 : 40),
                if (modulosPermitidos.isNotEmpty) ...[
                  _buildModulosDisponiblesHeader(isMobile),
                  SizedBox(height: isMobile ? 16 : 20),
                  _buildModulosGrid(modulosPermitidos, width),
                ] else
                  _buildNoModulosMessage(isMobile),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(bool isMobile) {
    return Container(
      width: double.infinity,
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
          Text(
            'Bienvenido al Panel de Usuario',
            style: TextStyle(
              fontSize: isMobile ? 20 : 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: isMobile ? 8 : 12),
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: isMobile ? 14 : 16,
                color: Colors.white,
                height: 1.5,
              ),
              children: [
                const TextSpan(text: 'Hola '),
                TextSpan(
                  text: userName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const TextSpan(text: ', has iniciado sesión como '),
                const TextSpan(
                  text: 'Usuario',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const TextSpan(
                  text: '. Si necesitas más acceso, puedes solicitar permisos al administrador.',
                ),
              ],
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
          Icon(Icons.warning_amber_rounded, color: Colors.red.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '⚠️ Error',
                  style: TextStyle(
                    color: Colors.red.shade900,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  error!,
                  style: TextStyle(color: Colors.red.shade800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(
                strokeWidth: 4,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Cargando tus módulos...',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModulosPredeterminados(double width) {
    final isMobile = width < 600;
    final crossAxisCount = _getCrossAxisCount(width);

    final modulosPredeterminados = [
      {
        'id': 'cuenta',
        'icon': Icons.person,
        'title': 'Mi Cuenta',
        'description': 'Edita tu información personal.',
        'route': '/mi-cuenta',
        'color': Colors.blue,
      },
      {
        'id': 'permisos',
        'icon': Icons.lock_open,
        'title': 'Pedir Permiso',
        'description': 'Solicita acceso a nuevos módulos.',
        'route': '/mis-permisos',
        'color': Colors.orange,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Accesos Rápidos',
          style: TextStyle(
            fontSize: isMobile ? 18 : 22,
            fontWeight: FontWeight.bold,
            color: const Color.fromARGB(255, 255, 255, 255),
          ),
        ),
        SizedBox(height: isMobile ? 12 : 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: isMobile ? 12 : 16,
            mainAxisSpacing: isMobile ? 12 : 16,
            childAspectRatio: isMobile ? 1.3 : 1.3,
          ),
          itemCount: modulosPredeterminados.length,
          itemBuilder: (context, index) {
            final modulo = modulosPredeterminados[index];
            return _buildModuloCard(
              icon: modulo['icon'] as IconData,
              title: modulo['title'] as String,
              description: modulo['description'] as String,
              color: modulo['color'] as Color,
              onTap: () => Navigator.pushNamed(context, modulo['route'] as String),
              isMobile: isMobile,
            );
          },
        ),
      ],
    );
  }

  Widget _buildModulosDisponiblesHeader(bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 8 : 12,
        horizontal: isMobile ? 12 : 16,
      ),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.blue.shade700, width: 3),
        ),
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '📦 Módulos Disponibles',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade700,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${modulosPermitidos.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '📦 Módulos Disponibles',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade700,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${modulosPermitidos.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildModulosGrid(List<Map<String, dynamic>> modulos, double width) {
    final isMobile = width < 600;
    final crossAxisCount = _getCrossAxisCount(width);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: isMobile ? 12 : 16,
        mainAxisSpacing: isMobile ? 12 : 16,
        childAspectRatio: isMobile ? 1.3 : 1.3,
      ),
      itemCount: modulos.length,
      itemBuilder: (context, index) {
        final modulo = modulos[index];
        final rutaFinal = _getRutaModulo(modulo);

        return _buildModuloCard(
          icon: _getModuloIcon(modulo['NombreModulo']?.toString().toLowerCase()),
          title: modulo['NombreModulo'] ?? 'Módulo',
          description: modulo['Descripcion'] ?? '',
          color: _getModuloColor(index),
          onTap: () => Navigator.pushNamed(context, rutaFinal),
          isMobile: isMobile,
        );
      },
    );
  }

  Widget _buildModuloCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
    required bool isMobile,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(isMobile ? 12 : 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(isMobile ? 10 : 12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                  child: Icon(icon, color: color, size: isMobile ? 28 : 32),
              ),
              const Spacer(),
              Text(
                title,
                style: TextStyle(
                  fontSize: isMobile ? 14 : 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: isMobile ? 2 : 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: isMobile ? 11 : 12,
                  color: Colors.grey.shade600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoModulosMessage(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 24 : 40),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border.all(color: Colors.grey.shade300, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(Icons.lock_outline, size: isMobile ? 60 : 80, color: Colors.grey.shade400),
          SizedBox(height: isMobile ? 16 : 20),
          Text(
            'No tienes módulos adicionales disponibles',
            style: TextStyle(
              fontSize: isMobile ? 16 : 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: isMobile ? 8 : 12),
          Text(
            'Solicita permisos al administrador',
            style: TextStyle(fontSize: isMobile ? 13 : 14, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: isMobile ? 16 : 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/mis-permisos'),
              icon: const Icon(Icons.vpn_key),
              label: const Text('Solicitar Permisos'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 24 : 32,
                  vertical: isMobile ? 12 : 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getModuloIcon(String? nombreModulo) {
    switch (nombreModulo?.toLowerCase()) {
      case 'inventario': return Icons.inventory_2;
      case 'reportes': return Icons.bar_chart;
      case 'proveedores': return Icons.local_shipping;
      case 'compras': return Icons.shopping_cart;
      case 'factura':
      case 'ventas': return Icons.receipt_long;
      case 'permisos': return Icons.admin_panel_settings;
      case 'usuarios': return Icons.people;
      case 'productos': return Icons.category;
      case 'categorias': return Icons.label;
      default: return Icons.apps;
    }
  }

  Color _getModuloColor(int index) {
    final colors = [
      Colors.blue, Colors.green, Colors.purple, Colors.orange,
      Colors.teal, Colors.indigo, Colors.pink, Colors.cyan,
    ];
    return colors[index % colors.length];
  }
} 