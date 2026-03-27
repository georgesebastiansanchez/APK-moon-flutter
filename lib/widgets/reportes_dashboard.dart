import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReportesDashboard extends StatelessWidget {
  final Map<String, dynamic> dashboardData;

  const ReportesDashboard({
    super.key,
    required this.dashboardData,
  });

  String _formatCurrency(dynamic value) {
    try {
      double amount = 0.0;

      if (value == null) {
        amount = 0.0;
      } else if (value is double) {
        amount = value;
      } else if (value is int) {
        amount = value.toDouble();
      } else if (value is String) {
        amount = double.tryParse(value) ?? 0.0;
      } else {
        amount = 0.0;
      }

      if (amount.isNaN || amount.isInfinite) {
        amount = 0.0;
      }

      final formatter = NumberFormat.currency(
        locale: 'es_CO',
        symbol: '\$',
        decimalDigits: 0,
      );

      return formatter.format(amount);
    } catch (e) {
      debugPrint('Error formateando moneda: $e, valor: $value');
      return '\$0';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final isTablet = MediaQuery.of(context).size.width < 900;

    return Column(
      children: [
        _buildStatCards(context, isMobile, isTablet),
        const SizedBox(height: 20),
        _buildInventoryStats(context, isMobile),
        const SizedBox(height: 20),
        _buildProductosPopulares(context, isMobile),
        const SizedBox(height: 20),
        _buildVentasPorDia(context, isMobile),
      ],
    );
  }

  Widget _buildStatCards(BuildContext context, bool isMobile, bool isTablet) {
    final ventas = dashboardData['ventas'] ?? {};
    final inventario = dashboardData['inventario'] ?? {};

    final cards = [
      _StatCardData(
        title: 'Total Ventas',
        value: '${ventas['total_ventas'] ?? 0}',
        icon: Icons.shopping_cart,
        color: Colors.blue,
        subtitle: 'Ventas completadas',
      ),
      _StatCardData(
        title: 'Ingresos Totales',
        value: _formatCurrency(ventas['ingresos_totales'] ?? 0),
        icon: Icons.attach_money,
        color: Colors.green,
        subtitle: 'Período seleccionado',
      ),
      _StatCardData(
        title: 'Ticket Promedio',
        value: _formatCurrency(ventas['ticket_promedio'] ?? 0),
        icon: Icons.trending_up,
        color: Colors.cyan,
        subtitle: 'Promedio por venta',
      ),
      _StatCardData(
        title: 'Productos Activos',
        value: '${inventario['total_productos'] ?? 0}',
        icon: Icons.inventory,
        color: Colors.orange,
        subtitle: '${inventario['sin_stock'] ?? 0} sin stock',
      ),
    ];

    if (isMobile) {
      // Vista móvil: 1 columna
      return Column(
        children: cards
            .map((data) => Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: _buildStatCard(data),
                ))
            .toList(),
      );
    } else if (isTablet) {
      // Vista tablet: 2 columnas
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildStatCard(cards[0])),
              const SizedBox(width: 15),
              Expanded(child: _buildStatCard(cards[1])),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(child: _buildStatCard(cards[2])),
              const SizedBox(width: 15),
              Expanded(child: _buildStatCard(cards[3])),
            ],
          ),
        ],
      );
    } else {
      // Vista desktop: 4 columnas
      return Row(
        children: cards
            .map((data) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 15),
                    child: _buildStatCard(data),
                  ),
                ))
            .toList(),
      );
    }
  }

  Widget _buildStatCard(_StatCardData data) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: data.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(data.icon, color: data.color, size: 28),
            ),
            const SizedBox(height: 15),
            Text(
              data.title,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            const SizedBox(height: 5),
            Text(
              data.value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              data.subtitle,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryStats(BuildContext context, bool isMobile) {
    final inventario = dashboardData['inventario'] ?? {};

    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 15 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.inventory_2, color: Colors.blue),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Estadísticas de Inventario',
                    style: TextStyle(
                      fontSize: isMobile ? 16 : 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 30),
            if (isMobile) ...[
              // Vista móvil: columnas apiladas
              _buildInventoryStat(
                '${inventario['total_productos'] ?? 0}',
                'Total Productos',
                Colors.blue,
              ),
              const SizedBox(height: 20),
              _buildInventoryStat(
                '${inventario['sin_stock'] ?? 0}',
                'Sin Stock (Urgente)',
                Colors.red,
              ),
              const SizedBox(height: 20),
              _buildInventoryStat(
                '${inventario['stock_bajo'] ?? 0}',
                'Stock Bajo (≤ 5)',
                Colors.orange,
              ),
            ] else ...[
              // Vista desktop/tablet: fila horizontal
              Row(
                children: [
                  Expanded(
                    child: _buildInventoryStat(
                      '${inventario['total_productos'] ?? 0}',
                      'Total Productos',
                      Colors.blue,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 60,
                    color: Colors.grey.shade300,
                  ),
                  Expanded(
                    child: _buildInventoryStat(
                      '${inventario['sin_stock'] ?? 0}',
                      'Sin Stock (Urgente)',
                      Colors.red,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 60,
                    color: Colors.grey.shade300,
                  ),
                  Expanded(
                    child: _buildInventoryStat(
                      '${inventario['stock_bajo'] ?? 0}',
                      'Stock Bajo (≤ 5)',
                      Colors.orange,
                    ),
                  ),
                ],
              ),
            ],
            const Divider(height: 30),
            Center(
              child: Column(
                children: [
                  Text(
                    'Valor Total de Inventario: ${_formatCurrency(inventario['valor_inventario'] ?? 0)}',
                    style: TextStyle(
                      fontSize: isMobile ? 16 : 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Valor del inventario actual (basado en precio base)',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: isMobile ? 11 : 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryStat(String value, String label, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildProductosPopulares(BuildContext context, bool isMobile) {
    final productos = dashboardData['productos_populares'] as List? ?? [];

    return Card(
      elevation: 2,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(isMobile ? 15 : 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.trending_up, color: Colors.purple),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Productos Más Vendidos',
                        style: TextStyle(
                          fontSize: isMobile ? 16 : 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Top 5 productos del período',
                        style: TextStyle(
                          fontSize: isMobile ? 11 : 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          productos.isEmpty
              ? Padding(
                  padding: EdgeInsets.all(isMobile ? 30 : 40),
                  child: Column(
                    children: [
                      Icon(
                        Icons.inbox,
                        size: isMobile ? 50 : 60,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 10),
                      const Text('No hay datos disponibles'),
                    ],
                  ),
                )
              : isMobile
                  ? _buildProductosListMobile(productos)
                  : _buildProductosTable(productos),
        ],
      ),
    );
  }

  Widget _buildProductosListMobile(List productos) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(12),
      itemCount: productos.length > 5 ? 5 : productos.length,
      itemBuilder: (context, index) {
        final item = productos[index];
        final producto = item['producto'] ?? {};

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto['Nombre'] ?? 'N/A',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatCurrency(producto['PrecioBase'] ?? 0),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    Chip(
                      label: Text('Stock: ${producto['Stock'] ?? 0}'),
                      backgroundColor: (producto['Stock'] ?? 0) == 0
                          ? Colors.red
                          : (producto['Stock'] ?? 0) <= 5
                              ? Colors.orange
                              : Colors.green,
                      labelStyle: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                      padding: EdgeInsets.zero,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shopping_bag, size: 14, color: Colors.blue),
                        const SizedBox(width: 4),
                        Text(
                          'Vendido: ${item['total_vendido'] ?? 0}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                    Text(
                      _formatCurrency(item['ingresos_totales'] ?? 0),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProductosTable(List productos) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Producto')),
          DataColumn(label: Text('Detalles')),
          DataColumn(label: Text('Stock')),
          DataColumn(label: Text('Vendido')),
          DataColumn(label: Text('Ingresos')),
        ],
        rows: productos.take(5).map((item) {
          final producto = item['producto'] ?? {};
          return DataRow(
            cells: [
              DataCell(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      producto['Nombre'] ?? 'N/A',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _formatCurrency(producto['PrecioBase'] ?? 0),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(
                Wrap(
                  spacing: 5,
                  children: [
                    if (producto['Marca'] != null)
                      Chip(
                        label: Text(producto['Marca']),
                        labelStyle: const TextStyle(fontSize: 10),
                      ),
                    if (producto['Talla'] != null)
                      Chip(
                        label: Text(producto['Talla']),
                        labelStyle: const TextStyle(fontSize: 10),
                      ),
                  ],
                ),
              ),
              DataCell(
                Chip(
                  label: Text('${producto['Stock'] ?? 0}'),
                  backgroundColor: (producto['Stock'] ?? 0) == 0
                      ? Colors.red
                      : (producto['Stock'] ?? 0) <= 5
                          ? Colors.orange
                          : Colors.green,
                  labelStyle: const TextStyle(color: Colors.white),
                ),
              ),
              DataCell(
                Chip(
                  label: Text('${item['total_vendido'] ?? 0}'),
                  backgroundColor: Colors.blue,
                  labelStyle: const TextStyle(color: Colors.white),
                ),
              ),
              DataCell(
                Text(
                  _formatCurrency(item['ingresos_totales'] ?? 0),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildVentasPorDia(BuildContext context, bool isMobile) {
    final ventas = dashboardData['ventas_por_dia'] as List? ?? [];

    return Card(
      elevation: 2,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(isMobile ? 15 : 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.bar_chart, color: Colors.green),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ventas Últimos Días',
                        style: TextStyle(
                          fontSize: isMobile ? 16 : 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Resumen de ventas diarias',
                        style: TextStyle(
                          fontSize: isMobile ? 11 : 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ventas.isEmpty
              ? Padding(
                  padding: EdgeInsets.all(isMobile ? 30 : 40),
                  child: Column(
                    children: [
                      Icon(
                        Icons.shopping_cart_outlined,
                        size: isMobile ? 50 : 60,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 10),
                      const Text('No hay ventas registradas'),
                    ],
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: ventas.length,
                  itemBuilder: (context, index) {
                    final venta = ventas[index];
                    return ListTile(
                      leading: const Icon(
                        Icons.calendar_today,
                        color: Colors.grey,
                      ),
                      title: Text(
                        DateFormat('dd MMM yyyy', 'es_CO')
                            .format(DateTime.parse(venta['fecha'])),
                        style: TextStyle(
                          fontSize: isMobile ? 13 : 14,
                        ),
                      ),
                      subtitle: Text(
                        '${venta['cantidad']} ventas',
                        style: TextStyle(
                          fontSize: isMobile ? 11 : 12,
                        ),
                      ),
                      trailing: Text(
                        _formatCurrency(venta['total'] ?? 0),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                          fontSize: isMobile ? 14 : 16,
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }
}

class _StatCardData {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String subtitle;

  _StatCardData({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.subtitle,
  });
}