import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class NavbarAdmin extends StatelessWidget implements PreferredSizeWidget {
  final Map<String, dynamic>? userData;
  final String userRole;
  final String activeSection;

  const NavbarAdmin({
    super.key,
    this.userData,
    required this.userRole,
    this.activeSection = '',
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  bool get isAdmin => userRole.toLowerCase() == 'admin';

  String get userName {
    if (userData == null) return 'Usuario';
    return userData!['Nombre'] ??
        userData!['name'] ??
        userData!['Email'] ??
        userData!['email'] ??
        'Usuario';
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AuthService.logout();
      if (context.mounted) {
        Navigator.pushReplacementNamed(context, '/');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 900;

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          // Logo/Avatar
          Container(
            width: isMobile ? 35 : 40,
            height: isMobile ? 35 : 40,
            decoration: BoxDecoration(
              color: isAdmin ? Colors.blue : Colors.green,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                isAdmin ? 'A' : 'U',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: isMobile ? 16 : 18,
                ),
              ),
            ),
          ),
          if (!isMobile) ...[
            const SizedBox(width: 12),
            Text(
              isAdmin ? 'Panel Administrador' : 'Panel Usuario',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: isTablet ? 16 : 18,
              ),
            ),
          ],
        ],
      ),
      actions: [
        // Menú de navegación
        PopupMenuButton<String>(
          icon: const Icon(Icons.menu, color: Colors.black87),
          tooltip: 'Menú',
          onSelected: (value) {
            if (value == 'logout') {
              _handleLogout(context);
            } else {
              Navigator.pushReplacementNamed(context, value);
            }
          },
          itemBuilder: (context) => [
            // Header del menú con info del usuario
            PopupMenuItem(
              enabled: false,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isAdmin ? Icons.shield : Icons.person,
                          color: isAdmin ? Colors.blue : Colors.green,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                userName,
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                isAdmin ? 'Administrador' : 'Usuario',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Divider(color: Colors.grey.shade300, height: 1),
                  ],
                ),
              ),
            ),
            
            // Opciones de navegación
            PopupMenuItem(
              value: isAdmin ? '/admin' : '/usuario',
              child: Row(
                children: [
                  Icon(
                    Icons.dashboard,
                    size: 20,
                    color: activeSection == 'dashboard'
                        ? Colors.blue
                        : Colors.grey.shade700,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Dashboard',
                    style: TextStyle(
                      fontWeight: activeSection == 'dashboard'
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: activeSection == 'dashboard'
                          ? Colors.blue
                          : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuItem(
              value: '/inventario',
              child: Row(
                children: [
                  Icon(
                    Icons.inventory,
                    size: 20,
                    color: activeSection == 'inventario'
                        ? Colors.blue
                        : Colors.grey.shade700,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Inventario',
                    style: TextStyle(
                      fontWeight: activeSection == 'inventario'
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: activeSection == 'inventario'
                          ? Colors.blue
                          : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            if (isAdmin)
              PopupMenuItem(
                value: '/reportes',
                child: Row(
                  children: [
                    Icon(
                      Icons.bar_chart,
                      size: 20,
                      color: activeSection == 'reportes'
                          ? Colors.blue
                          : Colors.grey.shade700,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Reportes',
                      style: TextStyle(
                        fontWeight: activeSection == 'reportes'
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: activeSection == 'reportes'
                            ? Colors.blue
                            : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            if (isAdmin)
              PopupMenuItem(
                value: '/proveedores',
                child: Row(
                  children: [
                    Icon(
                      Icons.local_shipping,
                      size: 20,
                      color: activeSection == 'proveedores'
                          ? Colors.blue
                          : Colors.grey.shade700,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Proveedores',
                      style: TextStyle(
                        fontWeight: activeSection == 'proveedores'
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: activeSection == 'proveedores'
                            ? Colors.blue
                            : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            PopupMenuItem(
              value: '/compras',
              child: Row(
                children: [
                  Icon(
                    Icons.shopping_cart,
                    size: 20,
                    color: activeSection == 'compras'
                        ? Colors.blue
                        : Colors.grey.shade700,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Compras',
                    style: TextStyle(
                      fontWeight: activeSection == 'compras'
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: activeSection == 'compras'
                          ? Colors.blue
                          : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuItem(
              value: '/factura',
              child: Row(
                children: [
                  Icon(
                    Icons.receipt,
                    size: 20,
                    color: activeSection == 'factura'
                        ? Colors.blue
                        : Colors.grey.shade700,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Facturas',
                    style: TextStyle(
                      fontWeight: activeSection == 'factura'
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: activeSection == 'factura'
                          ? Colors.blue
                          : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            if (isAdmin)
              PopupMenuItem(
                value: '/permisos',
                child: Row(
                  children: [
                    Icon(
                      Icons.person_add,
                      size: 20,
                      color: activeSection == 'permisos'
                          ? Colors.blue
                          : Colors.grey.shade700,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Cuenta y Permisos',
                      style: TextStyle(
                        fontWeight: activeSection == 'permisos'
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: activeSection == 'permisos'
                            ? Colors.blue
                            : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            const PopupMenuDivider(),
            const PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout, size: 20, color: Colors.red),
                  SizedBox(width: 10),
                  Text(
                    'Cerrar Sesión',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        // Información del usuario (solo en desktop)
        if (!isMobile && !isTablet) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              children: [
                Icon(
                  isAdmin ? Icons.shield : Icons.person,
                  color: Colors.grey.shade600,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      userName,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      isAdmin ? 'Administrador' : 'Usuario',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Botón de cerrar sesión (solo en desktop)
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            tooltip: 'Cerrar Sesión',
            onPressed: () => _handleLogout(context),
          ),
        ],
        
        SizedBox(width: isMobile ? 5 : 10),
      ],
    );
  }
}