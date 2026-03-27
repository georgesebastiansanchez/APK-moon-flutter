import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class PermisoService {
  static const String baseUrl = 'https://web-production-d9e15.up.railway.app/api';

  static Future<Map<String, String>> _getHeaders() async {
    final token = await AuthService.getToken();
    debugPrint('🔑 Token obtenido: ${token != null ? "✅ Sí" : "❌ No"}');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Obtener todos los permisos (para administradores)
  static Future<List<Map<String, dynamic>>> getAllPermisos() async {
    try {
      final headers = await _getHeaders();
      final url = '$baseUrl/permisos';
      
      debugPrint('📡 GET $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Timeout: El servidor no responde. Verifica que Laravel esté corriendo (php artisan serve)');
        },
      );

      debugPrint('📡 Response Status: ${response.statusCode}');
      debugPrint('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        List<dynamic> permisosData;
        
        if (data is List) {
          permisosData = data;
        } else if (data is Map) {
          permisosData = data['data'] ?? data['permisos'] ?? [];
        } else {
          permisosData = [];
        }

        return permisosData
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        throw Exception('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else if (response.statusCode == 403) {
        throw Exception('No tienes permisos para ver todos los permisos');
      } else {
        throw Exception('Error al cargar permisos: ${response.statusCode}');
      }
    } on http.ClientException catch (e) {
      debugPrint('❌ ClientException: $e');
      throw Exception('Error de conexión: Verifica que Laravel esté corriendo (php artisan serve)');
    } catch (e) {
      debugPrint('❌ Error en getAllPermisos: $e');
      rethrow;
    }
  }

  // Obtener los permisos del usuario actual
  static Future<List<Map<String, dynamic>>> getMisPermisos() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/permisos/mis-permisos'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));

      debugPrint('📡 Response Status: ${response.statusCode}');
      debugPrint('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        List<dynamic> permisosData;
        
        if (data is List) {
          permisosData = data;
        } else if (data is Map) {
          if (data['success'] == true || data['success'] == 1) {
            permisosData = data['data'] ?? data['permisos'] ?? [];
          } else if (data.containsKey('permisos')) {
            permisosData = data['permisos'];
          } else if (data.containsKey('data')) {
            permisosData = data['data'];
          } else {
            permisosData = [];
          }
        } else {
          permisosData = [];
        }

        return permisosData
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        throw Exception('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else {
        throw Exception('Error al cargar permisos: ${response.statusCode}');
      }
    } on http.ClientException catch (e) {
      debugPrint('❌ ClientException: $e');
      throw Exception('Error de conexión: Verifica que Laravel esté corriendo');
    } catch (e) {
      debugPrint('❌ Error en getMisPermisos: $e');
      rethrow;
    }
  }

  // Obtener permisos de un usuario específico
  static Future<List<Map<String, dynamic>>> getPermisosByUsuario(
      String numeroDocumento) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/permisos/usuario/$numeroDocumento'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        List<dynamic> permisosData;
        
        if (data is List) {
          permisosData = data;
        } else if (data is Map) {
          permisosData = data['data'] ?? data['permisos'] ?? [];
        } else {
          permisosData = [];
        }

        return permisosData
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      } else if (response.statusCode == 404) {
        throw Exception('Usuario no encontrado');
      } else {
        throw Exception('Error al cargar permisos del usuario');
      }
    } on http.ClientException catch (e) {
      debugPrint('❌ ClientException: $e');
      throw Exception('Error de conexión: Verifica que Laravel esté corriendo');
    } catch (e) {
      debugPrint('❌ Error en getPermisosByUsuario: $e');
      rethrow;
    }
  }

  // Solicitar permiso a un módulo
  static Future<Map<String, dynamic>> solicitarPermiso(int idModulo) async {
    try {
      final headers = await _getHeaders();
      
      final permisoData = {
        'IdModulo': idModulo,
        'TieneAcceso': 0,
      };

      debugPrint('📤 Solicitando permiso: $permisoData');
      
      final response = await http.post(
        Uri.parse('$baseUrl/permisos/solicitar'),
        headers: headers,
        body: json.encode(permisoData),
      ).timeout(const Duration(seconds: 10));

      debugPrint('📡 Response Status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        
        if (data['success'] == true || data['success'] == 1) {
          return Map<String, dynamic>.from(data);
        } else {
          throw Exception(data['message'] ?? 'Error al solicitar permiso');
        }
      } else if (response.statusCode == 400) {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Solicitud inválida');
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        throw Exception('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else {
        throw Exception('Error al solicitar permiso: ${response.statusCode}');
      }
    } on http.ClientException catch (e) {
      debugPrint('❌ ClientException: $e');
      throw Exception('Error de conexión: Verifica que Laravel esté corriendo');
    } catch (e) {
      debugPrint('❌ Error en solicitarPermiso: $e');
      rethrow;
    }
  }

  // Actualizar permiso (aprobar/denegar)
  static Future<Map<String, dynamic>> updatePermiso(
      int idPermiso, Map<String, dynamic> permisoData) async {
    try {
      final headers = await _getHeaders();
      
      debugPrint('📤 Actualizando permiso $idPermiso: $permisoData');
      
      final response = await http.put(
        Uri.parse('$baseUrl/permisos/$idPermiso'),
        headers: headers,
        body: json.encode(permisoData),
      ).timeout(const Duration(seconds: 10));

      debugPrint('📡 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true || data['success'] == 1) {
          return Map<String, dynamic>.from(data);
        } else {
          throw Exception(data['message'] ?? 'Error al actualizar permiso');
        }
      } else if (response.statusCode == 403) {
        throw Exception('No tienes permisos para actualizar permisos');
      } else if (response.statusCode == 404) {
        throw Exception('Permiso no encontrado');
      } else {
        throw Exception('Error al actualizar permiso: ${response.statusCode}');
      }
    } on http.ClientException catch (e) {
      debugPrint('❌ ClientException: $e');
      throw Exception('Error de conexión: Verifica que Laravel esté corriendo');
    } catch (e) {
      debugPrint('❌ Error en updatePermiso: $e');
      rethrow;
    }
  }

  // Aprobar permiso
  static Future<Map<String, dynamic>> aprobarPermiso(int idPermiso) async {
    return updatePermiso(idPermiso, {'TieneAcceso': 1});
  }

  // Denegar permiso
  static Future<Map<String, dynamic>> denegarPermiso(int idPermiso) async {
    return updatePermiso(idPermiso, {'TieneAcceso': 0});
  }

  // Revocar permiso usando NumeroDocumento e IdModulo
  static Future<void> revocarPermiso(String numeroDocumento, int idModulo) async {
    try {
      final headers = await _getHeaders();
      final url = '$baseUrl/permisos/revocar/$numeroDocumento/$idModulo';
      
      debugPrint('🗑️ Revocando permiso:');
      debugPrint('   URL: $url');
      debugPrint('   NumeroDocumento: $numeroDocumento');
      debugPrint('   IdModulo: $idModulo');
      
      final response = await http.delete(
        Uri.parse(url),
        headers: headers,
      ).timeout(const Duration(seconds: 10));

      debugPrint('📡 Response Status: ${response.statusCode}');
      debugPrint('📦 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        debugPrint('✅ Permiso revocado exitosamente');
        return;
      } else {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Error al revocar permiso');
      }
    } on http.ClientException catch (e) {
      debugPrint('❌ ClientException: $e');
      throw Exception('Error de conexión: Verifica que Laravel esté corriendo');
    } catch (e) {
      debugPrint('❌ Error en revocarPermiso: $e');
      rethrow;
    }
  }

  // Verificar si el usuario tiene acceso a un módulo específico
  static Future<bool> tieneAccesoModulo(int idModulo) async {
    try {
      final permisos = await getMisPermisos();
      
      final permiso = permisos.firstWhere(
        (p) => p['IdModulo'] == idModulo,
        orElse: () => {},
      );

      if (permiso.isEmpty) return false;
      
      final tieneAcceso = permiso['TieneAcceso'];
      return tieneAcceso == true || tieneAcceso == 1;
    } catch (e) {
      debugPrint('❌ Error verificando acceso: $e');
      return false;
    }
  }
}