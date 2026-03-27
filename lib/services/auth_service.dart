import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

// 🔗 URL Base de la API
const String _apiUrl = 'https://web-production-d9e15.up.railway.app/api';

class AuthService {
  static const String _authTokenKey = 'authToken';
  static const String _userRoleKey = 'userRole';
  static const String _userDataKey = 'userData';
  static const String _userPermisosKey = 'userPermisos';

  // =========================================================================
  // 🛠 UTILIDADES HTTP & HEADERS
  // =========================================================================

  /// RE-AGREGADO: Método esencial para que tus otros servicios no den error
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_authTokenKey);
  }

  static Future<Map<String, String>> _getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<http.Response> _get(String endpoint) async {
    final headers = await _getHeaders();
    final response = await http.get(Uri.parse('$_apiUrl$endpoint'), headers: headers);
    return _handleResponse(response);
  }

  static Future<http.Response> _post(String endpoint, Map<String, dynamic> data) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$_apiUrl$endpoint'),
      headers: headers,
      body: json.encode(data),
    );
    return _handleResponse(response);
  }

  static http.Response _handleResponse(http.Response response) {
    if (response.statusCode == 401) {
      logout();
      throw const AuthException('Sesión expirada.');
    }
    if (response.statusCode >= 400) {
      try {
        final errorData = json.decode(response.body);
        throw HttpException(errorData['message'] ?? 'Error del servidor');
      } catch (_) {
        throw HttpException('Error ${response.statusCode}');
      }
    }
    return response;
  }

  // =========================================================================
  // 🔐 AUTENTICACIÓN
  // =========================================================================

  /// Normaliza las llaves a minúsculas para que la UI no falle por cambios de la API
  static Map<String, dynamic> _normalizeUserData(Map<String, dynamic> rawData) {
    return rawData.map((key, value) => MapEntry(key.toLowerCase(), value));
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _post('/login', {'email': email, 'password': password});
      final data = json.decode(response.body);

      final String token = data['token'];
      final Map<String, dynamic> user = _normalizeUserData(data['user']);
      String normalizedRole = _determineRole(user);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_authTokenKey, token);
      await prefs.setString(_userRoleKey, normalizedRole);
      await prefs.setString(_userDataKey, json.encode(user));

      // ignore: invalid_return_type_for_catch_error
      fetchPermisos().catchError((e) => debugPrint('Error permisos: $e'));

      return {'token': token, 'user': user, 'role': normalizedRole};
    } catch (e) {
      rethrow;
    }
  }

  static String _determineRole(Map<String, dynamic> user) {
    // Busca en llaves ya normalizadas
    String role = (user['role'] ?? user['idrol'] ?? user['tipo'] ?? 'user').toString().toLowerCase();
    if (role.contains('admin')) return 'admin';
    return 'user';
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    // En lugar de clear(), eliminamos llaves específicas por si usas SharedPreferences para otras cosas
    await prefs.remove(_authTokenKey);
    await prefs.remove(_userRoleKey);
    await prefs.remove(_userDataKey);
    await prefs.remove(_userPermisosKey);
  }

  // =========================================================================
  // ✅ GETTERS DE DATOS
  // =========================================================================

  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_userDataKey);
    return data != null ? json.decode(data) : null;
  }

  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userRoleKey);
  }

  static Future<bool> isAuthenticated() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // =========================================================================
  // 🟢 PERMISOS
  // =========================================================================

  static Future<List<String>> fetchPermisos() async {
    try {
      final response = await _get('/permisos/mis-permisos');
      final data = json.decode(response.body);
      final List<String> permisos = List<String>.from(data['permisos'] ?? []);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userPermisosKey, json.encode(permisos));
      return permisos;
    } catch (e) {
      return [];
    }
  }
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
  @override String toString() => message;
}

class HttpException implements Exception {
  final String message;
  const HttpException(this.message);
  @override String toString() => message;
}