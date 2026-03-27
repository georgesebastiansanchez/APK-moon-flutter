// lib/models/proveedor.dart

class Proveedor {
  // Las propiedades corresponden a las columnas de la tabla 'Proveedores'
  final int?
      id; // Corresponde a 'IdProveedor', es nullable porque la API lo asigna
  final String nombre; // Corresponde a 'NombreProveedor'
  final String contacto; // Corresponde a 'Contacto'
  final String telefono; // Corresponde a 'Telefono'
  final String email; // Corresponde a 'Email'
  final String direccion; // Corresponde a 'Direccion'
  final bool activo; // Corresponde a 'Activo'

  // NOTA: Tu DataTable tiene una columna 'Tipo', pero no está en tu modelo de Laravel.
  // La he añadido aquí como 'tipoProveedor' para hacer que tu DataTable funcione.
  final String tipoProveedor;

  Proveedor({
    this.id,
    required this.nombre,
    required this.contacto,
    required this.telefono,
    required this.email,
    required this.direccion,
    this.activo = true, // Valor por defecto como en Laravel si no se especifica
    required this.tipoProveedor,
  });

  /// Factory constructor para crear una instancia de Proveedor desde un mapa JSON.
  factory Proveedor.fromJson(Map<String, dynamic> json) {
    // Manejo de la conversión de tipos desde JSON
    return Proveedor(
      // Usamos el nombre de la columna de Laravel (IdProveedor)
      id: json['IdProveedor'] is int
          ? json['IdProveedor']
          : int.tryParse(json['IdProveedor'].toString()),
      nombre: json['NombreProveedor'] as String? ?? 'N/A',
      contacto: json['Contacto'] as String? ?? 'N/A',
      telefono: json['Telefono'] as String? ?? 'N/A',
      email: json['Email'] as String? ?? 'N/A',
      direccion: json['Direccion'] as String? ?? 'N/A',
      // 'Activo' es booleano, y puede venir como int (1/0) o bool del JSON
      activo: json['Activo'] == 1 || json['Activo'] == true,

      // Asumimos 'Tipo' es un campo adicional que la API de Laravel retorna
      // o que debe ser un valor estático/calculado si no existe.
      // Aquí usamos un valor por defecto si no está en el JSON.
      tipoProveedor: json['TipoProveedor'] as String? ?? 'General',
    );
  }

  /// Método para convertir la instancia de Proveedor a un mapa JSON para enviar a la API (POST/PUT).
  Map<String, dynamic> toJson() {
    return {
      // 'IdProveedor' se omite o es null al crear uno nuevo
      if (id != null) 'IdProveedor': id,
      'NombreProveedor': nombre,
      'Contacto': contacto,
      'Telefono': telefono,
      'Email': email,
      'Direccion': direccion,
      'Activo':
          activo, // Se enviará como true/false (o 1/0, dependiendo de la configuración de la API)
      // Omitimos 'TipoProveedor' aquí si es solo para lectura o cálculo en el cliente
    };
  }

  // Método opcional para crear una copia (útil para formularios de edición)
  Proveedor copyWith({
    int? id,
    String? nombre,
    String? contacto,
    String? telefono,
    String? email,
    String? direccion,
    bool? activo,
    String? tipoProveedor,
  }) {
    return Proveedor(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      contacto: contacto ?? this.contacto,
      telefono: telefono ?? this.telefono,
      email: email ?? this.email,
      direccion: direccion ?? this.direccion,
      activo: activo ?? this.activo,
      tipoProveedor: tipoProveedor ?? this.tipoProveedor,
    );
  }
}
