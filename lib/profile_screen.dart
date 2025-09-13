import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _profileImage; // Almacenará la imagen seleccionada
  final ImagePicker _picker = ImagePicker();

  // Datos de ejemplo (pueden venir de Firebase, API, etc.)
  final String _name = "JORGE ESCALONA";
  final String _jobTitle = "IT ANALYST";
  final String _employeeLevel = "Nivel 3";
  final String _controlNumber = "10848";

  // Método para seleccionar imagen desde galería
  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _profileImage = File(image.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Perfil de Usuario"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Foto de perfil + Botón de editar
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundImage: _profileImage != null
                      ? FileImage(_profileImage!)
                      : const AssetImage("assets/default_profile.png") as ImageProvider,
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: _pickImage,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Datos del usuario
            _buildProfileInfo("Nombre", _name),
            _buildProfileInfo("Puesto", _jobTitle),
            _buildProfileInfo("Nivel", _employeeLevel),
            _buildProfileInfo("Número de Control", _controlNumber),
          ],
        ),
      ),
    );
  }

  // Widget reutilizable para mostrar datos
  Widget _buildProfileInfo(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Text(
            "$label: ",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(value),
        ],
      ),
    );
  }
}