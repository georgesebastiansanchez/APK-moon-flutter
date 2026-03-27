import 'package:flutter/material.dart';

class Navbar extends StatelessWidget implements PreferredSizeWidget {
  const Navbar({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final isTablet = MediaQuery.of(context).size.width >= 600 && 
                     MediaQuery.of(context).size.width < 900;

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 3,
      centerTitle: false,
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          Image.asset("assets/img/logo.jpeg", height: isMobile ? 35 : 40),
          const SizedBox(width: 8),
          if (!isMobile)
            const Text(
              "Mond Jeans",
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
        ],
      ),
      actions: [
        if (!isMobile && !isTablet) ...[
          _navItem("Productos", () {}),
          _navItem("Quiénes somos", () {}),
          _navItem("Ubicación", () {}),
        ],

        if (!isMobile) ...[
          const SizedBox(width: 8),
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: isTablet ? 12 : 16),
            ),
            onPressed: () => Navigator.pushNamed(context, "/login"),
            child: Text(isTablet ? "Login" : "Iniciar sesión"),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.black54),
              foregroundColor: Colors.black87,
              padding: EdgeInsets.symmetric(horizontal: isTablet ? 12 : 16),
            ),
            onPressed: () => Navigator.pushNamed(context, "/register"),
            child: Text(isTablet ? "Registro" : "Crear cuenta"),
          ),
        ] else
          PopupMenuButton<String>(
            icon: const Icon(Icons.menu, color: Colors.black87),
            onSelected: (value) {
              Navigator.pushNamed(context, value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: "/productos", child: Text("Productos")),
              const PopupMenuItem(value: "/about", child: Text("Quiénes somos")),
              const PopupMenuItem(value: "/ubicacion", child: Text("Ubicación")),
              const PopupMenuDivider(),
              const PopupMenuItem(value: "/login", child: Text("Iniciar sesión")),
              const PopupMenuItem(value: "/register", child: Text("Crear cuenta")),
            ],
          ),
        
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _navItem(String text, VoidCallback onTap) {
    return TextButton(
      onPressed: onTap,
      child: Text(text, style: const TextStyle(color: Colors.black87, fontSize: 15)),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(60);
}
