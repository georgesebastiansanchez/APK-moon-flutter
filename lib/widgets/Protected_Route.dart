// lib/utils/protected_routes.dart

import 'package:flutter/material.dart';
import 'package:moon_flutter/services/auth_service.dart'; // Asegúrate de crear este archivo
import 'package:dio/dio.dart'; // O usa 'package:http/http.dart'

// Definimos la URL de la API (es constante)
const String apiUrl = "https://web-production-d9e15.up.railway.app/api";

// --- Clases de Redirección (Simulan <Navigate>) ---

// Widget que simula una redirección. Devuelve un Container vacío y redirige.
// Esto se hace en el builder del widget, no en el build() principal.
class RedirectWidget extends StatelessWidget {
  final String routeName;
  const RedirectWidget({super.key, required this.routeName});

  @override
  Widget build(BuildContext context) {
    // Usamos Future.microtask para asegurar que la redirección ocurra
    // después de que el widget se haya construido.
    Future.microtask(() {
      Navigator.of(context).pushReplacementNamed(routeName);
    });
    // Mientras la redirección sucede, mostramos un contenedor vacío
    return Container();
  }
}

// --- 1. ProtectedRoute (El Core de la Lógica) ---

class ProtectedRoute extends StatelessWidget {
  final Widget child; // El widget que se quiere proteger (children en React)
  final String? requiredRole; // 'admin' o 'user'

  const ProtectedRoute({
    super.key,
    required this.child,
    this.requiredRole,
  });

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = AuthService.isAuthenticated();
    final userRole = AuthService.getUserRole();

    // 1. Verificar Autenticación
    if (!isAuthenticated) {
      return const RedirectWidget(routeName: '/'); // Redirige a '/'
    }

    // 2. Verificar Rol Requerido
    if (requiredRole != null && userRole != requiredRole) {
      // 3. Redirección Basada en Rol
      if (userRole == 'admin' &&
          ModalRoute.of(context)?.settings.name != '/admin') {
        return const RedirectWidget(routeName: '/admin');
      } else if (userRole == 'user' &&
          ModalRoute.of(context)?.settings.name != '/usuario') {
        return const RedirectWidget(routeName: '/usuario');
      } else if (!['admin', 'user'].contains(userRole)) {
        // Rol desconocido, cerrar sesión
        AuthService.logout();
        return const RedirectWidget(routeName: '/');
      }

      // 4. Acceso Denegado (si no cumple el rol y no hay redirección específica)
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.lock_outline, size: 60, color: Colors.red),
              SizedBox(height: 10),
              Text('Acceso Denegado',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              SizedBox(height: 5),
              Text('No tienes permisos para acceder a esta sección.',
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    // 5. Permiso Concedido
    return child;
  }
}

// --- 2. AdminRoute y UserRoute (Componentes de Conveniencia) ---

class AdminRoute extends StatelessWidget {
  final Widget child;
  const AdminRoute({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ProtectedRoute(requiredRole: 'admin', child: child);
  }
}

class UserRoute extends StatelessWidget {
  final Widget child;
  const UserRoute({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ProtectedRoute(requiredRole: 'user', child: child);
  }
}

// --- 3. ModuleRoute (Lógica Asíncrona con API) ---

class ModuleRoute extends StatefulWidget {
  final Widget child;
  final String moduleName;

  const ModuleRoute({super.key, required this.child, required this.moduleName});

  @override
  State<ModuleRoute> createState() => _ModuleRouteState();
}

class _ModuleRouteState extends State<ModuleRoute> {
  // Usamos Future para manejar el estado de carga y el resultado del permiso
  late Future<bool> _permissionCheckFuture;
  final Dio _dio = Dio(); // Cliente HTTP (Asegúrate de tener la librería dio)

  @override
  void initState() {
    super.initState();
    _permissionCheckFuture = _checkPermission();
  }

  // Lógica asíncrona para verificar permisos
  Future<bool> _checkPermission() async {
    final isAuthenticated = AuthService.isAuthenticated();
    final userRole = AuthService.getUserRole();

    if (!isAuthenticated) {
      // La redirección ocurrirá en el FutureBuilder
      return false;
    }

    // El administrador siempre tiene acceso
    if (userRole == 'admin') {
      return true;
    }

    // Lógica de Usuario: Consultar la API
    if (userRole == 'user') {
      try {
        final token = AuthService.getToken();

        // Uso de Future.wait para peticiones concurrentes
        final responses = await Future.wait([
          _dio.get('$apiUrl/permisos/mis-permisos',
              options: Options(
                headers: {'Authorization': 'Bearer $token'},
              )),
          _dio.get('$apiUrl/modulos',
              options: Options(
                headers: {'Authorization': 'Bearer $token'},
              )),
        ]);

        final permisosData =
            responses[0].data['data'] ?? responses[0].data ?? [];
        final modulosData =
            responses[1].data['data'] ?? responses[1].data ?? [];

        // Mapear los datos a listas (asumiendo que son List<Map>)
        final List<Map<String, dynamic>> permisos =
            List<Map<String, dynamic>>.from(permisosData);
        final List<Map<String, dynamic>> modulos =
            List<Map<String, dynamic>>.from(modulosData);

        final modulo = modulos.firstWhere(
          (m) =>
              (m['NombreModulo'] ?? m['nombre_modulo'])
                  ?.toString()
                  .toLowerCase() ==
              widget.moduleName.toLowerCase(),
          orElse: () => {}, // Retorna un mapa vacío si no encuentra
        );

        if (modulo.isNotEmpty) {
          final moduloId = modulo['IdModulo'] ?? modulo['id_modulo'];
          final bool tienePermiso = permisos.any((p) {
            final pId = p['IdModulo'] ?? p['id_modulo'];
            final pAcceso = p['TieneAcceso'] ?? p['tiene_acceso'];
            return pId == moduloId && (pAcceso == true || pAcceso == 1);
          });
          return tienePermiso;
        }
        return false;
      } on DioException catch (e) {
        // Manejo de error de API, similar a tu error.response?.status
        if (e.response?.statusCode == 401) {
          AuthService.logout();
          // Lanza un error para ser manejado en el FutureBuilder
          throw Exception('Token expirado o inválido');
        }
        debugPrint("Error verificando permisos: $e");
        return false;
      } catch (e) {
        debugPrint("Error inesperado: $e");
        return false;
      }
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Si no está autenticado, redirigimos inmediatamente (similar a tu primer chequeo)
    if (!AuthService.isAuthenticated()) {
      return const RedirectWidget(routeName: '/');
    }

    // Usamos FutureBuilder para manejar el estado asíncrono (loading, error, data)
    return FutureBuilder<bool>(
      future: _permissionCheckFuture,
      builder: (context, snapshot) {
        // 1. Estado de Carga
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        // 2. Estado de Error (Ej: Token Inválido o Expirado)
        if (snapshot.hasError) {
          // Si hay un error, redirigimos al login (como en tu bloque catch(401))
          Future.microtask(
              () => Navigator.of(context).pushReplacementNamed('/'));
          return const Center(
              child: Text("Error de autenticación. Redirigiendo..."));
        }

        // 3. Estado de Datos (Permiso verificado)
        final bool hasPermission = snapshot.data ?? false;

        if (hasPermission) {
          return widget.child; // Permiso concedido
        } else {
          // 4. Acceso Denegado
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(30.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.block, size: 60, color: Colors.orange),
                  const SizedBox(height: 10),
                  Text('🚫 No tienes acceso a ${widget.moduleName}',
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: () {
                      // Redirige a la ruta para solicitar acceso (similar a window.location.href)
                      Navigator.of(context).pushNamed('/mis-permisos');
                    },
                    child: const Text('Solicitar Acceso'),
                  ),
                ],
              ),
            ),
          );
        }
      },
    );
  }
}
