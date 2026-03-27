import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class VentasService {
  static const String baseUrl = 'https://web-production-d9e15.up.railway.app/api';

  static Future<Map<String, String>> _getHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // NORMALIZACIÓN: Convertir valores de Flutter a formato de BD
  static String _normalizarMetodoPago(String metodo) {
    switch (metodo) {
      case 'Efectivo':
        return 'efectivo';
      case 'Tarjeta':
        return 'tarjeta';
      case 'Transferencia':
        return 'transferencia';
      case 'Cheque':
        return 'cheque';
      case 'Otro':
        return 'otro';
      default:
        return metodo.toLowerCase();
    }
  }

  static String _normalizarEstado(String estado) {
    switch (estado) {
      case 'Pendiente':
        return 'pendiente';
      case 'Completada':
        return 'completada';
      case 'Cancelada':
        return 'cancelada';
      case 'Devuelta':
        return 'devuelta';
      default:
        return estado.toLowerCase();
    }
  }

  // DESNORMALIZACIÓN: Convertir valores de BD a formato de Flutter
  static String _desnormalizarMetodoPago(String? metodo) {
    if (metodo == null) return 'Efectivo';
    switch (metodo.toLowerCase()) {
      case 'efectivo':
        return 'Efectivo';
      case 'tarjeta':
        return 'Tarjeta';
      case 'transferencia':
        return 'Transferencia';
      case 'cheque':
        return 'Cheque';
      case 'otro':
        return 'Otro';
      default:
        return 'Efectivo';
    }
  }

  static String _desnormalizarEstado(String? estado) {
    if (estado == null) return 'Pendiente';
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return 'Pendiente';
      case 'completada':
        return 'Completada';
      case 'cancelada':
        return 'Cancelada';
      case 'devuelta':
        return 'Devuelta';
      default:
        return 'Pendiente';
    }
  }

  static Future<List<Map<String, dynamic>>> getAllVentas() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/ventas'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          final List<dynamic> ventasList = data['data'] ?? [];

          return ventasList.map((v) {
            final venta = Map<String, dynamic>.from(v);

            // Conversión de tipos numéricos
            if (venta.containsKey('Total')) {
              final totalValue = venta['Total'];
              if (totalValue is String) {
                venta['Total'] = double.tryParse(totalValue) ?? 0.0;
              } else if (totalValue is int) {
                venta['Total'] = totalValue.toDouble();
              }
            }

            // Lectura de DocumentoCliente enviado por Laravel
            if (venta.containsKey('DocumentoCliente')) {
              final docValue = venta['DocumentoCliente'];
              if (docValue is String) {
                venta['NumeroDocumentoCliente'] = int.tryParse(docValue) ?? 0;
              }
            }

            if (venta.containsKey('DocumentoUsuario')) {
              final docUsuarioValue = venta['DocumentoUsuario'];
              if (docUsuarioValue is String) {
                venta['DocumentoUsuario'] = int.tryParse(docUsuarioValue) ?? 0;
              }
            }

            // DESNORMALIZAR valores de enum para el UI
            if (venta.containsKey('MetodoPago')) {
              venta['MetodoPago'] = _desnormalizarMetodoPago(
                venta['MetodoPago'],
              );
            }

            if (venta.containsKey('Estado')) {
              venta['Estado'] = _desnormalizarEstado(venta['Estado']);
            }

            return venta;
          }).toList();
        } else {
          throw Exception(data['message'] ?? 'Error al cargar ventas');
        }
      } else if (response.statusCode == 401) {
        throw Exception('No autorizado. Inicia sesión nuevamente.');
      } else if (response.statusCode == 403) {
        throw Exception('Sin permisos para ver ventas.');
      } else if (response.statusCode == 500) {
        throw Exception('Error del servidor.');
      } else {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Error al cargar ventas');
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection refused')) {
        throw Exception('Error de conexión. Verifica el servidor.');
      }
      throw Exception('Error al cargar ventas: ${e.toString()}');
    }
  }

  static Future<Map<String, dynamic>> createVenta(
    Map<String, dynamic> ventaData,
  ) async {
    try {
      final headers = await _getHeaders();

      // Construir datos con conversión de tipos y normalización de enums
      final dataToSend = {
        'DocumentoCliente': ventaData['NumeroDocumentoCliente']?.toString() ?? '',
        'FechaVenta': ventaData['FechaVenta'],
        'Total': _parseToDouble(ventaData['Total']),
        'MetodoPago': _normalizarMetodoPago(ventaData['MetodoPago']),
        'Estado': _normalizarEstado(ventaData['Estado']),
        'Notas': ventaData['Notas'],
      };

      print('📤 Datos enviados a API: $dataToSend'); // Debug

      final response = await http.post(
        Uri.parse('$baseUrl/ventas'),
        headers: headers,
        body: json.encode(dataToSend),
      );

      print('📥 Status Code: ${response.statusCode}'); // Debug
      print('📥 Response Body: ${response.body}'); // Debug

      final data = json.decode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (data['success'] == true) {
          return data;
        } else {
          throw Exception(data['message'] ?? 'Error al crear venta');
        }
      } else if (response.statusCode == 400) {
        if (data['errors'] != null) {
          final errors = data['errors'] as Map<String, dynamic>;
          final errorMessages = errors.entries
              .map(
                (e) =>
                    '${e.key}: ${e.value is List ? e.value.join(', ') : e.value}',
              )
              .join('\n');
          throw Exception('Errores de validación:\n$errorMessages');
        } else {
          throw Exception(data['message'] ?? 'Datos inválidos.');
        }
      } else if (response.statusCode == 401) {
        throw Exception('No autorizado. Inicia sesión nuevamente.');
      } else if (response.statusCode == 403) {
        throw Exception('Sin permisos para crear ventas.');
      } else {
        throw Exception(data['message'] ?? 'Error al crear venta');
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection refused')) {
        throw Exception('Error de conexión. Verifica el servidor.');
      }
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> updateVenta(
    int idVenta,
    Map<String, dynamic> ventaData,
  ) async {
    try {
      final headers = await _getHeaders();

      final dataToSend = {
        // ✅ CORRECCIÓN: Enviar como String
        'DocumentoCliente': ventaData['NumeroDocumentoCliente']?.toString() ?? '',
        'FechaVenta': ventaData['FechaVenta'],
        'Total': _parseToDouble(ventaData['Total']),
        'MetodoPago': _normalizarMetodoPago(ventaData['MetodoPago']),
        'Estado': _normalizarEstado(ventaData['Estado']),
        'Notas': ventaData['Notas'],
      };

      print('📤 Actualizando venta $idVenta con datos: $dataToSend'); // Debug

      final response = await http.put(
        Uri.parse('$baseUrl/ventas/$idVenta'),
        headers: headers,
        body: json.encode(dataToSend),
      );

      print('📥 Status Code: ${response.statusCode}'); // Debug
      print('📥 Response Body: ${response.body}'); // Debug

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        if (data['success'] == true) {
          return data;
        } else {
          throw Exception(data['message'] ?? 'Error al actualizar venta');
        }
      } else if (response.statusCode == 400) {
        if (data['errors'] != null) {
          final errors = data['errors'] as Map<String, dynamic>;
          final errorMessages = errors.entries
              .map(
                (e) =>
                    '${e.key}: ${e.value is List ? e.value.join(', ') : e.value}',
              )
              .join('\n');
          throw Exception('Errores de validación:\n$errorMessages');
        } else {
          throw Exception(data['message'] ?? 'Datos inválidos.');
        }
      } else if (response.statusCode == 401) {
        throw Exception('No autorizado. Inicia sesión nuevamente.');
      } else if (response.statusCode == 403) {
        throw Exception('Sin permisos para actualizar ventas.');
      } else if (response.statusCode == 404) {
        throw Exception('Venta no encontrada.');
      } else {
        throw Exception(data['message'] ?? 'Error al actualizar venta');
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection refused')) {
        throw Exception('Error de conexión. Verifica el servidor.');
      }
      rethrow;
    }
  }


  static Future<Map<String, dynamic>> deleteVenta(int idVenta) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/ventas/$idVenta'),
        headers: headers,
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        if (data['success'] == true) {
          return data;
        } else {
          throw Exception(data['message'] ?? 'Error al eliminar venta');
        }
      } else if (response.statusCode == 400) {
        throw Exception(data['message'] ?? 'No se puede eliminar.');
      } else if (response.statusCode == 401) {
        throw Exception('No autorizado. Inicia sesión nuevamente.');
      } else if (response.statusCode == 403) {
        throw Exception('Sin permisos para eliminar ventas.');
      } else if (response.statusCode == 404) {
        throw Exception('Venta no encontrada.');
      } else {
        throw Exception(data['message'] ?? 'Error al eliminar venta');
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection refused')) {
        throw Exception('Error de conexión. Verifica el servidor.');
      }
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getVentaById(int idVenta) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/ventas/$idVenta'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          final venta = Map<String, dynamic>.from(data['data']);

          // Normalizar enums al leer
          if (venta.containsKey('MetodoPago')) {
            venta['MetodoPago'] = _desnormalizarMetodoPago(venta['MetodoPago']);
          }
          if (venta.containsKey('Estado')) {
            venta['Estado'] = _desnormalizarEstado(venta['Estado']);
          }

          return venta;
        } else {
          throw Exception(data['message'] ?? 'Error al obtener venta');
        }
      } else if (response.statusCode == 404) {
        throw Exception('Venta no encontrada.');
      } else {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Error al obtener venta');
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection refused')) {
        throw Exception('Error de conexión. Verifica el servidor.');
      }
      throw Exception('Error al obtener venta: ${e.toString()}');
    }
  }

  static double _parseToDouble(dynamic value) {
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    if (value is int) return value.toDouble();
    return 0.0;
  }
}