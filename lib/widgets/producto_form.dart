import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/producto_service.dart';

class ProductoForm extends StatefulWidget {
  final Map<String, dynamic>? productoEditado;
  final VoidCallback onGuardado;
  final VoidCallback onCancelar;

  const ProductoForm({
    super.key,
    this.productoEditado,
    required this.onGuardado,
    required this.onCancelar,
  });

  @override
  State<ProductoForm> createState() => _ProductoFormState();
}

class _ProductoFormState extends State<ProductoForm> {
  final _formKey = GlobalKey<FormState>();
  bool loading = false;
  
  late TextEditingController nombreCtrl;
  late TextEditingController descripcionCtrl;
  late TextEditingController marcaCtrl;
  late TextEditingController colorCtrl;
  late TextEditingController tallaCtrl;
  late TextEditingController precioCtrl;
  late TextEditingController stockCtrl;
  
  int selectedCategoria = 1;
  bool activo = true;

  final List<Map<String, dynamic>> categorias = [
    {'id': 1, 'nombre': 'Jeans Hombre'},
    {'id': 2, 'nombre': 'Blusas'},
    {'id': 3, 'nombre': 'Camisas'},
    {'id': 4, 'nombre': 'Jeans Mujer'},
    {'id': 5, 'nombre': 'Camisetas'},
  ];

  @override
  void initState() {
    super.initState();
    nombreCtrl = TextEditingController();
    descripcionCtrl = TextEditingController();
    marcaCtrl = TextEditingController();
    colorCtrl = TextEditingController();
    tallaCtrl = TextEditingController();
    precioCtrl = TextEditingController();
    stockCtrl = TextEditingController();
    _loadFormData();
  }

  @override
  void didUpdateWidget(ProductoForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.productoEditado != oldWidget.productoEditado) {
      _loadFormData();
    }
  }

  void _loadFormData() {
    if (widget.productoEditado != null) {
      final p = widget.productoEditado!;
      nombreCtrl.text = p['Nombre']?.toString() ?? '';
      descripcionCtrl.text = p['Descripcion']?.toString() ?? '';
      marcaCtrl.text = p['Marca']?.toString() ?? '';
      colorCtrl.text = p['Color']?.toString() ?? '';
      tallaCtrl.text = p['Talla']?.toString() ?? '';
      
      if (p['PrecioBase'] != null) {
        try {
          final precio = p['PrecioBase'];
          if (precio is num) {
            precioCtrl.text = precio.toStringAsFixed(precio.truncateToDouble() == precio ? 0 : 2);
          } else {
            final parsed = double.tryParse(precio.toString());
            precioCtrl.text = parsed != null ? parsed.toString() : '1000';
          }
        } catch (e) {
          precioCtrl.text = '1000';
        }
      } else {
        precioCtrl.text = '1000';
      }
      
      if (p['Stock'] != null) {
        try {
          final stock = p['Stock'];
          if (stock is int) {
            stockCtrl.text = stock.toString();
          } else {
            final parsed = int.tryParse(stock.toString());
            stockCtrl.text = parsed != null ? parsed.toString() : '1';
          }
        } catch (e) {
          stockCtrl.text = '1';
        }
      } else {
        stockCtrl.text = '1';
      }
      
      selectedCategoria = p['IdCategoria'] ?? 1;
      
      if (p['Activo'] != null) {
        final activoValue = p['Activo'];
        if (activoValue is bool) {
          activo = activoValue;
        } else if (activoValue is int) {
          activo = activoValue == 1;
        } else if (activoValue is String) {
          activo = activoValue == '1' || activoValue.toLowerCase() == 'true';
        } else {
          activo = true;
        }
      } else {
        activo = true;
      }
    } else {
      nombreCtrl.clear();
      descripcionCtrl.clear();
      marcaCtrl.clear();
      colorCtrl.clear();
      tallaCtrl.clear();
      precioCtrl.text = '1000';
      stockCtrl.text = '1';
      selectedCategoria = 1;
      activo = true;
    }
  }

  @override
  void dispose() {
    nombreCtrl.dispose();
    descripcionCtrl.dispose();
    marcaCtrl.dispose();
    colorCtrl.dispose();
    tallaCtrl.dispose();
    precioCtrl.dispose();
    stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      final precioText = precioCtrl.text.trim();
      final stockText = stockCtrl.text.trim();
      
      if (precioText.isEmpty || stockText.isEmpty) {
        throw Exception('Precio y Stock son requeridos');
      }
      
      final precio = double.tryParse(precioText);
      final stock = int.tryParse(stockText);
      
      if (precio == null || precio <= 0) {
        throw Exception('El precio debe ser un número válido mayor a 0');
      }
      
      if (stock == null || stock < 0) {
        throw Exception('El stock debe ser un número válido mayor o igual a 0');
      }
      
      final data = {
        'Nombre': nombreCtrl.text.trim(),
        'Descripcion': descripcionCtrl.text.trim(),
        'Marca': marcaCtrl.text.trim(),
        'Color': colorCtrl.text.trim(),
        'Talla': tallaCtrl.text.trim(),
        'PrecioBase': precio,
        'Stock': stock,
        'IdCategoria': selectedCategoria,
        'Activo': activo ? 1 : 0,
      };

      debugPrint('📤 Enviando datos: $data');

      if (widget.productoEditado != null) {
        final id = widget.productoEditado!['IdProducto'] ?? widget.productoEditado!['id'];
        await ProductoService.updateProducto(id, data);
      } else {
        await ProductoService.createProducto(data);
      }

      widget.onGuardado();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.productoEditado != null
                ? 'Producto actualizado exitosamente'
                : 'Producto creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Error al guardar: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.productoEditado != null;
    final isMobile = MediaQuery.of(context).size.width < 600;
    final isTablet = MediaQuery.of(context).size.width < 900;

    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 15 : 20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(isMobile ? 8 : 12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isEditing ? Icons.edit : Icons.add,
                      color: Colors.blue,
                      size: isMobile ? 20 : 24,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEditing ? 'Editar Producto' : 'Agregar Nuevo Producto',
                          style: TextStyle(
                            fontSize: isMobile ? 16 : 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          isEditing
                              ? 'Modifica los datos del producto'
                              : 'Completa los datos del nuevo producto',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: isMobile ? 12 : 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Campos del formulario - RESPONSIVOS
              if (isMobile) ...[
                // Vista móvil: 1 campo por fila
                _buildTextField('Nombre del Producto *', nombreCtrl, Icons.shopping_bag, true),
                const SizedBox(height: 15),
                _buildCategoriaDropdown(),
                const SizedBox(height: 15),
                _buildTextField('Descripción', descripcionCtrl, Icons.description, false, maxLines: 3),
                const SizedBox(height: 15),
                _buildTextField('Marca', marcaCtrl, Icons.loyalty, false),
                const SizedBox(height: 15),
                _buildTextField('Color', colorCtrl, Icons.palette, false),
                const SizedBox(height: 15),
                _buildTextField('Talla', tallaCtrl, Icons.straighten, false),
                const SizedBox(height: 15),
                _buildPrecioField(),
                const SizedBox(height: 15),
                _buildStockField(),
                const SizedBox(height: 15),
                _buildActivoSwitch(),
              ] else if (isTablet) ...[
                // Vista tablet: 2 campos por fila
                Row(
                  children: [
                    Expanded(child: _buildTextField('Nombre del Producto *', nombreCtrl, Icons.shopping_bag, true)),
                    const SizedBox(width: 15),
                    Expanded(child: _buildCategoriaDropdown()),
                  ],
                ),
                const SizedBox(height: 15),
                _buildTextField('Descripción', descripcionCtrl, Icons.description, false, maxLines: 3),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Marca', marcaCtrl, Icons.loyalty, false)),
                    const SizedBox(width: 15),
                    Expanded(child: _buildTextField('Color', colorCtrl, Icons.palette, false)),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Talla', tallaCtrl, Icons.straighten, false)),
                    const SizedBox(width: 15),
                    Expanded(child: _buildPrecioField()),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(child: _buildStockField()),
                    const SizedBox(width: 15),
                    Expanded(child: _buildActivoSwitch()),
                  ],
                ),
              ] else ...[
                // Vista desktop: 2-3 campos por fila
                Row(
                  children: [
                    Expanded(child: _buildTextField('Nombre del Producto *', nombreCtrl, Icons.shopping_bag, true)),
                    const SizedBox(width: 15),
                    Expanded(child: _buildCategoriaDropdown()),
                  ],
                ),
                const SizedBox(height: 15),
                _buildTextField('Descripción', descripcionCtrl, Icons.description, false, maxLines: 3),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Marca', marcaCtrl, Icons.loyalty, false)),
                    const SizedBox(width: 15),
                    Expanded(child: _buildTextField('Color', colorCtrl, Icons.palette, false)),
                    const SizedBox(width: 15),
                    Expanded(child: _buildTextField('Talla', tallaCtrl, Icons.straighten, false)),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(child: _buildPrecioField()),
                    const SizedBox(width: 15),
                    Expanded(child: _buildStockField()),
                    const SizedBox(width: 15),
                    Expanded(child: _buildActivoSwitch()),
                  ],
                ),
              ],

              const Divider(height: 40),

              // Botones
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  ElevatedButton.icon(
                    onPressed: loading ? null : _handleSubmit,
                    icon: loading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save),
                    label: Text(
                      loading
                          ? 'Guardando...'
                          : isEditing
                              ? 'Actualizar'
                              : 'Crear Producto',
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 15 : 25,
                        vertical: isMobile ? 12 : 15,
                      ),
                    ),
                  ),
                  if (isEditing)
                    OutlinedButton.icon(
                      onPressed: loading ? null : widget.onCancelar,
                      icon: const Icon(Icons.close),
                      label: const Text('Cancelar'),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 15 : 25,
                          vertical: isMobile ? 12 : 15,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController ctrl,
    IconData icon,
    bool required, {
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        hintText: label.contains('Nombre') ? 'Ej: Jean Clásico Azul' : 'Ingrese $label',
        border: const OutlineInputBorder(),
        prefixIcon: Icon(icon),
        isDense: true,
      ),
      maxLines: maxLines,
      validator: required
          ? (value) {
              if (value == null || value.isEmpty) {
                return '${label.replaceAll(' *', '')} es requerido';
              }
              return null;
            }
          : null,
    );
  }

  Widget _buildCategoriaDropdown() {
    return DropdownButtonFormField<int>(
      value: selectedCategoria,
      decoration: const InputDecoration(
        labelText: 'Categoría',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.category),
        isDense: true,
      ),
      items: categorias.map((cat) {
        return DropdownMenuItem<int>(
          value: cat['id'],
          child: Text(cat['nombre']),
        );
      }).toList(),
      onChanged: (value) {
        setState(() => selectedCategoria = value!);
      },
    );
  }

  Widget _buildPrecioField() {
    return TextFormField(
      controller: precioCtrl,
      decoration: const InputDecoration(
        labelText: 'Precio Base *',
        hintText: '50000',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.attach_money),
        isDense: true,
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
      ],
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'El precio es requerido';
        }
        final precio = double.tryParse(value.trim());
        if (precio == null) {
          return 'Precio inválido';
        }
        if (precio <= 0) {
          return 'Debe ser mayor a 0';
        }
        return null;
      },
    );
  }

  Widget _buildStockField() {
    return TextFormField(
      controller: stockCtrl,
      decoration: const InputDecoration(
        labelText: 'Stock *',
        hintText: '10',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.inventory),
        isDense: true,
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
      ],
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'El stock es requerido';
        }
        final stock = int.tryParse(value.trim());
        if (stock == null) {
          return 'Stock inválido';
        }
        if (stock < 0) {
          return 'No puede ser negativo';
        }
        return null;
      },
    );
  }

  Widget _buildActivoSwitch() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Estado',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          value: activo,
          onChanged: (value) {
            setState(() => activo = value);
          },
          title: Text(activo ? 'Activo' : 'Inactivo'),
          contentPadding: EdgeInsets.zero,
          dense: true,
        ),
      ],
    );
  }
}