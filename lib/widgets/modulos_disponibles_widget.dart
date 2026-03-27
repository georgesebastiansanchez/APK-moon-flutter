import 'package:flutter/material.dart';

class ModulosDisponiblesWidget extends StatelessWidget {
  final List<Map<String, dynamic>> modulos;
  final bool Function(int) tieneAcceso;
  final bool Function(int) tieneSolicitudPendiente;
  final Function(Map<String, dynamic>) onSolicitarPermiso;

  const ModulosDisponiblesWidget({
    super.key,
    required this.modulos,
    required this.tieneAcceso,
    required this.tieneSolicitudPendiente,
    required this.onSolicitarPermiso,
  });

  IconData _getModuloIcon(String? nombreModulo) {
    switch (nombreModulo?.toLowerCase()) {
      case 'inventario':
        return Icons.inventory_2;
      case 'reportes':
        return Icons.bar_chart;
      case 'proveedores':
        return Icons.local_shipping;
      case 'compras':
        return Icons.shopping_cart;
      case 'factura':
      case 'ventas':
        return Icons.receipt_long;
      default:
        return Icons.apps;
    }
  }

  Color _getModuloColor(String? nombreModulo) {
    switch (nombreModulo?.toLowerCase()) {
      case 'inventario':
        return Colors.purple;
      case 'reportes':
        return Colors.blue;
      case 'proveedores':
        return Colors.orange;
      case 'compras':
        return Colors.teal;
      case 'factura':
      case 'ventas':
        return Colors.green;
      default:
        return Colors.indigo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final isTablet = MediaQuery.of(context).size.width < 900;
    
    final modulosSinAcceso = modulos.where((m) {
      return !tieneAcceso(m['IdModulo']) && !tieneSolicitudPendiente(m['IdModulo']);
    }).toList();

    if (modulosSinAcceso.isEmpty) {
      return _buildEmptyState(isMobile);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            vertical: 12,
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.apps,
                      color: Colors.blue.shade700,
                      size: isMobile ? 20 : 24,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Módulos Disponibles',
                        style: TextStyle(
                          fontSize: isMobile ? 18 : 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'Toca para solicitar',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: isMobile ? 11 : 13,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isMobile ? 1 : isTablet ? 2 : 3,
            crossAxisSpacing: isMobile ? 12 : 16,
            mainAxisSpacing: isMobile ? 12 : 16,
            childAspectRatio: isMobile ? 4.5 : 2.2,
          ),
          itemCount: modulosSinAcceso.length,
          itemBuilder: (context, index) {
            final modulo = modulosSinAcceso[index];
            return _buildModuloCard(modulo, isMobile);
          },
        ),
      ],
    );
  }

  Widget _buildModuloCard(Map<String, dynamic> modulo, bool isMobile) {
    final color = _getModuloColor(modulo['NombreModulo']?.toString().toLowerCase());
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Colors.grey.shade300,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: () => onSolicitarPermiso(modulo),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.all(isMobile ? 12 : 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _getModuloIcon(modulo['NombreModulo']?.toString().toLowerCase()),
                  color: color,
                  size: isMobile ? 22 : 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      modulo['NombreModulo'] ?? 'Módulo',
                      style: TextStyle(
                        fontSize: isMobile ? 14 : 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (modulo['Descripcion'] != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        modulo['Descripcion'],
                        style: TextStyle(
                          fontSize: isMobile ? 11 : 12,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.add_circle_outline,
                size: isMobile ? 20 : 22,
                color: color,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 30 : 40),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: isMobile ? 50 : 60,
            color: Colors.green.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            '¡Excelente!',
            style: TextStyle(
              fontSize: isMobile ? 16 : 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Ya tienes acceso a todos los módulos disponibles o has solicitado los que necesitas',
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