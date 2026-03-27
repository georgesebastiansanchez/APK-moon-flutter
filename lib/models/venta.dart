class Venta {
  final int? id; // Corresponde al ID de la venta en la BD
  final int numeroDocumentoCliente;
  final String fechaVenta;
  final double total;
  final String metodoPago;
  final String estado;
  final String? notas;
  final int? documentoUsuario; // Documento del vendedor/usuario

  Venta({
    this.id,
    required this.numeroDocumentoCliente,
    required this.fechaVenta,
    required this.total,
    required this.metodoPago,
    required this.estado,
    this.notas,
    this.documentoUsuario,
  });

  /// Factory para convertir el JSON del Service a objeto Flutter
  factory Venta.fromJson(Map<String, dynamic> json) {
    return Venta(
      id: json['IdVenta'] ?? json['id'], // Ajusta según el nombre real en tu BD
      numeroDocumentoCliente: json['NumeroDocumentoCliente'] is int 
          ? json['NumeroDocumentoCliente'] 
          : int.tryParse(json['NumeroDocumentoCliente'].toString()) ?? 0,
      fechaVenta: json['FechaVenta'] ?? '',
      total: json['Total'] is double 
          ? json['Total'] 
          : (double.tryParse(json['Total'].toString()) ?? 0.0),
      metodoPago: json['MetodoPago'] ?? 'Efectivo',
      estado: json['Estado'] ?? 'Pendiente',
      notas: json['Notas'],
      documentoUsuario: json['DocumentoUsuario'] is int 
          ? json['DocumentoUsuario'] 
          : int.tryParse(json['DocumentoUsuario']?.toString() ?? ''),
    );
  }

  /// Método para convertir a JSON (Usado por el Service en create/update)
  Map<String, dynamic> toJson() {
    return {
      'NumeroDocumentoCliente': numeroDocumentoCliente,
      'FechaVenta': fechaVenta,
      'Total': total,
      'MetodoPago': metodoPago,
      'Estado': estado,
      'Notas': notas,
    };
  }

  /// Útil para el formulario de edición (copia el objeto con cambios)
  Venta copyWith({
    int? id,
    int? numeroDocumentoCliente,
    String? fechaVenta,
    double? total,
    String? metodoPago,
    String? estado,
    String? notas,
  }) {
    return Venta(
      id: id ?? this.id,
      numeroDocumentoCliente: numeroDocumentoCliente ?? this.numeroDocumentoCliente,
      fechaVenta: fechaVenta ?? this.fechaVenta,
      total: total ?? this.total,
      metodoPago: metodoPago ?? this.metodoPago,
      estado: estado ?? this.estado,
      notas: notas ?? this.notas,
    );
  }
}