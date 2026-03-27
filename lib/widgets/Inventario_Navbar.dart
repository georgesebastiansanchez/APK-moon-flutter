import 'package:flutter/material.dart';

class InventarioNavbar extends StatelessWidget {
  const InventarioNavbar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      color: const Color(0xFF333333), // fondo #333
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "Inventario Mond | Administrador",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          Row(
            children: [
              _navItem(context, "Inicio", "/admin"),
              _navItem(context, "Inventario", "/inventario"),
              _navItem(context, "Reportes", "/reportes"),
              _navItem(context, "Proveedores", "/proveedores"),
              _navItem(context, "Cuenta/Permisos", "/cuentaypermisos"),
              _navItem(context, "Cerrar Sesión", "/roles"),
            ],
          ),
        ],
      ),
    );
  }

  /// ---------- ITEM DEL MENÚ ----------
  Widget _navItem(BuildContext context, String label, String route) {
    return Padding(
      padding: const EdgeInsets.only(left: 15),
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(context, route),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}