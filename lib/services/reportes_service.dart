import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'auth_service.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

const String _apiUrl = 'https://web-production-d9e15.up.railway.app/api';

class ReportesService {
  /// Obtener dashboard de reportes
  static Future<Map<String, dynamic>> getDashboard({
    required DateTime fechaDesde,
    required DateTime fechaHasta,
  }) async {
    try {
      final token = await AuthService.getToken();
      
      if (token == null || token.isEmpty) {
        throw Exception('No hay token de autenticación');
      }

      final uri = Uri.parse('$_apiUrl/reportes/dashboard').replace(
        queryParameters: {
          'fecha_desde': fechaDesde.toIso8601String().split('T')[0],
          'fecha_hasta': fechaHasta.toIso8601String().split('T')[0],
        },
      );

      debugPrint('🌐 GET Dashboard: $uri');
      debugPrint('🔑 Token: ${token.substring(0, 20)}...');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('📡 Status: ${response.statusCode}');
      debugPrint('📡 Body: ${response.body}');

      if (response.statusCode == 401) {
        throw Exception('No autorizado. Sesión expirada.');
      }

      if (response.statusCode == 403) {
        throw Exception('No tienes permisos de administrador para ver reportes.');
      }

      if (response.statusCode >= 400) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Error al cargar dashboard');
      }

      final Map<String, dynamic> data = json.decode(response.body);
      
      if (data['success'] == true) {
        return data['data'] as Map<String, dynamic>;
      } else {
        throw Exception(data['message'] ?? 'Error al cargar datos');
      }
    } catch (e) {
      debugPrint('❌ Error en getDashboard: $e');
      rethrow;
    }
  }

  /// Descargar reporte en PDF
  static Future<void> downloadPDF({
    required DateTime fechaDesde,
    required DateTime fechaHasta,
  }) async {
    try {
      final token = await AuthService.getToken();
      
      if (token == null || token.isEmpty) {
        throw Exception('No hay token de autenticación');
      }

      final uri = Uri.parse('$_apiUrl/reportes/dashboard').replace(
        queryParameters: {
          'fecha_desde': fechaDesde.toIso8601String().split('T')[0],
          'fecha_hasta': fechaHasta.toIso8601String().split('T')[0],
        },
      );

      debugPrint('📥 Descargando reporte PDF...');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // En Flutter, no podemos generar PDF directamente como en web
        // Necesitarías agregar la dependencia 'pdf' para generarlo
        // Por ahora, guardamos los datos como JSON
        
        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/reporte_${DateTime.now().millisecondsSinceEpoch}.json');
        await file.writeAsString(json.encode(data));
        
        debugPrint('✅ Reporte guardado en: ${file.path}');
        
        // TODO: Implementar generación de PDF con el paquete 'pdf'
        // Para una implementación completa, usa:
        // https://pub.dev/packages/pdf
      } else {
        throw Exception('Error al descargar reporte');
      }
    } catch (e) {
      debugPrint('❌ Error descargando PDF: $e');
      rethrow;
    }
  }

  /// Obtener productos más vendidos
  static Future<List<Map<String, dynamic>>> getProductosMasVendidos({
    required DateTime fechaDesde,
    required DateTime fechaHasta,
    int limit = 10,
  }) async {
    try {
      final token = await AuthService.getToken();
      
      final uri = Uri.parse('$_apiUrl/reportes/productos-mas-vendidos').replace(
        queryParameters: {
          'fecha_desde': fechaDesde.toIso8601String().split('T')[0],
          'fecha_hasta': fechaHasta.toIso8601String().split('T')[0],
          'limit': limit.toString(),
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['productos'] ?? []);
      } else {
        throw Exception('Error al cargar productos más vendidos');
      }
    } catch (e) {
      debugPrint('❌ Error: $e');
      rethrow;
    }
  }

  /// Obtener reporte de ventas
  static Future<Map<String, dynamic>> getReporteVentas({
    required DateTime fechaDesde,
    required DateTime fechaHasta,
  }) async {
    try {
      final token = await AuthService.getToken();
      
      final uri = Uri.parse('$_apiUrl/reportes/ventas').replace(
        queryParameters: {
          'fecha_desde': fechaDesde.toIso8601String().split('T')[0],
          'fecha_hasta': fechaHasta.toIso8601String().split('T')[0],
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Error al cargar reporte de ventas');
      }
    } catch (e) {
      debugPrint('❌ Error: $e');
      rethrow;
    }
  }
}