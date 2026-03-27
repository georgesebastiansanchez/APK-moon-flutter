import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'auth_service.dart';

const String _apiUrl = 'https://web-production-d9e15.up.railway.app/api';

class ProveedorService {
  /// Obtener headers con autenticación
  static Future<Map<String, String>> _getHeaders() async {
    final token = await AuthService.getToken();
    
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Manejar respuesta HTTP
  static void _handleResponse(http.Response response) {
    debugPrint('📡 Status: ${response.statusCode}');
    debugPrint('📡 Body: ${response.body}');

    if (response.statusCode == 401) {
      throw Exception('No autorizado. Por favor, inicia sesión nuevamente.');
    }

    if (response.statusCode == 403) {
      throw Exception('No tienes permisos para realizar esta acción.');
    }

    if (response.statusCode == 404) {
      throw Exception('Proveedor no encontrado.');
    }

    if (response.statusCode >= 400) {
      try {
        final data = json.decode(response.body);
        
        if (data['errors'] != null) {
          final errors = data['errors'] as Map<String, dynamic>;
          final errorMessages = errors.values
              .expand((e) => e as List)
              .join(', ');
          throw Exception('Errores de validación: $errorMessages');
        }
        
        throw Exception(data['message'] ?? 'Error en la operación');
      } catch (e) {
        if (e is Exception) rethrow;
        throw Exception('Error del servidor: ${response.statusCode}');
      }
    }
  }

  /// Obtener todos los proveedores
  static Future<List<Map<String, dynamic>>> getAllProveedores() async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$_apiUrl/proveedores');
      
      debugPrint('🌐 GET: $uri');

      final response = await http.get(uri, headers: headers);
      _handleResponse(response);

      final data = json.decode(response.body);
      
      if (data is List) {
        debugPrint('✅ Proveedores recibidos: ${data.length}');
        return data.map((p) => p as Map<String, dynamic>).toList();
      } 
      else if (data['success'] == true && data['data'] != null) {
        final proveedores = data['data'] as List;
        debugPrint('✅ Proveedores recibidos: ${proveedores.length}');
        return proveedores.map((p) => p as Map<String, dynamic>).toList();
      } 
      else if (data['data'] != null) {
        final proveedores = data['data'] as List;
        debugPrint('✅ Proveedores recibidos: ${proveedores.length}');
        return proveedores.map((p) => p as Map<String, dynamic>).toList();
      }
      
      throw Exception('Formato de respuesta inesperado');
    } catch (e) {
      debugPrint('❌ Error en getAllProveedores: $e');
      rethrow;
    }
  }

  /// Obtener proveedor por ID
  static Future<Map<String, dynamic>> getProveedorById(int id) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$_apiUrl/proveedores/$id');
      
      debugPrint('🌐 GET: $uri');

      final response = await http.get(uri, headers: headers);
      _handleResponse(response);

      final data = json.decode(response.body);
      
      if (data is Map<String, dynamic>) {
        return data;
      } else if (data['data'] != null) {
        return data['data'] as Map<String, dynamic>;
      }
      
      throw Exception('Formato de respuesta inesperado');
    } catch (e) {
      debugPrint('❌ Error en getProveedorById: $e');
      rethrow;
    }
  }

  /// Crear nuevo proveedor
  static Future<Map<String, dynamic>> createProveedor(
    Map<String, dynamic> proveedorData,
  ) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$_apiUrl/proveedores');
      
      debugPrint('🌐 POST: $uri');
      debugPrint('📤 Data enviada: ${json.encode(proveedorData)}');

      final response = await http.post(
        uri,
        headers: headers,
        body: json.encode(proveedorData),
      );

      debugPrint('📥 Respuesta: ${response.body}');
      _handleResponse(response);

      final data = json.decode(response.body);
      
      if (data is Map<String, dynamic>) {
        return data;
      } else if (data['data'] != null) {
        return data['data'] as Map<String, dynamic>;
      }
      
      return data;
    } catch (e) {
      debugPrint('❌ Error en createProveedor: $e');
      rethrow;
    }
  }

  /// Actualizar proveedor
  static Future<Map<String, dynamic>> updateProveedor(
    int id,
    Map<String, dynamic> proveedorData,
  ) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$_apiUrl/proveedores/$id');
      
      debugPrint('🌐 PUT: $uri');
      debugPrint('📤 Data enviada: ${json.encode(proveedorData)}');

      final response = await http.put(
        uri,
        headers: headers,
        body: json.encode(proveedorData),
      );

      debugPrint('📥 Respuesta: ${response.body}');
      _handleResponse(response);

      final data = json.decode(response.body);
      
      if (data is Map<String, dynamic>) {
        return data;
      } else if (data['data'] != null) {
        return data['data'] as Map<String, dynamic>;
      }
      
      return data;
    } catch (e) {
      debugPrint('❌ Error en updateProveedor: $e');
      rethrow;
    }
  }

  /// Eliminar proveedor
  static Future<void> deleteProveedor(int id) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$_apiUrl/proveedores/$id');
      
      debugPrint('🌐 DELETE: $uri');

      final response = await http.delete(uri, headers: headers);
      _handleResponse(response);

      debugPrint('✅ Proveedor eliminado correctamente');
    } catch (e) {
      debugPrint('❌ Error en deleteProveedor: $e');
      rethrow;
    }
  }

  /// Buscar proveedores por nombre
  static Future<List<Map<String, dynamic>>> searchProveedores(
    String query,
  ) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$_apiUrl/proveedores').replace(
        queryParameters: {'search': query},
      );
      
      debugPrint('🌐 GET: $uri');

      final response = await http.get(uri, headers: headers);
      _handleResponse(response);

      final data = json.decode(response.body);
      
      if (data is List) {
        return data.map((p) => p as Map<String, dynamic>).toList();
      } else if (data['data'] != null) {
        final proveedores = data['data'] as List;
        return proveedores.map((p) => p as Map<String, dynamic>).toList();
      }
      
      return [];
    } catch (e) {
      debugPrint('❌ Error en searchProveedores: $e');
      rethrow;
    }
  }
}