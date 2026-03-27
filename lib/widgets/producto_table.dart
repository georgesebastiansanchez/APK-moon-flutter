import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ProductoTable extends StatelessWidget {
  final List<Map<String, dynamic>> productos;
  final bool loading;
  final Function(Map<String, dynamic>) onEditar;
  final Function(int, String) onEliminar;

  const ProductoTable({
    super.key,
    required this.productos,
    required this.loading,
    required this.onEditar,
    required this.onEliminar,
  });

  String _formatPrice(dynamic price) {
    try {
      if (price == null) return '\$0';
      
      num numPrice;
      if (price is num) {
        numPrice = price;
      } else if (price is String) {
        numPrice = num.tryParse(price) ?? 0;
      } else {
        numPrice = 0;
      }
      
      final formatter = NumberFormat.currency(
        locale: 'es_CO',
        symbol: '\$',
        decimalDigits: 0,
      );
      return formatter.format(numPrice);
    } catch (e) {
      debugPrint('Error formateando precio: $e');
      return '\$0';
    }
  }

  String _getNombreCategoria(int idCategoria) {
    const categorias = {
      1: 'Jeans Hombre',
      2: 'Blusas',
      3: 'Camisas',
      4: 'Jeans Mujer',
      5: 'Camisetas',
    };
    return categorias[idCategoria] ?? 'Sin categoría';
  }

  Color _getStockColor(int stock) {
    if (stock == 0) return Colors.red;
    if (stock <= 10) return Colors.orange;
    return Colors.green;
  }

  String _getStockText(int stock) {
    if (stock == 0) return 'Sin stock';
    if (stock <= 10) return 'Stock bajo';
    return 'En stock';
  }

  bool _isActivo(dynamic activo) {
    if (activo == null) return false;
    if (activo is bool) return activo;
    if (activo is int) return activo == 1;
    if (activo is String) return activo == '1' || activo.toLowerCase() == 'true';
    return false;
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
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.inventory, color: Colors.blue),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lista de Productos',
                        style: TextStyle(
                          fontSize: isMobile ? 16 : 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${productos.length} ${productos.length == 1 ? "producto registrado" : "productos registrados"}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Total: ${productos.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (productos.isEmpty)
            Padding(
              padding: EdgeInsets.all(isMobile ? 30 : 50),
              child: Column(
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: isMobile ? 50 : 60,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'No hay productos registrados',
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 16,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Agrega el primer producto usando el formulario de arriba',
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
      itemCount: productos.length,
      itemBuilder: (context, index) {
        final producto = productos[index];
        final stockValue = producto['Stock'];
        final stock = stockValue is int 
            ? stockValue 
            : (int.tryParse(stockValue?.toString() ?? '0') ?? 0);
        final id = producto['IdProducto'] ?? producto['id'];
        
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
                // Header con nombre e ID
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        producto['Nombre'] ?? 'N/A',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'ID: $id',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                
                // Categoría
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange.withOpacity(0.3)),
                  ),
                  child: Text(
                    _getNombreCategoria(producto['IdCategoria'] ?? 1),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Atributos (Marca, Color, Talla)
                if (producto['Marca']?.toString().isNotEmpty == true ||
                    producto['Color']?.toString().isNotEmpty == true ||
                    producto['Talla']?.toString().isNotEmpty == true)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (producto['Marca']?.toString().isNotEmpty == true)
                          _buildChip(Icons.loyalty, producto['Marca']),
                        if (producto['Color']?.toString().isNotEmpty == true)
                          _buildChip(Icons.palette, producto['Color']),
                        if (producto['Talla']?.toString().isNotEmpty == true)
                          _buildChip(Icons.straighten, producto['Talla']),
                      ],
                    ),
                  ),

                // Precio
                _buildInfoRow(
                  Icons.attach_money,
                  'Precio',
                  _formatPrice(producto['PrecioBase']),
                  color: Colors.green,
                ),
                
                // Stock
                _buildInfoRow(
                  Icons.inventory,
                  'Stock',
                  '$stock unidades - ${_getStockText(stock)}',
                  color: _getStockColor(stock),
                ),
                
                const Divider(height: 24),
                
                // Estado y botones
                Row(
                  children: [
                    // Estado
                    Chip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isActivo(producto['Activo'])
                                ? Icons.check_circle
                                : Icons.cancel,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _isActivo(producto['Activo']) ? 'Activo' : 'Inactivo',
                            style: const TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ],
                      ),
                      backgroundColor: _isActivo(producto['Activo'])
                          ? Colors.green
                          : Colors.red,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    const Spacer(),
                    
                    // Botones de acción
                    OutlinedButton.icon(
                      onPressed: () => onEditar(producto),
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('Editar', style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        side: const BorderSide(color: Colors.blue),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => onEliminar(id, producto['Nombre']),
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

  Widget _buildChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.grey.shade700),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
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
                fontWeight: color != null ? FontWeight.w600 : FontWeight.normal,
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
          DataColumn(label: Text('Producto', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Categoría', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Precio', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Stock', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Estado', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Acciones', style: TextStyle(fontWeight: FontWeight.bold))),
        ],
        rows: productos.map((producto) {
          final stockValue = producto['Stock'];
          final stock = stockValue is int 
              ? stockValue 
              : (int.tryParse(stockValue?.toString() ?? '0') ?? 0);
          
          final id = producto['IdProducto'] ?? producto['id'];
          
          return DataRow(
            cells: [
              DataCell(
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$id',
                      style: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              DataCell(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      producto['Nombre'] ?? 'N/A',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        if (producto['Marca'] != null && producto['Marca'].toString().isNotEmpty) ...[
                          const Icon(Icons.loyalty, size: 12, color: Colors.grey),
                          const SizedBox(width: 3),
                          Text(producto['Marca'], style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          const SizedBox(width: 8),
                        ],
                        if (producto['Color'] != null && producto['Color'].toString().isNotEmpty) ...[
                          const Icon(Icons.palette, size: 12, color: Colors.grey),
                          const SizedBox(width: 3),
                          Text(producto['Color'], style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          const SizedBox(width: 8),
                        ],
                        if (producto['Talla'] != null && producto['Talla'].toString().isNotEmpty) ...[
                          const Icon(Icons.straighten, size: 12, color: Colors.grey),
                          const SizedBox(width: 3),
                          Text(producto['Talla'], style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              DataCell(
                Chip(
                  label: Text(_getNombreCategoria(producto['IdCategoria'] ?? 1)),
                  labelStyle: const TextStyle(fontSize: 11),
                ),
              ),
              DataCell(
                Text(
                  _formatPrice(producto['PrecioBase']),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
              DataCell(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$stock',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getStockColor(stock),
                      ),
                    ),
                    Text(
                      _getStockText(stock),
                      style: TextStyle(
                        fontSize: 11,
                        color: _getStockColor(stock),
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(
                Chip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isActivo(producto['Activo'])
                            ? Icons.check_circle
                            : Icons.cancel,
                        size: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _isActivo(producto['Activo']) ? 'Activo' : 'Inactivo',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                  backgroundColor: _isActivo(producto['Activo'])
                      ? Colors.green
                      : Colors.red,
                ),
              ),
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      color: Colors.blue,
                      onPressed: () => onEditar(producto),
                      tooltip: 'Editar',
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, size: 20),
                      color: Colors.red,
                      onPressed: () => onEliminar(
                        id,
                        producto['Nombre'],
                      ),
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