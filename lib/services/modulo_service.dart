import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class ModuloService {
  static const String baseUrl = 'https://web-production-d9e15.up.railway.app/api';

  static Future<Map<String, String>> _getHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Obtener todos los módulos
  static Future<List<Map<String, dynamic>>> getAllModulos() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/modulos'),
        headers: headers,
      );

      debugPrint('📡 Response Status: ${response.statusCode}');
      debugPrint('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Manejar múltiples formatos posibles
        List<dynamic> modulosData;
        
        if (data is List) {
          modulosData = data;
        } else if (data is Map) {
          if (data['success'] == true || data['success'] == 1) {
            modulosData = data['data'] ?? data['modulos'] ?? [];
          } else if (data.containsKey('data')) {
            modulosData = data['data'];
          } else if (data.containsKey('modulos')) {
            modulosData = data['modulos'];
          } else {
            modulosData = [];
          }
        } else {
          modulosData = [];
        }

        return modulosData
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      } else if (response.statusCode == 401) {
        // Token inválido o expirado
        await AuthService.logout();
        throw Exception('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else {
        throw Exception('Error al cargar módulos: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error en getAllModulos: $e');
      rethrow;
    }
  }

  // Obtener un módulo por ID
  static Future<Map<String, dynamic>> getModuloById(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/modulos/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true || data['success'] == 1) {
          return Map<String, dynamic>.from(data['data']);
        } else {
          return Map<String, dynamic>.from(data);
        }
      } else if (response.statusCode == 404) {
        throw Exception('Módulo no encontrado');
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        throw Exception('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else {
        throw Exception('Error al obtener el módulo: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error en getModuloById: $e');
      rethrow;
    }
  }

  // Crear un nuevo módulo (solo para administradores)
  static Future<Map<String, dynamic>> createModulo(
      Map<String, dynamic> moduloData) async {
    try {
      final headers = await _getHeaders();
      
      debugPrint('📤 Creando módulo: $moduloData');
      
      final response = await http.post(
        Uri.parse('$baseUrl/modulos'),
        headers: headers,
        body: json.encode(moduloData),
      );

      debugPrint('📡 Response Status: ${response.statusCode}');
      debugPrint('📦 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        
        if (data['success'] == true || data['success'] == 1) {
          return Map<String, dynamic>.from(data['data']);
        } else {
          throw Exception(data['message'] ?? 'Error al crear el módulo');
        }
      } else if (response.statusCode == 400) {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Datos inválidos');
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        throw Exception('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else if (response.statusCode == 403) {
        throw Exception('No tienes permisos para crear módulos');
      } else {
        throw Exception('Error al crear módulo: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error en createModulo: $e');
      rethrow;
    }
  }

  // Actualizar un módulo
  static Future<Map<String, dynamic>> updateModulo(
      int id, Map<String, dynamic> moduloData) async {
    try {
      final headers = await _getHeaders();
      
      debugPrint('📤 Actualizando módulo $id: $moduloData');
      
      final response = await http.put(
        Uri.parse('$baseUrl/modulos/$id'),
        headers: headers,
        body: json.encode(moduloData),
      );

      debugPrint('📡 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true || data['success'] == 1) {
          return Map<String, dynamic>.from(data['data']);
        } else {
          throw Exception(data['message'] ?? 'Error al actualizar el módulo');
        }
      } else if (response.statusCode == 404) {
        throw Exception('Módulo no encontrado');
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        throw Exception('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else {
        throw Exception('Error al actualizar módulo: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error en updateModulo: $e');
      rethrow;
    }
  }

  // Eliminar un módulo
  static Future<void> deleteModulo(int id) async {
    try {
      final headers = await _getHeaders();
      
      debugPrint('🗑️ Eliminando módulo $id');
      
      final response = await http.delete(
        Uri.parse('$baseUrl/modulos/$id'),
        headers: headers,
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Error al eliminar el módulo');
      }
    } catch (e) {
      debugPrint('❌ Error en deleteModulo: $e');
      rethrow;
    }
  }
}