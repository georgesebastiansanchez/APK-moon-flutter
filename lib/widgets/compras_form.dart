import 'package:flutter/material.dart';
import '../services/compra_service.dart';

class CompraForm extends StatefulWidget {
  final Map<String, dynamic>? compraEditada;
  final List<Map<String, dynamic>> proveedores;
  final VoidCallback onGuardado;
  final VoidCallback onCancelar;

  const CompraForm({
    super.key,
    this.compraEditada,
    required this.proveedores,
    required this.onGuardado,
    required this.onCancelar,
  });

  @override
  State<CompraForm> createState() => _CompraFormState();
}

class _CompraFormState extends State<CompraForm> {
  final _formKey = GlobalKey<FormState>();
  bool loading = false;
  
  late TextEditingController fechaCompraCtrl;
  late TextEditingController totalCtrl;
  late TextEditingController numeroDocumentoCtrl;
  
  String estado = 'Pendiente';
  int? idProveedor;

  @override
  void initState() {
    super.initState();
    fechaCompraCtrl = TextEditingController();
    totalCtrl = TextEditingController();
    numeroDocumentoCtrl = TextEditingController();
    _loadFormData();
  }

  @override
  void didUpdateWidget(CompraForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.compraEditada != oldWidget.compraEditada) {
      _loadFormData();
    }
  }

  void _loadFormData() {
    if (widget.compraEditada != null) {
      final c = widget.compraEditada!;
      fechaCompraCtrl.text = c['FechaCompra']?.toString().split(' ')[0] ?? '';
      totalCtrl.text = c['Total']?.toString() ?? '';
      estado = c['Estado']?.toString() ?? 'Pendiente';
      idProveedor = c['IdProveedor'];
      numeroDocumentoCtrl.text = c['NumeroDocumentoUsuario']?.toString() ?? '';
    } else {
      final today = DateTime.now();
      fechaCompraCtrl.text = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      totalCtrl.clear();
      estado = 'Pendiente';
      idProveedor = null;
      numeroDocumentoCtrl.clear();
    }
  }

  @override
  void dispose() {
    fechaCompraCtrl.dispose();
    totalCtrl.dispose();
    numeroDocumentoCtrl.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        fechaCompraCtrl.text = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      final data = {
        'FechaCompra': fechaCompraCtrl.text.trim(),
        'Total': double.parse(totalCtrl.text.trim()),
        'Estado': estado,
        'IdProveedor': idProveedor,
        'NumeroDocumentoUsuario': numeroDocumentoCtrl.text.trim(),
      };

      debugPrint('📤 Enviando datos: $data');

      if (widget.compraEditada != null) {
        final id = widget.compraEditada!['IdCompras'] ?? widget.compraEditada!['id'];
        await CompraService.updateCompra(id, data);
      } else {
        await CompraService.createCompra(data);
      }

      widget.onGuardado();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.compraEditada != null
                ? 'Compra actualizada exitosamente'
                : 'Compra creada exitosamente'),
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
    final isEditing = widget.compraEditada != null;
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
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isEditing ? Icons.edit : Icons.add,
                      color: Colors.green,
                      size: isMobile ? 20 : 24,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEditing ? 'Editar Compra' : 'Registrar Nueva Compra',
                          style: TextStyle(
                            fontSize: isMobile ? 16 : 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          isEditing
                              ? 'Modifica los datos de la compra'
                              : 'Completa los datos de la nueva compra',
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
                _buildDateField(),
                const SizedBox(height: 15),
                _buildTotalField(),
                const SizedBox(height: 15),
                _buildProveedorDropdown(),
                const SizedBox(height: 15),
                _buildEstadoDropdown(),
                const SizedBox(height: 15),
                _buildDocumentoField(),
              ] else if (isTablet) ...[
                // Vista tablet: 2 campos por fila
                Row(
                  children: [
                    Expanded(child: _buildDateField()),
                    const SizedBox(width: 15),
                    Expanded(child: _buildTotalField()),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(child: _buildProveedorDropdown()),
                    const SizedBox(width: 15),
                    Expanded(child: _buildEstadoDropdown()),
                  ],
                ),
                const SizedBox(height: 15),
                _buildDocumentoField(),
              ] else ...[
                // Vista desktop: layout original
                Row(
                  children: [
                    Expanded(child: _buildDateField()),
                    const SizedBox(width: 15),
                    Expanded(child: _buildTotalField()),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(child: _buildProveedorDropdown()),
                    const SizedBox(width: 15),
                    Expanded(child: _buildEstadoDropdown()),
                  ],
                ),
                const SizedBox(height: 15),
                _buildDocumentoField(),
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
                              ? 'Actualizar Compra'
                              : 'Registrar Compra',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: EdgeInsets.symmetric(
                        horizontal: MediaQuery.of(context).size.width < 600 ? 15 : 25,
                        vertical: MediaQuery.of(context).size.width < 600 ? 12 : 15,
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
                          horizontal: MediaQuery.of(context).size.width < 600 ? 15 : 25,
                          vertical: MediaQuery.of(context).size.width < 600 ? 12 : 15,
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

  Widget _buildDateField() {
    return TextFormField(
      controller: fechaCompraCtrl,
      decoration: const InputDecoration(
        labelText: 'Fecha de Compra *',
        hintText: 'YYYY-MM-DD',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.calendar_today),
        isDense: true,
      ),
      readOnly: true,
      onTap: _selectDate,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'La fecha es requerida';
        }
        return null;
      },
    );
  }

  Widget _buildTotalField() {
    return TextFormField(
      controller: totalCtrl,
      decoration: const InputDecoration(
        labelText: 'Total *',
        hintText: '0.00',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.attach_money),
        isDense: true,
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'El total es requerido';
        }
        final total = double.tryParse(value);
        if (total == null || total <= 0) {
          return 'Debe ser mayor a 0';
        }
        return null;
      },
    );
  }

  Widget _buildProveedorDropdown() {
    return DropdownButtonFormField<int>(
      value: idProveedor,
      decoration: const InputDecoration(
        labelText: 'Proveedor *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.local_shipping),
        isDense: true,
      ),
      items: widget.proveedores.map((prov) {
        final id = prov['IdProveedor'] ?? prov['id'];
        return DropdownMenuItem<int>(
          value: id,
          child: Text(prov['NombreProveedor'] ?? 'Proveedor #$id'),
        );
      }).toList(),
      onChanged: (value) {
        setState(() => idProveedor = value);
      },
      validator: (value) {
        if (value == null) {
          return 'Selecciona un proveedor';
        }
        return null;
      },
    );
  }

  Widget _buildEstadoDropdown() {
    return DropdownButtonFormField<String>(
      value: estado,
      decoration: const InputDecoration(
        labelText: 'Estado *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.info_outline),
        isDense: true,
      ),
      items: const [
        DropdownMenuItem(value: 'Pendiente', child: Text('Pendiente')),
        DropdownMenuItem(value: 'recibida', child: Text('Recibida')),
        DropdownMenuItem(value: 'Cancelada', child: Text('Cancelada')),
      ],
      onChanged: (value) {
        setState(() => estado = value ?? 'Pendiente');
      },
    );
  }

  Widget _buildDocumentoField() {
    return TextFormField(
      controller: numeroDocumentoCtrl,
      decoration: const InputDecoration(
        labelText: 'Documento del Usuario *',
        hintText: 'Ej: 1234567890',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.badge),
        isDense: true,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'El documento es requerido';
        }
        return null;
      },
    );
  }
}