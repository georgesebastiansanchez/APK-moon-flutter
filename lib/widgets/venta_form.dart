import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:moon_flutter/services/ventas_service.dart';

class VentaForm extends StatefulWidget {
  final Map<String, dynamic>? ventaEditada;
  final VoidCallback onGuardado;
  final VoidCallback onCancelar;

  const VentaForm({
    required this.onGuardado,
    required this.onCancelar, this.ventaEditada,
  });

  @override
  State<VentaForm> createState() => _VentaFormState();
}

class _VentaFormState extends State<VentaForm> {
  final _formKey = GlobalKey<FormState>();
  bool loading = false;

  late TextEditingController _documentoClienteCtrl;
  late TextEditingController _totalCtrl;
  late TextEditingController _notasCtrl;
  DateTime _fechaVenta = DateTime.now();
  String _metodoPago = 'Efectivo';
  String _estado = 'Pendiente';

  final List<String> _metodosPago = [
    'Efectivo',
    'Tarjeta',
    'Transferencia',
    'Cheque',
    'Otro',
  ];
  
  final List<String> _estados = [
    'Pendiente',
    'Completada',
    'Cancelada',
    'Devuelta',
  ];

  @override
  void initState() {
    super.initState();
    _documentoClienteCtrl = TextEditingController();
    _totalCtrl = TextEditingController();
    _notasCtrl = TextEditingController();
    _loadFormData();
  }

  @override
  void didUpdateWidget(VentaForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.ventaEditada != oldWidget.ventaEditada) {
      _loadFormData();
    }
  }

  void _loadFormData() {
    if (widget.ventaEditada != null) {
      final v = widget.ventaEditada!;
      _documentoClienteCtrl.text = v['NumeroDocumentoCliente']?.toString() ?? '';
      _totalCtrl.text = v['Total']?.toString() ?? '';
      _notasCtrl.text = v['Notas']?.toString() ?? '';

      try {
        _fechaVenta = DateTime.parse(v['FechaVenta']);
      } catch (e) {
        _fechaVenta = DateTime.now();
      }

      final metodoPagoFromDB = v['MetodoPago']?.toString() ?? 'Efectivo';
      _metodoPago = _metodosPago.contains(metodoPagoFromDB)
          ? metodoPagoFromDB
          : 'Efectivo';

      final estadoFromDB = v['Estado']?.toString() ?? 'Pendiente';
      _estado = _estados.contains(estadoFromDB) ? estadoFromDB : 'Pendiente';
    } else {
      _documentoClienteCtrl.clear();
      _totalCtrl.clear();
      _notasCtrl.clear();
      _fechaVenta = DateTime.now();
      _metodoPago = 'Efectivo';
      _estado = 'Pendiente';
    }
  }

  @override
  void dispose() {
    _documentoClienteCtrl.dispose();
    _totalCtrl.dispose();
    _notasCtrl.dispose();
    super.dispose();
  }

  Future<void> _selectFechaVenta() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaVenta,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _fechaVenta = picked);
  }

  Future<void> _guardarVenta() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      final docClienteStr = _documentoClienteCtrl.text.trim();
      final totalStr = _totalCtrl.text.trim();

      if (docClienteStr.isEmpty || totalStr.isEmpty) {
        throw Exception('Campos requeridos vacíos');
      }

      final ventaData = {
        'NumeroDocumentoCliente': int.tryParse(docClienteStr) ?? 0,
        'FechaVenta': DateFormat('yyyy-MM-dd').format(_fechaVenta),
        'Total': double.tryParse(totalStr) ?? 0.0,
        'MetodoPago': _metodoPago,
        'Estado': _estado,
        'Notas': _notasCtrl.text.trim().isEmpty ? null : _notasCtrl.text.trim(),
      };

      if (widget.ventaEditada != null) {
        await VentasService.updateVenta(
          widget.ventaEditada!['IdVenta'],
          ventaData,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Venta actualizada exitosamente'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        await VentasService.createVenta(ventaData);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Venta registrada exitosamente'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }

      widget.onGuardado();
    } catch (e) {
      if (mounted) {
        String errorMsg;
        if (e.toString().contains('400') &&
            e.toString().contains('DocumentoCliente')) {
          errorMsg = 'Error de validación: El campo Documento Cliente es requerido o inválido.';
        } else {
          errorMsg = e.toString().replaceAll('Exception: ', '');
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ $errorMsg'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'CERRAR',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.ventaEditada != null;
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
              // Header del formulario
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
                      size: isMobile ? 20 : 28,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEditing ? 'Editar Venta' : 'Registrar Nueva Venta',
                          style: TextStyle(
                            fontSize: isMobile ? 16 : 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          isEditing
                              ? 'Modifica los datos de la venta'
                              : 'Completa la información de la venta',
                          style: TextStyle(
                            fontSize: isMobile ? 12 : 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 30),

              // Campos del formulario - RESPONSIVOS
              if (isMobile) ...[
                // Vista móvil: un campo por fila
                _buildTextField(
                  'Documento Cliente *',
                  _documentoClienteCtrl,
                  Icons.person_outline,
                  true,
                  true,
                ),
                const SizedBox(height: 15),
                _buildDatePicker(),
                const SizedBox(height: 15),
                _buildTextField(
                  'Total *',
                  _totalCtrl,
                  Icons.attach_money,
                  true,
                  true,
                ),
                const SizedBox(height: 15),
                _buildDropdown(
                  'Método de Pago *',
                  _metodoPago,
                  _metodosPago,
                  Icons.credit_card,
                  (v) => setState(() => _metodoPago = v!),
                ),
                const SizedBox(height: 15),
                _buildDropdown(
                  'Estado *',
                  _estado,
                  _estados,
                  Icons.info_outline,
                  (v) => setState(() => _estado = v!),
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  'Notas',
                  _notasCtrl,
                  Icons.notes,
                  false,
                  false,
                  maxLines: 3,
                ),
              ] else if (isTablet) ...[
                // Vista tablet: 2 campos por fila
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        'Documento Cliente *',
                        _documentoClienteCtrl,
                        Icons.person_outline,
                        true,
                        true,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(child: _buildDatePicker()),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        'Total *',
                        _totalCtrl,
                        Icons.attach_money,
                        true,
                        true,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildDropdown(
                        'Método de Pago *',
                        _metodoPago,
                        _metodosPago,
                        Icons.credit_card,
                        (v) => setState(() => _metodoPago = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: _buildDropdown(
                        'Estado *',
                        _estado,
                        _estados,
                        Icons.info_outline,
                        (v) => setState(() => _estado = v!),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildTextField(
                        'Notas',
                        _notasCtrl,
                        Icons.notes,
                        false,
                        false,
                        maxLines: 3,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                // Vista desktop: layout original
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        'Documento Cliente *',
                        _documentoClienteCtrl,
                        Icons.person_outline,
                        true,
                        true,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(child: _buildDatePicker()),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        'Total *',
                        _totalCtrl,
                        Icons.attach_money,
                        true,
                        true,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildDropdown(
                        'Método de Pago *',
                        _metodoPago,
                        _metodosPago,
                        Icons.credit_card,
                        (v) => setState(() => _metodoPago = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: _buildDropdown(
                        'Estado *',
                        _estado,
                        _estados,
                        Icons.info_outline,
                        (v) => setState(() => _estado = v!),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildTextField(
                        'Notas',
                        _notasCtrl,
                        Icons.notes,
                        false,
                        false,
                        maxLines: 3,
                      ),
                    ),
                  ],
                ),
              ],

              const Divider(height: 30),

              // Botones de acción
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  ElevatedButton.icon(
                    onPressed: loading ? null : _guardarVenta,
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
                              ? 'Actualizar Venta'
                              : 'Registrar Venta',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 15 : 20,
                        vertical: isMobile ? 12 : 15,
                      ),
                    ),
                  ),
                  if (isEditing)
                    ElevatedButton.icon(
                      onPressed: widget.onCancelar,
                      icon: const Icon(Icons.close),
                      label: const Text('Cancelar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 15 : 20,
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
    bool required,
    bool isNumber, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey.shade700),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: ctrl,
          decoration: InputDecoration(
            hintText: isNumber ? '0' : 'Ingrese $label',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            prefixIcon: Icon(icon),
            isDense: true,
          ),
          keyboardType: isNumber
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          maxLines: maxLines,
          validator: (v) {
            if (required && (v == null || v.isEmpty)) return 'Campo requerido';

            if (isNumber && v != null && v.isNotEmpty) {
              if (label.contains('Documento') && int.tryParse(v) == null) {
                return 'Debe ser un número de documento válido';
              }
              if (label.contains('Total') && double.tryParse(v) == null) {
                return 'Debe ser un valor numérico válido';
              }
              if (label.contains('Total') && (double.tryParse(v) ?? 0.0) <= 0) {
                return 'Debe ser mayor a 0';
              }
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildDatePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade700),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Fecha de Venta *',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _selectFechaVenta,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16),
                    const SizedBox(width: 8),
                    Text(DateFormat('yyyy-MM-dd').format(_fechaVenta)),
                  ],
                ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    IconData icon,
    Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey.shade700),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: items.contains(value) ? value : items.first,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            prefixIcon: Icon(icon),
            isDense: true,
          ),
          items: items
              .map((i) => DropdownMenuItem(value: i, child: Text(i)))
              .toList(),
          onChanged: onChanged,
          validator: (v) {
            if (v == null || v.isEmpty) return 'Campo requerido';
            return null;
          },
        ),
      ],
    );
  }
}