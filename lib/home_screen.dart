import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menú Principal'),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildOptionCard(
            context,
            icon: Icons.assignment,
            title: 'Formulario de Preguntas',
            subtitle: 'Responde nuestra encuesta',
            route: '/option1',
          ),
          _buildOptionCard(
            context,
            icon: Icons.person,
            title: 'Perfil de Usuario',
            subtitle: 'Ver tu información',
            route: '/profile', // Cambiado a ruta de perfil
          ),
          _buildOptionCard(
            context,
            icon: Icons.settings,
            title: 'Configuración',
            subtitle: 'Ajustes de la app',
            route: '/settings',
          ),
        ],
      ),
    );
  }

  // Widget reutilizable para las tarjetas de opciones
  Widget _buildOptionCard(BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String route,
  }) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: Icon(icon, size: 40, color: Colors.blue[700]),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.go(route), // Usa GoRouter para navegación
      ),
    );
  }
}