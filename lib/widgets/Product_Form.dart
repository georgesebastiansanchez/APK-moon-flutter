import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class ProductForm extends StatefulWidget {
  final VoidCallback onProductAdded;

  const ProductForm({Key? key, required this.onProductAdded}) : super(key: key);

  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  final Dio api = Dio(BaseOptions(
    baseUrl: "const String baseUrl = 'https://web-production-d9e15.up.railway.app/api';",
    headers: {"Accept": "application/json"},
  ));

  final _formKey = GlobalKey<FormState>();

  final TextEditingController nombreCtrl = TextEditingController();
  final TextEditingController cantidadCtrl = TextEditingController();
  final TextEditingController colorCtrl = TextEditingController();
  final TextEditingController marcaCtrl = TextEditingController();
  final TextEditingController tallaCtrl = TextEditingController();

  String categoria = "jeans_hombre";

  Future<void> handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      "nombre": nombreCtrl.text,
      "categoria": categoria,
      "cantidad": cantidadCtrl.text,
      "color": colorCtrl.text,
      "marca": marcaCtrl.text,
      "talla": tallaCtrl.text,
    };

    try {
      await api.post("/productos  ", data);

      widget.onProductAdded();

      nombreCtrl.clear();
      cantidadCtrl.clear();
      colorCtrl.clear();
      marcaCtrl.clear();
      tallaCtrl.clear();
      setState(() {
        categoria = "jeans_hombre";
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Producto agregado")),
      );
    } catch (e) {
      print("❌ Error al agregar producto: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Error al agregar producto"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Agregar Producto",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          Form(
            key: _formKey,
            child: Column(
              children: [
                _input("Nombre del producto", nombreCtrl),
                _dropdown(),
                _input("Cantidad", cantidadCtrl,
                    inputType: TextInputType.number),
                _input("Color", colorCtrl),
                _input("Marca", marcaCtrl),
                _input("Talla", tallaCtrl),
                const SizedBox(height: 15),
                ElevatedButton(
                  onPressed: handleSubmit,
                  child: const Text("Agregar Producto"),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _input(String label, TextEditingController controller,
      {TextInputType inputType = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          keyboardType: inputType,
          validator: (value) =>
              value!.isEmpty ? "Este campo es obligatorio" : null,
          decoration: InputDecoration(
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  Widget _dropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Categoría"),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(6),
          ),
          child: DropdownButton<String>(
            value: categoria,
            underline: Container(),
            isExpanded: true,
            items: const [
              DropdownMenuItem(
                  value: "jeans_hombre", child: Text("Jeans Hombre")),
              DropdownMenuItem(value: "blusas", child: Text("Blusas")),
              DropdownMenuItem(value: "camisas", child: Text("Camisas")),
              DropdownMenuItem(
                  value: "jeans_mujer", child: Text("Jeans Mujer")),
              DropdownMenuItem(value: "camisetas", child: Text("Camisetas")),
            ],
            onChanged: (value) {
              setState(() {
                categoria = value!;
              });
            },
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }
}
