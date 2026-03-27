import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class CompraService {
  static const String baseUrl = 'https://web-production-d9e15.up.railway.app/api';

  static Future<Map<String, String>> _getHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Obtener todas las compras
  static Future<List<Map<String, dynamic>>> getAllCompras() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/compras'),
        headers: headers,
      );

      debugPrint('📡 Response Status: ${response.statusCode}');
      debugPrint('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true) {
          final List<dynamic> comprasData = data['data'] ?? [];
          return comprasData.map((item) => Map<String, dynamic>.from(item)).toList();
        } else {
          throw Exception(data['message'] ?? 'Error al cargar compras');
        }
      } else if (response.statusCode == 401) {
        throw Exception('No autorizado. Por favor, inicia sesión nuevamente.');
      } else if (response.statusCode == 403) {
        throw Exception('No tienes permisos para ver las compras.');
      } else {
        throw Exception('Error al cargar compras: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error en getAllCompras: $e');
      rethrow;
    }
  }

  // Obtener una compra por ID
  static Future<Map<String, dynamic>> getCompraById(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/compras/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true) {
          return Map<String, dynamic>.from(data['data']);
        } else {
          throw Exception(data['message'] ?? 'Error al obtener la compra');
        }
      } else if (response.statusCode == 404) {
        throw Exception('Compra no encontrada');
      } else {
        throw Exception('Error al obtener la compra: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error en getCompraById: $e');
      rethrow;
    }
  }

  // Crear una nueva compra
  static Future<Map<String, dynamic>> createCompra(Map<String, dynamic> compraData) async {
    try {
      final headers = await _getHeaders();
      
      debugPrint('📤 Creando compra: $compraData');
      
      final response = await http.post(
        Uri.parse('$baseUrl/compras'),
        headers: headers,
        body: json.encode(compraData),
      );

      debugPrint('📡 Response Status: ${response.statusCode}');
      debugPrint('📦 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        
        if (data['success'] == true) {
          return Map<String, dynamic>.from(data['data']);
        } else {
          throw Exception(data['message'] ?? 'Error al crear la compra');
        }
      } else if (response.statusCode == 400) {
        final data = json.decode(response.body);
        
        // Manejar errores de validación
        if (data['errors'] != null) {
          final errors = data['errors'] as Map<String, dynamic>;
          final errorMessages = errors.values
              .map((e) => e is List ? e.join(', ') : e.toString())
              .join(', ');
          throw Exception('Errores de validación: $errorMessages');
        } else {
          throw Exception(data['message'] ?? 'Datos inválidos. Verifica los campos.');
        }
      } else if (response.statusCode == 401) {
        throw Exception('No autorizado. Por favor, inicia sesión nuevamente.');
      } else if (response.statusCode == 403) {
        throw Exception('No tienes permisos para crear compras.');
      } else {
        throw Exception('Error al crear compra: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error en createCompra: $e');
      rethrow;
    }
  }

  // Actualizar una compra
  static Future<Map<String, dynamic>> updateCompra(int id, Map<String, dynamic> compraData) async {
    try {
      final headers = await _getHeaders();
      
      debugPrint('📤 Actualizando compra $id: $compraData');
      
      final response = await http.put(
        Uri.parse('$baseUrl/compras/$id'),
        headers: headers,
        body: json.encode(compraData),
      );

      debugPrint('📡 Response Status: ${response.statusCode}');
      debugPrint('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true) {
          return Map<String, dynamic>.from(data['data']);
        } else {
          throw Exception(data['message'] ?? 'Error al actualizar la compra');
        }
      } else if (response.statusCode == 400) {
        final data = json.decode(response.body);
        
        if (data['errors'] != null) {
          final errors = data['errors'] as Map<String, dynamic>;
          final errorMessages = errors.values
              .map((e) => e is List ? e.join(', ') : e.toString())
              .join(', ');
          throw Exception('Errores de validación: $errorMessages');
        } else {
          throw Exception(data['message'] ?? 'Datos inválidos.');
        }
      } else if (response.statusCode == 401) {
        throw Exception('No autorizado. Por favor, inicia sesión nuevamente.');
      } else if (response.statusCode == 403) {
        throw Exception('No tienes permisos para actualizar compras.');
      } else if (response.statusCode == 404) {
        throw Exception('Compra no encontrada.');
      } else {
        throw Exception('Error al actualizar compra: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error en updateCompra: $e');
      rethrow;
    }
  }

  // Eliminar una compra
  static Future<void> deleteCompra(int id) async {
    try {
      final headers = await _getHeaders();
      
      debugPrint('🗑️ Eliminando compra $id');
      
      final response = await http.delete(
        Uri.parse('$baseUrl/compras/$id'),
        headers: headers,
      );

      debugPrint('📡 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] != true) {
          throw Exception(data['message'] ?? 'Error al eliminar la compra');
        }
      } else if (response.statusCode == 400) {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'No se puede eliminar la compra.');
      } else if (response.statusCode == 401) {
        throw Exception('No autorizado. Por favor, inicia sesión nuevamente.');
      } else if (response.statusCode == 403) {
        throw Exception('No tienes permisos para eliminar compras.');
      } else if (response.statusCode == 404) {
        throw Exception('Compra no encontrada.');
      } else {
        throw Exception('Error al eliminar compra: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error en deleteCompra: $e');
      rethrow;
    }
  }
}