import 'package:flutter/material.dart';

class CompraTable extends StatelessWidget {
  final List<Map<String, dynamic>> compras;
  final bool loading;
  final Function(Map<String, dynamic>) onEditar;
  final Function(int) onEliminar;

  const CompraTable({
    super.key,
    required this.compras,
    required this.loading,
    required this.onEditar,
    required this.onEliminar,
  });

  String _formatCurrency(dynamic value) {
    final amount = double.tryParse(value.toString()) ?? 0;
    return '\$${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  Color _getEstadoColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return Colors.orange;
      case 'recibida':
        return Colors.green;
      case 'cancelada':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(50),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    final isMobile = MediaQuery.of(context).size.width < 600;
    final totalCompras = compras.fold<double>(
      0,
      (sum, c) => sum + (double.tryParse(c['Total']?.toString() ?? '0') ?? 0),
    );

    return Card(
      elevation: 2,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              border: Border(
                bottom: BorderSide(color: Colors.grey.shade200),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.inventory_2, color: Colors.green),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Historial de Compras',
                            style: TextStyle(
                              fontSize: isMobile ? 16 : 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${compras.length} ${compras.length == 1 ? "compra registrada" : "compras registradas"}',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Total General',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatCurrency(totalCompras),
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: isMobile ? 18 : 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (compras.isEmpty)
            Padding(
              padding: EdgeInsets.all(isMobile ? 30 : 50),
              child: Column(
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: isMobile ? 50 : 60,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'No hay compras registradas',
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 16,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Registra la primera compra usando el formulario de arriba',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: isMobile ? 11 : 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else if (isMobile)
            _buildMobileList(context)
          else
            _buildDesktopTable(context),
        ],
      ),
    );
  }

  Widget _buildMobileList(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(12),
      itemCount: compras.length,
      itemBuilder: (context, index) {
        final compra = compras[index];
        final id = compra['IdCompras'] ?? compra['id'];
        final fecha = compra['FechaCompra']?.toString().split(' ')[0] ?? 'N/A';
        
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header con ID y fecha
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Compra #$id',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          fecha,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Proveedor
                _buildInfoRow(
                  Icons.local_shipping,
                  'Proveedor',
                  compra['NombreProveedor'] ?? 'Proveedor #${compra['IdProveedor']}',
                ),
                
                // Total
                _buildInfoRow(
                  Icons.attach_money,
                  'Total',
                  _formatCurrency(compra['Total']),
                  color: Colors.green,
                  bold: true,
                ),
                
                // Usuario
                _buildInfoRow(
                  Icons.badge,
                  'Usuario',
                  compra['NombreUsuario'] ?? compra['NumeroDocumentoUsuario'] ?? 'N/A',
                ),
                
                const SizedBox(height: 12),
                
                // Estado y botones
                Row(
                  children: [
                    Chip(
                      label: Text(
                        compra['Estado'] ?? 'Pendiente',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      backgroundColor: _getEstadoColor(compra['Estado'] ?? 'Pendiente'),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    const Spacer(),
                    OutlinedButton.icon(
                      onPressed: () => onEditar(compra),
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('Editar', style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        side: const BorderSide(color: Colors.green),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => onEliminar(id),
                      icon: const Icon(Icons.delete, size: 16),
                      label: const Text('Eliminar', style: TextStyle(fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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

  Widget _buildInfoRow(IconData icon, String label, String value, {Color? color, bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color ?? Colors.grey.shade600),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                color: color ?? Colors.grey.shade600,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopTable(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: MaterialStateProperty.all(Colors.grey.shade50),
        columns: const [
          DataColumn(label: Text('ID', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Fecha', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Proveedor', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Total', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Estado', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Usuario', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Acciones', style: TextStyle(fontWeight: FontWeight.bold))),
        ],
        rows: compras.map((compra) {
          final id = compra['IdCompras'] ?? compra['id'];
          final fecha = compra['FechaCompra']?.toString().split(' ')[0] ?? 'N/A';
          
          return DataRow(
            cells: [
              DataCell(
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '#$id',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
              DataCell(
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade600),
                    const SizedBox(width: 5),
                    Text(fecha),
                  ],
                ),
              ),
              DataCell(
                Text(
                  compra['NombreProveedor'] ?? 'Proveedor #${compra['IdProveedor']}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              DataCell(
                Text(
                  _formatCurrency(compra['Total']),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
              DataCell(
                Chip(
                  label: Text(
                    compra['Estado'] ?? 'Pendiente',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                  backgroundColor: _getEstadoColor(compra['Estado'] ?? 'Pendiente'),
                ),
              ),
              DataCell(
                Row(
                  children: [
                    Icon(Icons.badge, size: 14, color: Colors.grey.shade600),
                    const SizedBox(width: 5),
                    Text(
                      compra['NombreUsuario'] ?? compra['NumeroDocumentoUsuario'] ?? 'N/A',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      color: Colors.green,
                      onPressed: () => onEditar(compra),
                      tooltip: 'Editar',
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, size: 20),
                      color: Colors.red,
                      onPressed: () => onEliminar(id),
                      tooltip: 'Eliminar',
                    ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}