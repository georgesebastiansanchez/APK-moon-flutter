import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class HttpClientService {
  static const String baseUrl = "https://web-production-d9e15.up.railway.app/api";
  static const Duration timeout = Duration(seconds: 10);

  // ============================================
  //  🔥 GET con token automático
  // ============================================
  static Future<http.Response> get(String endpoint) async {
    final token = await _getToken();
    final url = Uri.parse("$baseUrl$endpoint");

    final response = await http
        .get(url, headers: _headers(token))
        .timeout(timeout);

    return _handleResponse(response);
  }

  // ============================================
  //  🔥 POST con token automático
  // ============================================
  static Future<http.Response> post(String endpoint, Map data) async {
    final token = await _getToken();
    final url = Uri.parse("$baseUrl$endpoint");

    final response = await http
        .post(
          url,
          headers: _headers(token),
          body: jsonEncode(data),
        )
        .timeout(timeout);

    return _handleResponse(response);
  }

  // ============================================
  //  🔥 PUT
  // ============================================
  static Future<http.Response> put(String endpoint, Map data) async {
    final token = await _getToken();
    final url = Uri.parse("$baseUrl$endpoint");

    final response = await http
        .put(
          url,
          headers: _headers(token),
          body: jsonEncode(data),
        )
        .timeout(timeout);

    return _handleResponse(response);
  }

  // ============================================
  //  🔥 DELETE
  // ============================================
  static Future<http.Response> delete(String endpoint) async {
    final token = await _getToken();
    final url = Uri.parse("$baseUrl$endpoint");

    final response = await http
        .delete(url, headers: _headers(token))
        .timeout(timeout);

    return _handleResponse(response);
  }

  // ============================================
  //  ⚙ Headers por defecto (equivalente a axios.create)
  // ============================================
  static Map<String, String> _headers(String? token) {
    return {
      "Content-Type": "application/json",
      "Accept": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  // ============================================
  //  🔐 Obtener token desde SharedPreferences
  // ============================================
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("authToken");
  }

  // ============================================
  //  🚨 Manejo de errores (equivalente al interceptor)
  // ============================================
  static http.Response _handleResponse(http.Response response) {
    if (response.statusCode == 401) {
      _logoutAndRedirect();
    }
    return response;
  }

  // ============================================
  //  🚪 Logout automático si hay error 401 (igual a axios)
  // ============================================
  static Future<void> _logoutAndRedirect() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("authToken");

    // No se puede navegar directo desde un service,
    // pero puedes manejar esto en tu UI.
    print("⚠ Sesión expirada. Redirigir al login.");
  }
}
