import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/navbar_admin.dart';

class MiCuentaPage extends StatefulWidget {
  const MiCuentaPage({super.key});

  @override
  State<MiCuentaPage> createState() => _MiCuentaPageState();
}

class _MiCuentaPageState extends State<MiCuentaPage> {
  bool loading = true;
  Map<String, dynamic>? userData;
  String userRole = 'user';

  @override
  void initState() {
    super.initState();
    _initLoad();
  }

  Future<void> _initLoad() async {
    final data = await AuthService.getUserData();
    final role = await AuthService.getUserRole();
    setState(() {
      userData = data;
      userRole = role ?? 'user';
      loading = false;
    });
  }

  String _val(String key) => userData?[key.toLowerCase()]?.toString() ?? 'No disponible';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5), // Fondo más oscuro para que resalten las tarjetas
      appBar: NavbarAdmin(userData: userData, userRole: userRole),
      body: loading 
        ? const Center(child: CircularProgressIndicator())
        : Center( // Centramos para que en Web no se vea pegado a la izquierda
            child: Container(
              constraints: const BoxConstraints(maxWidth: 800), // Limita el ancho en pantallas grandes
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildHeaderCard(),
                    const SizedBox(height: 24),
                    _buildSectionCard('Información Personal', Icons.person, [
                      _dataRow('Primer Nombre', _val('nombre1')),
                      _dataRow('Apellidos', '${_val('apellido1')} ${_val('apellido2')}'),
                      _dataRow('Edad', '${_val('edad')} años'),
                      _dataRow('Nacimiento', _val('fechanacimiento')),
                    ]),
                    const SizedBox(height: 20),
                    _buildSectionCard('Identificación y Contacto', Icons.contact_mail, [
                      _dataRow('Documento', _val('numerodocumento')),
                      _dataRow('Correo', _val('email')),
                      _dataRow('Teléfono', _val('telefono')),
                      _dataRow('Dirección', _val('direccion')),
                    ]),
                  ],
                ),
              ),
            ),
          ),
    );
  }

  Widget _buildHeaderCard() {
    final nombre = _val('nombre1').toUpperCase();
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient( // Gradiente para dar profundidad
            colors: [Colors.blue.shade800, Colors.blue.shade500],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 45,
              backgroundColor: Colors.white,
              child: Text(
                nombre.isNotEmpty ? nombre[0] : 'U',
                style: TextStyle(fontSize: 40, color: Colors.blue.shade800, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 15),
            Text(
              '$nombre ${_val('apellido1').toUpperCase()}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
              child: Text(
                userRole.toUpperCase(),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, IconData icon, List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, color: Colors.blue.shade700, size: 24),
              const SizedBox(width: 10),
              Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue.shade900)),
            ]),
            const Divider(height: 30, thickness: 1.2),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _dataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}