import 'package:flutter/material.dart';
import '../widgets/navbar.dart';
import '../widgets/header.dart';
import '../widgets/login_modal.dart';
import '../widgets/catalogo.dart';
import '../widgets/about.dart';
import '../widgets/ubicacion.dart';
import '../widgets/footer.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _showLoginModal() {
    showDialog(
      context: context,
      builder: (context) => const LoginModal(),
    );
  }

  void _openCarrito() {
    _scaffoldKey.currentState?.openEndDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      appBar: Navbar(
        onLoginPressed: _showLoginModal,
        onCarritoPressed: _openCarrito,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: const <Widget>[
            Header(),
            Catalogo(),
            About(),
            Ubicacion(),
            Footer(),
          ],
        ),
      ),
    );
  }
}