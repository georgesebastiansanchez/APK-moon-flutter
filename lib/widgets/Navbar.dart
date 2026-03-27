import 'package:flutter/material.dart';

class Navbar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onLoginPressed;
  final VoidCallback onCarritoPressed;

  const Navbar({
    super.key,
    required this.onLoginPressed,
    required this.onCarritoPressed,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 2,
      title: Row(
        children: [
          Image.asset(
            'assets/img/logo.jpeg',
            height: 40,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.store, size: 40, color: Colors.black87);
            },
          ),
          const SizedBox(width: 8),
          const Text(
            'Mond Jeans',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
      actions: isDesktop
          ? _buildDesktopActions(context)
          : _buildMobileActions(context),
    );
  }

  List<Widget> _buildDesktopActions(BuildContext context) {
    return [
      TextButton(
        onPressed: () {},
        child: const Text(
          'Productos',
          style: TextStyle(color: Colors.black87),
        ),
      ),
      TextButton(
        onPressed: () {},
        child: const Text(
          'Quiénes somos',
          style: TextStyle(color: Colors.black87),
        ),
      ),
      TextButton(
        onPressed: () {},
        child: const Text(
          'Ubicación',
          style: TextStyle(color: Colors.black87),
        ),
      ),
      
      const SizedBox(width: 8),
      ElevatedButton(
        onPressed: onLoginPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        child: const Text('Iniciar sesión'),
      ),
      const SizedBox(width: 8),
      OutlinedButton(
        onPressed: () {
          Navigator.pushNamed(context, '/registrar');
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.black87,
        ),
        child: const Text('Crear cuenta'),
      ),
      const SizedBox(width: 16),
    ];
  }

  List<Widget> _buildMobileActions(BuildContext context) {
    return [
      PopupMenuButton<String>(
        icon: const Icon(Icons.menu, color: Colors.black87),
        onSelected: (value) {
          if (value == 'login') {
            onLoginPressed();
          } else if (value == 'registro') {
            Navigator.pushNamed(context, '/registrar');
          }
        },
        itemBuilder: (BuildContext context) => [
          const PopupMenuItem(
            value: 'productos',
            child: Text('Productos'),
          ),
          const PopupMenuItem(
            value: 'quienes',
            child: Text('Quiénes somos'),
          ),
          const PopupMenuItem(
            value: 'ubicacion',
            child: Text('Ubicación'),
          ),
          const PopupMenuDivider(),
          const PopupMenuItem(
            value: 'login',
            child: Text('Iniciar sesión'),
          ),
          const PopupMenuItem(
            value: 'registro',
            child: Text('Crear cuenta'),
          ),
        ],
      ),
    ];
  }
}