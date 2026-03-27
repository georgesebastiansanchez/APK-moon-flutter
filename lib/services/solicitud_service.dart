import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class SolicitudService {
  static const String baseUrl = 'https://web-production-d9e15.up.railway.app/api';

  static Future<Map<String, String>> _getHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ==================== MÉTODOS DE USUARIO ====================

  // Obtener las solicitudes del usuario actual
  static Future<List<Map<String, dynamic>>> getMisSolicitudes() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/solicitudes/mis-solicitudes'),
        headers: headers,
      );

      debugPrint('📡 getMisSolicitudes Status: ${response.statusCode}');
      debugPrint('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        List<dynamic> solicitudesData;
        
        if (data is List) {
          solicitudesData = data;
        } else if (data is Map) {
          if (data['success'] == true || data['success'] == 1) {
            solicitudesData = data['data'] ?? data['solicitudes'] ?? [];
          } else if (data.containsKey('solicitudes')) {
            solicitudesData = data['solicitudes'];
          } else if (data.containsKey('data')) {
            solicitudesData = data['data'];
          } else {
            solicitudesData = [];
          }
        } else {
          solicitudesData = [];
        }

        return solicitudesData
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        throw Exception('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else {
        throw Exception('Error al cargar solicitudes: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error en getMisSolicitudes: $e');
      rethrow;
    }
  }

  // Crear una nueva solicitud de permiso
  static Future<Map<String, dynamic>> crearSolicitud(
    int idModulo,
    String justificacion,
  ) async {
    try {
      final headers = await _getHeaders();
      
      final solicitudData = {
        'IdModulo': idModulo,
        'Justificacion': justificacion,
      };

      debugPrint('📤 Creando solicitud: $solicitudData');
      
      final response = await http.post(
        Uri.parse('$baseUrl/solicitudes'),
        headers: headers,
        body: json.encode(solicitudData),
      );

      debugPrint('📡 Response Status: ${response.statusCode}');
      debugPrint('📦 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        
        if (data['success'] == true || data['success'] == 1) {
          return Map<String, dynamic>.from(data);
        } else {
          throw Exception(data['message'] ?? 'Error al crear la solicitud');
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
          throw Exception(data['message'] ?? 'Datos inválidos');
        }
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        throw Exception('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else if (response.statusCode == 409) {
        throw Exception('Ya tienes una solicitud pendiente para este módulo');
      } else {
        throw Exception('Error al crear solicitud: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error en crearSolicitud: $e');
      rethrow;
    }
  }

  // Cancelar una solicitud pendiente (usuario)
  static Future<void> cancelarSolicitud(int idSolicitud) async {
    try {
      final headers = await _getHeaders();
      
      debugPrint('🗑️ Cancelando solicitud $idSolicitud');
      
      final response = await http.delete(
        Uri.parse('$baseUrl/solicitudes/$idSolicitud'),
        headers: headers,
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Error al cancelar la solicitud');
      }
    } catch (e) {
      debugPrint('❌ Error en cancelarSolicitud: $e');
      rethrow;
    }
  }

  // Obtener historial de solicitudes del usuario actual
  static Future<List<Map<String, dynamic>>> getMiHistorial() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/solicitudes/mi-historial'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        List<dynamic> solicitudesData;
        
        if (data is List) {
          solicitudesData = data;
        } else if (data is Map) {
          solicitudesData = data['data'] ?? data['solicitudes'] ?? [];
        } else {
          solicitudesData = [];
        }

        return solicitudesData
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      } else {
        throw Exception('Error al cargar historial');
      }
    } catch (e) {
      debugPrint('❌ Error en getMiHistorial: $e');
      rethrow;
    }
  }

  // ==================== MÉTODOS DE ADMINISTRADOR ====================

  // Obtener TODAS las solicitudes (solo admin)
  static Future<List<Map<String, dynamic>>> getAllSolicitudes() async {
    try {
      final headers = await _getHeaders();
      
      debugPrint('🔍 Solicitando todas las solicitudes...');
      debugPrint('🔗 URL: $baseUrl/solicitudes/todas');
      
      final response = await http.get(
        Uri.parse('$baseUrl/solicitudes/todas'),
        headers: headers,
      );

      debugPrint('📡 getAllSolicitudes Status: ${response.statusCode}');
      debugPrint('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        List<dynamic> solicitudesData;
        
        if (data is List) {
          solicitudesData = data;
        } else if (data is Map) {
          solicitudesData = data['data'] ?? data['solicitudes'] ?? [];
        } else {
          solicitudesData = [];
        }

        debugPrint('✅ Solicitudes obtenidas: ${solicitudesData.length}');
        return solicitudesData
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        throw Exception('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else if (response.statusCode == 403) {
        throw Exception('No tienes permisos para ver todas las solicitudes');
      } else if (response.statusCode == 405) {
        throw Exception('Método no permitido. Verifica que seas administrador.');
      } else {
        throw Exception('Error al cargar solicitudes: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error en getAllSolicitudes: $e');
      rethrow;
    }
  }

  // Obtener todas las solicitudes pendientes (para admin)
  static Future<List<Map<String, dynamic>>> getSolicitudesPendientes() async {
    try {
      final headers = await _getHeaders();
      
      debugPrint('🔍 Solicitando solicitudes pendientes...');
      
      final response = await http.get(
        Uri.parse('$baseUrl/solicitudes/pendientes'),
        headers: headers,
      );

      debugPrint('📡 getSolicitudesPendientes Status: ${response.statusCode}');
      debugPrint('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        List<dynamic> solicitudesData;
        
        if (data is List) {
          solicitudesData = data;
        } else if (data is Map) {
          solicitudesData = data['data'] ?? data['solicitudes'] ?? [];
        } else {
          solicitudesData = [];
        }

        return solicitudesData
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        throw Exception('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else if (response.statusCode == 403) {
        throw Exception('No tienes permisos para ver las solicitudes pendientes');
      } else {
        throw Exception('Error al cargar solicitudes: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error en getSolicitudesPendientes: $e');
      rethrow;
    }
  }

  // Aprobar una solicitud (solo admin)
  static Future<Map<String, dynamic>> aprobarSolicitud(int idSolicitud) async {
    try {
      final headers = await _getHeaders();
      
      debugPrint('✅ Aprobando solicitud $idSolicitud');
      debugPrint('🔗 URL: $baseUrl/solicitudes/$idSolicitud/responder');
      
      final response = await http.put(
        Uri.parse('$baseUrl/solicitudes/$idSolicitud/responder'),
        headers: headers,
        body: json.encode({
          'Estado': 'aprobada',
        }),
      );

      debugPrint('📡 aprobarSolicitud Status: ${response.statusCode}');
      debugPrint('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true || data['success'] == 1) {
          return Map<String, dynamic>.from(data);
        } else {
          throw Exception(data['message'] ?? 'Error al aprobar solicitud');
        }
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        throw Exception('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else if (response.statusCode == 403) {
        throw Exception('No tienes permisos para aprobar solicitudes');
      } else if (response.statusCode == 404) {
        throw Exception('Solicitud no encontrada');
      } else if (response.statusCode == 405) {
        throw Exception('Método no permitido. Verifica que seas administrador.');
      } else {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Error al aprobar solicitud');
      }
    } catch (e) {
      debugPrint('❌ Error en aprobarSolicitud: $e');
      rethrow;
    }
  }

  // Rechazar una solicitud (solo admin)
  static Future<Map<String, dynamic>> rechazarSolicitud(
    int idSolicitud,
    String motivoRechazo,
  ) async {
    try {
      final headers = await _getHeaders();
      
      debugPrint('❌ Rechazando solicitud $idSolicitud: $motivoRechazo');
      debugPrint('🔗 URL: $baseUrl/solicitudes/$idSolicitud/responder');
      
      final response = await http.put(
        Uri.parse('$baseUrl/solicitudes/$idSolicitud/responder'),
        headers: headers,
        body: json.encode({
          'Estado': 'rechazada',
          'ComentarioAdmin': motivoRechazo,
        }),
      );

      debugPrint('📡 rechazarSolicitud Status: ${response.statusCode}');
      debugPrint('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true || data['success'] == 1) {
          return Map<String, dynamic>.from(data);
        } else {
          throw Exception(data['message'] ?? 'Error al rechazar solicitud');
        }
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        throw Exception('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else if (response.statusCode == 403) {
        throw Exception('No tienes permisos para rechazar solicitudes');
      } else if (response.statusCode == 404) {
        throw Exception('Solicitud no encontrada');
      } else if (response.statusCode == 405) {
        throw Exception('Método no permitido. Verifica que seas administrador.');
      } else {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Error al rechazar solicitud');
      }
    } catch (e) {
      debugPrint('❌ Error en rechazarSolicitud: $e');
      rethrow;
    }
  }

  // Responder a una solicitud (aprobar/rechazar) - Solo admin (método genérico)
  static Future<Map<String, dynamic>> responderSolicitud(
    int idSolicitud,
    String estado, // 'aprobada' o 'rechazada'
    String? comentarioAdmin,
  ) async {
    try {
      final headers = await _getHeaders();
      
      final responseData = {
        'Estado': estado,
        if (comentarioAdmin != null && comentarioAdmin.isNotEmpty)
          'ComentarioAdmin': comentarioAdmin,
      };

      debugPrint('📤 Respondiendo solicitud $idSolicitud: $responseData');
      debugPrint('🔗 URL: $baseUrl/solicitudes/$idSolicitud/responder');
      
      final response = await http.put(
        Uri.parse('$baseUrl/solicitudes/$idSolicitud/responder'),
        headers: headers,
        body: json.encode(responseData),
      );

      debugPrint('📡 responderSolicitud Status: ${response.statusCode}');
      debugPrint('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true || data['success'] == 1) {
          return Map<String, dynamic>.from(data);
        } else {
          throw Exception(data['message'] ?? 'Error al responder solicitud');
        }
      } else if (response.statusCode == 400) {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Estado inválido');
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        throw Exception('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else if (response.statusCode == 403) {
        throw Exception('No tienes permisos para responder solicitudes');
      } else if (response.statusCode == 404) {
        throw Exception('Solicitud no encontrada');
      } else if (response.statusCode == 405) {
        throw Exception('Método no permitido. Verifica que seas administrador.');
      } else {
        throw Exception('Error al responder solicitud: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error en responderSolicitud: $e');
      rethrow;
    }
  }

  // Obtener una solicitud específica
  static Future<Map<String, dynamic>> getSolicitudById(int idSolicitud) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/solicitudes/$idSolicitud'),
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
        throw Exception('Solicitud no encontrada');
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        throw Exception('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else {
        throw Exception('Error al obtener la solicitud: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error en getSolicitudById: $e');
      rethrow;
    }
  }

  // Obtener solicitudes por usuario (para admin)
  static Future<List<Map<String, dynamic>>> getSolicitudesByUsuario(
      String numeroDocumento) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/solicitudes/usuario/$numeroDocumento'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        List<dynamic> solicitudesData;
        
        if (data is List) {
          solicitudesData = data;
        } else if (data is Map) {
          solicitudesData = data['data'] ?? data['solicitudes'] ?? [];
        } else {
          solicitudesData = [];
        }

        return solicitudesData
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      } else if (response.statusCode == 404) {
        throw Exception('Usuario no encontrado');
      } else {
        throw Exception('Error al cargar solicitudes del usuario');
      }
    } catch (e) {
      debugPrint('❌ Error en getSolicitudesByUsuario: $e');
      rethrow;
    }
  }
}