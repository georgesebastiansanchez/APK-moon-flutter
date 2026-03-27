import 'package:flutter/material.dart';

class About extends StatelessWidget {
  const About({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      width: double.infinity,
      color: Colors.grey[50],
      padding: EdgeInsets.symmetric(
        vertical: 60,
        horizontal: isMobile ? 12 : 48,
      ),
      child: Column(
        children: [
          const Text(
            'Quiénes somos',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          const Text(
            'Somos Mond Jeans, una marca colombiana comprometida con estilo, calidad y sostenibilidad.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.black54,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          isMobile
              ? Column(
                  children: [
                    _buildInfoCard('Misión', 'Diseñar prendas con autenticidad.'),
                    const SizedBox(height: 20),
                    _buildInfoCard('Visión', 'Ser líderes en la moda urbana colombiana.'),
                    const SizedBox(height: 20),
                    _buildInfoCard('Valores', 'Sostenibilidad, comunidad, calidad.'),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildInfoCard('Misión', 'Diseñar prendas con autenticidad.'),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildInfoCard('Visión', 'Ser líderes en la moda urbana colombiana.'),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildInfoCard('Valores', 'Sostenibilidad, comunidad, calidad.'),
                    ),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String description) {
    return Card(
      elevation: 3,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black54,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

