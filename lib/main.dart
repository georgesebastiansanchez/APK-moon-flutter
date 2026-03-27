import 'package:flutter/material.dart';
import 'package:moon_flutter/screens/GestionPermisosAdminPage.dart';
import 'package:moon_flutter/screens/inventario_page.dart';
import 'package:moon_flutter/screens/MisPermisosPage.dart';
import 'package:moon_flutter/screens/mi_cuenta_page.dart';
import 'package:moon_flutter/screens/ventas_page.dart';
import 'package:moon_flutter/widgets/Usuario_Panel.dart';
import 'package:intl/date_symbol_data_local.dart';

// Pantallas
import 'screens/home_page.dart';
import 'screens/register_page.dart';
import 'screens/compras_page.dart';
import 'screens/proveedores_page.dart';
import 'screens/reportes_page.dart';

// Widgets/Panels
import 'widgets/Admin_Panel.dart';
import 'widgets/login_modal.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_CO', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Moon Flutter',

      // Tema global (opcional)
      theme: ThemeData(primarySwatch: Colors.blue, brightness: Brightness.dark),

      // Página inicial
      initialRoute: '/',

      // Rutas nombradas
      routes: {
        '/': (context) => const HomePage(),
        '/registrar': (context) => const RegisterPage(),
        '/login': (context) => const LoginModal(),
        '/admin': (context) => const AdminPanel(),
        '/usuario': (context) => const UsuarioPanel(),
        '/proveedores': (context) => ProveedoresPage(),
        '/compras': (context) => const ComprasPage(),
        '/reportes': (context) => const ReportesPage(),
        '/inventario': (context) => const InventarioPage(),
        '/factura': (context) => const VentasPage(),
        '/mis-permisos': (context) => const MisPermisosPage(),
        '/permisos': (context) => const GestionPermisosAdminPage(),
        '/mi-cuenta': (context) => const MiCuentaPage(),
        'mis-permisos': (context) => const MisPermisosPage(),
      },

      // Manejo de rutas no encontradas
      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) => Scaffold(
            appBar: AppBar(title: const Text('Página no encontrada')),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 80, color: Colors.red),
                  const SizedBox(height: 20),
                  Text(
                    'Ruta "${settings.name}" no encontrada',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () =>
                        Navigator.pushReplacementNamed(context, '/'),
                    child: const Text('Volver al inicio'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
