import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'auth_service.dart';

const String _apiUrl = 'https://web-production-d9e15.up.railway.app/api';

class ProductoService {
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
      throw Exception('Producto no encontrado.');
    }

    if (response.statusCode >= 400) {
      try {
        final data = json.decode(response.body);
        
        // Manejar errores de validación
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

  /// Obtener todos los productos
  static Future<List<Map<String, dynamic>>> getAllProductos() async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$_apiUrl/productos');
      
      debugPrint('🌐 GET: $uri');

      final response = await http.get(uri, headers: headers);
      _handleResponse(response);

      final data = json.decode(response.body);
      
      // Si tu API devuelve directamente un array
      if (data is List) {
        debugPrint('✅ Productos recibidos: ${data.length}');
        return data.map((p) => p as Map<String, dynamic>).toList();
      } 
      // Si tiene estructura con "success" o "data"
      else if (data['success'] == true && data['data'] != null) {
        final productos = data['data'] as List;
        debugPrint('✅ Productos recibidos: ${productos.length}');
        return productos.map((p) => p as Map<String, dynamic>).toList();
      } 
      // Si solo tiene "data"
      else if (data['data'] != null) {
        final productos = data['data'] as List;
        debugPrint('✅ Productos recibidos: ${productos.length}');
        return productos.map((p) => p as Map<String, dynamic>).toList();
      }
      
      throw Exception('Formato de respuesta inesperado');
    } catch (e) {
      debugPrint('❌ Error en getAllProductos: $e');
      rethrow;
    }
  }

  /// Obtener producto por ID
  static Future<Map<String, dynamic>> getProductoById(int id) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$_apiUrl/productos/$id');
      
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
      debugPrint('❌ Error en getProductoById: $e');
      rethrow;
    }
  }

  /// Crear nuevo producto
  static Future<Map<String, dynamic>> createProducto(
    Map<String, dynamic> productoData,
  ) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$_apiUrl/productos');
      
      debugPrint('🌐 POST: $uri');
      debugPrint('📤 Data enviada: ${json.encode(productoData)}');

      final response = await http.post(
        uri,
        headers: headers,
        body: json.encode(productoData),
      );

      debugPrint('📥 Respuesta: ${response.body}');
      _handleResponse(response);

      final data = json.decode(response.body);
      
      // Devolver el producto creado
      if (data is Map<String, dynamic>) {
        return data;
      } else if (data['data'] != null) {
        return data['data'] as Map<String, dynamic>;
      }
      
      return data;
    } catch (e) {
      debugPrint('❌ Error en createProducto: $e');
      rethrow;
    }
  }

  /// Actualizar producto
  static Future<Map<String, dynamic>> updateProducto(
    int id,
    Map<String, dynamic> productoData,
  ) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$_apiUrl/productos/$id');
      
      debugPrint('🌐 PUT: $uri');
      debugPrint('📤 Data enviada: ${json.encode(productoData)}');

      final response = await http.put(
        uri,
        headers: headers,
        body: json.encode(productoData),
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
      debugPrint('❌ Error en updateProducto: $e');
      rethrow;
    }
  }

  /// Eliminar producto
  static Future<void> deleteProducto(int id) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$_apiUrl/productos/$id');
      
      debugPrint('🌐 DELETE: $uri');

      final response = await http.delete(uri, headers: headers);
      _handleResponse(response);

      debugPrint('✅ Producto eliminado correctamente');
    } catch (e) {
      debugPrint('❌ Error en deleteProducto: $e');
      rethrow;
    }
  }

  /// Buscar productos por nombre
  static Future<List<Map<String, dynamic>>> searchProductos(
    String query,
  ) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$_apiUrl/productos').replace(
        queryParameters: {'search': query},
      );
      
      debugPrint('🌐 GET: $uri');

      final response = await http.get(uri, headers: headers);
      _handleResponse(response);

      final data = json.decode(response.body);
      
      if (data is List) {
        return data.map((p) => p as Map<String, dynamic>).toList();
      } else if (data['data'] != null) {
        final productos = data['data'] as List;
        return productos.map((p) => p as Map<String, dynamic>).toList();
      }
      
      return [];
    } catch (e) {
      debugPrint('❌ Error en searchProductos: $e');
      rethrow;
    }
  }

  /// Filtrar productos por categoría
  static Future<List<Map<String, dynamic>>> getProductosPorCategoria(
    int idCategoria,
  ) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$_apiUrl/productos').replace(
        queryParameters: {'categoria': idCategoria.toString()},
      );
      
      debugPrint('🌐 GET: $uri');

      final response = await http.get(uri, headers: headers);
      _handleResponse(response);

      final data = json.decode(response.body);
      
      if (data is List) {
        return data.map((p) => p as Map<String, dynamic>).toList();
      } else if (data['data'] != null) {
        final productos = data['data'] as List;
        return productos.map((p) => p as Map<String, dynamic>).toList();
      }
      
      return [];
    } catch (e) {
      debugPrint('❌ Error en getProductosPorCategoria: $e');
      rethrow;
    }
  }

  /// Actualizar stock de un producto
  static Future<void> actualizarStock(int id, int nuevoStock) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$_apiUrl/productos/$id/stock');
      
      debugPrint('🌐 PATCH: $uri');

      final response = await http.patch(
        uri,
        headers: headers,
        body: json.encode({'Stock': nuevoStock}),
      );

      _handleResponse(response);
    } catch (e) {
      debugPrint('❌ Error en actualizarStock: $e');
      rethrow;
    }
  }
}