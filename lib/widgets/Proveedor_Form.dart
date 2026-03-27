import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Modelo de datos para el Proveedor (similar al objeto formData de React)
class Proveedor {
  final int? id; // Nullable para cuando se agrega uno nuevo
  String nombre;
  String direccion;
  String tipoProveedor;

  Proveedor({
    this.id,
    required this.nombre,
    required this.direccion,
    required this.tipoProveedor,
  });

  // Constructor para crear desde un JSON (útil para la carga y respuesta de la API)
  factory Proveedor.fromJson(Map<String, dynamic> json) {
    return Proveedor(
      id: json['id'],
      nombre: json['nombre'],
      direccion: json['direccion'],
      tipoProveedor: json['tipoProveedor'],
    );
  }

  // Método para convertir el objeto a JSON (útil para enviar a la API)
  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'direccion': direccion,
      'tipoProveedor': tipoProveedor,
      // 'id' no se incluye si es POST, se incluye si es PUT (pero la API lo tomará de la URL)
    };
  }
}

// Definición de las funciones de callback (Props en React)
typedef GuardadoCallback = void Function(Proveedor proveedor);
typedef CancelarCallback = void Function();

// StatefulWidget: Similar al componente funcional con estado
class ProveedorForm extends StatefulWidget {
  final Proveedor? proveedorEditado; // Props: Proveedor a editar (nullable)
  final GuardadoCallback onGuardado; // Props: Callback al guardar
  final CancelarCallback onCancelar; // Props: Callback al cancelar

  const ProveedorForm({
    super.key,
    this.proveedorEditado,
    required this.onGuardado,
    required this.onCancelar,
  });

  @override
  State<ProveedorForm> createState() => _ProveedorFormState();
}

class _ProveedorFormState extends State<ProveedorForm> {
  // Estado: Similar a formData y setFormData de React
  late Proveedor _formData;
  final _formKey = GlobalKey<FormState>(); // Key para validación del formulario

  // Opciones de tipo de proveedor
  final List<String> _tiposProveedor = [
    "Camisas",
    "Blusas",
    "Jeans",
    "Nacional",
    "Internacional",
    "Materia Prima",
    "Distribuidor",
    "Servicio",
  ];

  @override
  void initState() {
    super.initState();
    // useEffect con dependencia en proveedorEditado (pero solo al inicio)
    _initializeFormData();
  }

  // Similar a cómo React precarga los datos o los reinicia
  void _initializeFormData() {
    if (widget.proveedorEditado != null) {
      // Usar los datos existentes si está editando
      _formData = Proveedor(
        id: widget.proveedorEditado!.id,
        nombre: widget.proveedorEditado!.nombre,
        direccion: widget.proveedorEditado!.direccion,
        tipoProveedor: widget.proveedorEditado!.tipoProveedor,
      );
    } else {
      // Datos por defecto si es uno nuevo
      _formData = Proveedor(
        nombre: "",
        direccion: "",
        tipoProveedor: "", // Estado inicial para el Dropdown (vacío)
      );
    }
  }

  // Manejador de cambios: Similar a handleChange en React
  // Se usa el método setState para actualizar el estado y reconstruir el widget
  void _handleChange(
      {String? nombre, String? direccion, String? tipoProveedor}) {
    setState(() {
      if (nombre != null) _formData.nombre = nombre;
      if (direccion != null) _formData.direccion = direccion;
      if (tipoProveedor != null) _formData.tipoProveedor = tipoProveedor;
    });
  }

  // Manejador de envío: Similar a handleSubmit en React (función asíncrona)
  Future<void> _handleSubmit() async {
    // Validar el formulario antes de enviar
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // El estado del formulario está bien, se puede enviar
    _formKey.currentState!
        .save(); // Opcional, dependiendo de dónde se actualiza _formData

    try {
      final isEditing = widget.proveedorEditado != null;
      final url = isEditing
          ? Uri.parse(
              'https://deludingly-impregnable-paz.ngrok-free.dev/api/proveedores/${widget.proveedorEditado!.id}')
          : Uri.parse('https://deludingly-impregnable-paz.ngrok-free.dev/api/proveedores');

      final method = isEditing ? "PUT" : "POST";

      final headers = {
        "Content-Type": "application/json",
        "Accept": "application/json",
      };

      http.Response res;

      // Convertir el objeto _formData a JSON string
      final body = jsonEncode(_formData.toJson());

      if (method == "POST") {
        res = await http.post(url, headers: headers, body: body);
      } else {
        // PUT
        res = await http.put(url, headers: headers, body: body);
      }

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw Exception("Error al guardar el proveedor: ${res.statusCode}");
      }

      // Convertir la respuesta de la API (JSON) a un objeto Proveedor
      final data = Proveedor.fromJson(jsonDecode(res.body));

      // Llamar al callback de guardado (onGuardado)
      widget.onGuardado(data);

      // Limpiar el formulario (reiniciar el estado)
      setState(() {
        _formData = Proveedor(nombre: "", direccion: "", tipoProveedor: "");
      });
      _formKey.currentState?.reset(); // Reiniciar los campos visuales
    } catch (error) {
      print(error);
      // Mostrar un diálogo de error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Hubo un error al guardar el proveedor.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // La estructura visual (JSX) se reemplaza por el árbol de Widgets
    return Form(
      key: _formKey, // Usar la key para la validación
      // En Flutter, el botón de envío está dentro del árbol de widgets,
      // y su acción llama directamente a _handleSubmit.
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Ocupar solo el espacio necesario
          children: <Widget>[
            // Título
            Text(
              widget.proveedorEditado != null
                  ? "Editar Proveedor"
                  : "Agregar Proveedor",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),

            // Campo Nombre
            const Text("Nombre:",
                style: TextStyle(fontWeight: FontWeight.bold)),
            TextFormField(
              initialValue: _formData.nombre,
              decoration:
                  const InputDecoration(hintText: "Nombre del proveedor"),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingrese el nombre.';
                }
                return null;
              },
              onChanged: (value) => _handleChange(nombre: value),
            ),
            const SizedBox(height: 10),

            // Campo Dirección
            const Text("Dirección:",
                style: TextStyle(fontWeight: FontWeight.bold)),
            TextFormField(
              initialValue: _formData.direccion,
              decoration: const InputDecoration(hintText: "Dirección"),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingrese la dirección.';
                }
                return null;
              },
              onChanged: (value) => _handleChange(direccion: value),
            ),
            const SizedBox(height: 10),

            // Campo Tipo de Proveedor (Dropdown/Select)
            const Text("Tipo de Proveedor:",
                style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                hintText: "Seleccione un tipo",
              ),
              value: _formData.tipoProveedor.isEmpty
                  ? null
                  : _formData.tipoProveedor,
              items: [
                // Opción por defecto no es necesaria si el valor inicial es null
                ..._tiposProveedor.map((tipo) {
                  return DropdownMenuItem(
                    value: tipo,
                    child: Text(tipo),
                  );
                }),
              ],
              onChanged: (String? newValue) {
                if (newValue != null) {
                  _handleChange(tipoProveedor: newValue);
                }
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor seleccione un tipo de proveedor.';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Botones de Acción
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                // Botón Cancelar (solo si está editando)
                if (widget.proveedorEditado != null)
                  TextButton(
                    onPressed: widget.onCancelar,
                    child: const Text("Cancelar"),
                  ),
                const SizedBox(width: 10),

                // Botón de Envío
                ElevatedButton(
                  onPressed: _handleSubmit,
                  child: Text(
                    widget.proveedorEditado != null
                        ? "Guardar Cambios"
                        : "Agregar Proveedor",
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
