import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReportesFilters extends StatefulWidget {
  final DateTime fechaDesde;
  final DateTime fechaHasta;
  final bool loading;
  final Function(DateTime, DateTime) onDateChange;
  final VoidCallback onRefresh;

  const ReportesFilters({
    super.key,
    required this.fechaDesde,
    required this.fechaHasta,
    required this.loading,
    required this.onDateChange,
    required this.onRefresh,
  });

  @override
  State<ReportesFilters> createState() => _ReportesFiltersState();
}

class _ReportesFiltersState extends State<ReportesFilters> {
  late DateTime _fechaDesde;
  late DateTime _fechaHasta;

  @override
  void initState() {
    super.initState();
    _fechaDesde = widget.fechaDesde;
    _fechaHasta = widget.fechaHasta;
  }

  @override
  void didUpdateWidget(ReportesFilters oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.fechaDesde != oldWidget.fechaDesde ||
        widget.fechaHasta != oldWidget.fechaHasta) {
      setState(() {
        _fechaDesde = widget.fechaDesde;
        _fechaHasta = widget.fechaHasta;
      });
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  Future<void> _selectFechaDesde() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaDesde,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => _fechaDesde = picked);
      widget.onDateChange(_fechaDesde, _fechaHasta);
    }
  }

  Future<void> _selectFechaHasta() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaHasta,
      firstDate: _fechaDesde,
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => _fechaHasta = picked);
      widget.onDateChange(_fechaDesde, _fechaHasta);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final isTablet = MediaQuery.of(context).size.width < 900;

    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 15 : 20),
        child: Column(
          children: [
            if (isMobile) ...[
              // Vista móvil: campos apilados verticalmente
              _buildDateField(
                label: 'Fecha Desde',
                date: _fechaDesde,
                onTap: _selectFechaDesde,
              ),
              const SizedBox(height: 15),
              _buildDateField(
                label: 'Fecha Hasta',
                date: _fechaHasta,
                onTap: _selectFechaHasta,
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: widget.loading ? null : widget.onRefresh,
                  icon: widget.loading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.refresh),
                  label: Text(widget.loading ? 'Cargando...' : 'Actualizar'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(14),
                  ),
                ),
              ),
            ] else if (isTablet) ...[
              // Vista tablet: 2 columnas
              Row(
                children: [
                  Expanded(
                    child: _buildDateField(
                      label: 'Fecha Desde',
                      date: _fechaDesde,
                      onTap: _selectFechaDesde,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildDateField(
                      label: 'Fecha Hasta',
                      date: _fechaHasta,
                      onTap: _selectFechaHasta,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: widget.loading ? null : widget.onRefresh,
                  icon: widget.loading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.refresh),
                  label: Text(widget.loading ? 'Cargando...' : 'Actualizar'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(12),
                  ),
                ),
              ),
            ] else ...[
              // Vista desktop: 3 columnas
              Row(
                children: [
                  Expanded(
                    child: _buildDateField(
                      label: 'Fecha Desde',
                      date: _fechaDesde,
                      onTap: _selectFechaDesde,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildDateField(
                      label: 'Fecha Hasta',
                      date: _fechaHasta,
                      onTap: _selectFechaHasta,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: widget.loading ? null : widget.onRefresh,
                            icon: widget.loading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.refresh),
                            label: Text(
                              widget.loading ? 'Cargando...' : 'Actualizar',
                            ),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.all(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.calendar_today,
              size: 16,
              color: Colors.grey.shade700,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_formatDate(date)),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
      ],
    );
  }
}