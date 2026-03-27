import 'package:flutter/material.dart';
import 'dart:async';

class Producto {
  final int id;
  final String nombre;
  final String img;
  final String precio;

  Producto({
    required this.id,
    required this.nombre,
    required this.img,
    required this.precio,
  });
}

class Catalogo extends StatefulWidget {
  const Catalogo({super.key});

  @override
  State<Catalogo> createState() => _CatalogoState();
}

class _CatalogoState extends State<Catalogo> {
  final List<Producto> productos = [
    Producto(id: 1, nombre: "Camisa Negra", img: "assets/img/camisa_negra.jpeg", precio: "\$90.000"),
    Producto(id: 2, nombre: "Camisa Bardros", img: "assets/img/camisabardros.jpg", precio: "\$95.000"),
    Producto(id: 3, nombre: "Jean Cargo", img: "assets/img/cargo.jpg", precio: "\$130.000"),
    Producto(id: 4, nombre: "Chaqueta", img: "assets/img/chaqueta.jpg", precio: "\$180.000"),
    Producto(id: 5, nombre: "Crop Top", img: "assets/img/crop top.jpg", precio: "\$70.000"),
    Producto(id: 6, nombre: "Jean Hombre HipHop", img: "assets/img/jean hombre hiop.jpg", precio: "\$120.000"),
    Producto(id: 7, nombre: "Pantalón Baguie", img: "assets/img/pantalon baguie.jpeg", precio: "\$140.000"),
  ];

  int startIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      setState(() {
        startIndex = (startIndex + 1) % productos.length;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<Producto> getVisibleProductos() {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final visibleItems = isMobile ? 1 : 3;
    
    List<Producto> visible = [];
    for (int i = 0; i < visibleItems; i++) {
      visible.add(productos[(startIndex + i) % productos.length]);
    }
    return visible;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        vertical: 60, 
        horizontal: isMobile ? 8 : 16,
      ),
      child: Column(
        children: [
          const Text(
            'Catálogo',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 40),
          SizedBox(
            height: 380,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 8 : 16),
              itemCount: getVisibleProductos().length,
              itemBuilder: (context, index) {
                final producto = getVisibleProductos()[index];
                return Container(
                  width: isMobile ? screenWidth * 0.75 : 300,
                  margin: EdgeInsets.symmetric(horizontal: isMobile ? 6 : 12),
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                            child: Image.asset(
                              producto.img,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[200],
                                  child: const Icon(
                                    Icons.image_not_supported,
                                    size: 80,
                                    color: Colors.grey,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                producto.nombre,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                producto.precio,
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.green[700],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

