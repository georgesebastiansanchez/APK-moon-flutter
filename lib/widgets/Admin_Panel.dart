import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/navbar_admin.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  Map<String, dynamic>? userData;
  String userName = 'Administrador';
  String userRole = 'admin';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final data = await AuthService.getUserData();
    final role = await AuthService.getUserRole();
    
    setState(() {
      userData = data;
      userRole = role ?? 'admin';
      userName = data?['Nombre']?.toString() ??
          data?['name']?.toString() ??
          data?['Email']?.toString() ??
          data?['email']?.toString() ??
          'Administrador';
    });
  }

  // Función para obtener número de columnas según ancho
  int _getCrossAxisCount(double width) {
    if (width < 600) return 1; // Móvil
    if (width < 900) return 2; // Tablet
    if (width < 1200) return 3; // Desktop pequeño
    return 4; // Desktop grande
  }

  int _getModulosCrossAxisCount(double width) {
    if (width < 600) return 1; // Móvil: 1 columna
    if (width < 900) return 2; // Tablet: 2 columnas
    return 3; // Desktop: 3 columnas
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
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
              SizedBox(height: isMobile ? 20 : 32),
              _buildStatsCards(width),
              SizedBox(height: isMobile ? 20 : 32),
              _buildModulosSection(width),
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
          if (isMobile) ...[
            // Layout móvil: vertical
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.admin_panel_settings,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Panel de Administración',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Bienvenido, $userName',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ] else ...[
            // Layout desktop: horizontal
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Panel de Administración',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bienvenido, $userName',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'Has iniciado sesión como Administrador. Gestiona todos los módulos del sistema desde aquí.',
            style: TextStyle(
              fontSize: isMobile ? 13 : 15,
              color: Colors.white.withOpacity(0.95),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards(double width) {
    final stats = [
      {
        'icon': Icons.inventory_2,
        'title': 'Inventario',
        'value': 'Activo',
        'color': Colors.green,
      },
      {
        'icon': Icons.shopping_cart,
        'title': 'Compras',
        'value': 'Registradas',
        'color': Colors.blue,
      },
      {
        'icon': Icons.local_shipping,
        'title': 'Proveedores',
        'value': 'Gestionados',
        'color': Colors.orange,
      },
      {
        'icon': Icons.receipt_long,
        'title': 'Facturas',
        'value': 'Emitidas',
        'color': Colors.purple,
      },
    ];

    final crossAxisCount = _getCrossAxisCount(width);
    final isMobile = width < 600;

    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: isMobile ? 12 : 16,
            mainAxisSpacing: isMobile ? 12 : 16,
            childAspectRatio: isMobile ? 2.5 : 1.5,
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) {
            final stat = stats[index];
            return _buildStatCard(
              icon: stat['icon'] as IconData,
              title: stat['title'] as String,
              value: stat['value'] as String,
              color: stat['color'] as Color,
              isMobile: isMobile,
            );
          },
        );
      },
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required bool isMobile,
  }) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: isMobile
          ? Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      Text(
                        value,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
    );
  }

  Widget _buildModulosSection(double width) {
    final isMobile = width < 600;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? 8 : 12,
            horizontal: isMobile ? 12 : 16,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.blue.shade700,
                width: 3,
              ),
            ),
          ),
          child: isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🎯 Módulos del Sistema',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade700,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        '6 módulos',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '🎯 Módulos del Sistema',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade700,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        '6 módulos',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        SizedBox(height: isMobile ? 16 : 20),
        _buildModulosGrid(width),
      ],
    );
  }

  Widget _buildModulosGrid(double width) {
    final modulos = [
      {
        'icon': Icons.inventory_2,
        'title': 'Inventario',
        'description': 'Gestiona entradas, salidas y el control de stock.',
        'route': '/inventario',
        'color': Colors.green,
      },
      {
        'icon': Icons.bar_chart,
        'title': 'Reportes',
        'description': 'Genera reportes detallados del sistema.',
        'route': '/reportes',
        'color': Colors.blue,
      },
      {
        'icon': Icons.local_shipping,
        'title': 'Proveedores',
        'description': 'Administra proveedores y sus compras.',
        'route': '/proveedores',
        'color': Colors.orange,
      },
      {
        'icon': Icons.shopping_cart,
        'title': 'Compras',
        'description': 'Registra, consulta y gestiona las compras realizadas.',
        'route': '/compras',
        'color': Colors.purple,
      },
      {
        'icon': Icons.receipt_long,
        'title': 'Facturas',
        'description': 'Genera, consulta y administra las facturas del sistema.',
        'route': '/factura',
        'color': Colors.teal,
      },
      {
        'icon': Icons.admin_panel_settings,
        'title': 'Cuenta y Permisos',
        'description': 'Edita tu información personal y gestiona permisos.',
        'route': '/permisos',
        'color': Colors.indigo,
      },
    ];

    final crossAxisCount = _getModulosCrossAxisCount(width);
    final isMobile = width < 600;

    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: isMobile ? 12 : 20,
            mainAxisSpacing: isMobile ? 12 : 20,
            childAspectRatio: isMobile ? 1.3 : 1.1,
          ),
          itemCount: modulos.length,
          itemBuilder: (context, index) {
            final modulo = modulos[index];
            return _buildModuloCard(
              icon: modulo['icon'] as IconData,
              title: modulo['title'] as String,
              description: modulo['description'] as String,
              color: modulo['color'] as Color,
              route: modulo['route'] as String,
              isMobile: isMobile,
            );
          },
        );
      },
    );
  }

  Widget _buildModuloCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required String route,
    required bool isMobile,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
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
                padding: EdgeInsets.all(isMobile ? 10 : 14),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: isMobile ? 28 : 36,
                ),
              ),
              const Spacer(),
              Text(
                title,
                style: TextStyle(
                  fontSize: isMobile ? 16 : 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: isMobile ? 4 : 6),
              Text(
                description,
                style: TextStyle(
                  fontSize: isMobile ? 12 : 13,
                  color: Colors.grey.shade600,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: isMobile ? 8 : 12),
              Row(
                children: [
                  Text(
                    'Acceder',
                    style: TextStyle(
                      fontSize: isMobile ? 12 : 13,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward,
                    size: isMobile ? 14 : 16,
                    color: color,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}