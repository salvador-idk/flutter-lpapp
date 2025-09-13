import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart'; // Para DateFormat

// Pantalla de Opción 1 (Formulario con ComboBox)
class Option1Screen extends StatefulWidget {
  const Option1Screen({super.key});

  @override
  State<Option1Screen> createState() => _Option1ScreenState();
}

class _Option1ScreenState extends State<Option1Screen> {
  String? _opcionSeleccionada;
  final List<String> _opciones = [
    '01 Ensamble C1UC',
    '02 Ensamble C234',
    '03 Ensamble C223',
    '04 Forrado Armrest C1UC',
    '05 Forrado C234-c223',
    '06 Forrado C223-C234 Lineas Nuevas',
    '07 Corte y Costura',
    '08 IMG C234-C223',
    '09 Pintura',
    '10 VAA Headliner',
    '11 Vaa Consolas',
    '12 VAA CRFM',
    '13 Inyección',
    '14 Facilidades',
    '15 Embarques',
    '16 Partes Compradas y Servicio',
    '17 Quimicos y Residuos Peligrosos',
    '18 Jaula Recuperación',
    '19 Loose Parts',
    '20 Cuarentena (Insp. Recibo)',
    '21 Cuarentena VAA',
    '22 Forrado Bolster C1UC',
    '23 GP12'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Selección de Área'),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Por favor seleccione el área que desea evaluar:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // ComboBox (Dropdown)
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey.shade50,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _opcionSeleccionada,
                  hint: const Text('Seleccione una opción'),
                  icon: const Icon(Icons.arrow_drop_down),
                  items: _opciones.map((String opcion) {
                    return DropdownMenuItem<String>(
                      value: opcion,
                      child: Text(opcion),
                    );
                  }).toList(),
                  onChanged: (String? nuevaOpcion) {
                    setState(() {
                      _opcionSeleccionada = nuevaOpcion;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 30),

            if (_opcionSeleccionada != null) ...[
              const Text(
                'Área seleccionada:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _opcionSeleccionada!,
                style: TextStyle(
                  color: Colors.blue[900],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 30),
            ],

            Center(
              child: ElevatedButton(
                onPressed: _opcionSeleccionada == null
                    ? null
                    : () {
                  _mostrarConfirmacion(context);
                },
                child: const Text('Confirmar Selección'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarConfirmacion(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmación'),
        content: Text('¿Desea evaluar el área: "$_opcionSeleccionada"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/formulario-evaluacion', extra: _opcionSeleccionada);
            },
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
  }
}

// Pantalla de Opción 2
class Option2Screen extends StatelessWidget {
  const Option2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Opción 2')),
      body: const Center(child: Text('Contenido de la opción 2')),
    );
  }
}

// Pantalla de Opción 3
class Option3Screen extends StatelessWidget {
  const Option3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Opción 3')),
      body: const Center(child: Text('Contenido de la opción 3')),
    );
  }
}

enum PrintAction { save, share, print }