import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FormularioEvaluacionScreen extends StatefulWidget {
  final String sistemaSeleccionado;

  const FormularioEvaluacionScreen({
    super.key,
    required this.sistemaSeleccionado,
  });

  @override
  State<FormularioEvaluacionScreen> createState() => _FormularioEvaluacionScreenState();
}

class _FormularioEvaluacionScreenState extends State<FormularioEvaluacionScreen> {
  final List<int?> _respuestas = []; // null = vacío, 1 = ✔️, 0 = ❌
  final List<String> _preguntas = [
    '1. Verificar que el trabajador identifica condiciones inseguras',
    '2. Confirmar procedimientos de seguridad establecidos',
    '3. Evaluar uso de equipos de protección personal',
    '4. Verificar disponibilidad de señalizaciones',
    '5. Confirmar registros de mantenimiento del equipo',
    '6. Revisar limpieza y orden del área de trabajo',
    '7. Verificar protecciones mecánicas instaladas',
    '8. Confirmar conocimiento de protocolos de emergencia',
  ];
  bool _isSaving = false;
  bool _isGeneratingPdf = false;

  @override
  void initState() {
    super.initState();
    _respuestas.addAll(List.filled(_preguntas.length, null));
  }

  bool get _formularioCompleto {
    return _respuestas.every((respuesta) => respuesta != null);
  }

  void _toggleRespuesta(int index) {
    setState(() {
      final current = _respuestas[index];
      _respuestas[index] = current == null ? 1 : (current == 1 ? 0 : null);
    });
  }

  Color _getBorderColor(int? estado) {
    switch (estado) {
      case 1: return Colors.green;
      case 0: return Colors.red;
      default: return Colors.grey;
    }
  }

  Color _getBackgroundColor(int? estado) {
    switch (estado) {
      case 1: return Colors.green.withOpacity(0.1);
      case 0: return Colors.red.withOpacity(0.1);
      default: return Colors.transparent;
    }
  }

  Widget? _getIcon(int? estado) {
    switch (estado) {
      case 1: return const Icon(Icons.check, size: 16, color: Colors.green);
      case 0: return const Icon(Icons.close, size: 16, color: Colors.red);
      default: return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Evaluación: ${widget.sistemaSeleccionado}'),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _formularioCompleto ? () => _generarPDF(context) : null,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Indique el estado de cada punto (clic para cambiar):',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text(
              '✔️ = Cumple  |  ❌ = No cumple',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 20),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _preguntas.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () => _toggleRespuesta(index),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: _getBorderColor(_respuestas[index]),
                                width: 2,
                              ),
                              color: _getBackgroundColor(_respuestas[index]),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Center(
                              child: _getIcon(_respuestas[index]),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _preguntas[index],
                              style: const TextStyle(fontSize: 15),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 30),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _formularioCompleto && !_isGeneratingPdf
                        ? () => _generarPDF(context)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _formularioCompleto
                          ? Colors.red[700]
                          : Colors.grey,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    icon: _isGeneratingPdf
                        ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : const Icon(Icons.picture_as_pdf),
                    label: Text(_isGeneratingPdf ? 'Generando...' : 'Generar PDF'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _formularioCompleto && !_isSaving
                        ? _enviarEvaluacion
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _formularioCompleto
                          ? Colors.green[700]
                          : Colors.grey,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    icon: _isSaving
                        ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : const Icon(Icons.save),
                    label: Text(_isSaving ? 'Guardando...' : 'Guardar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _enviarEvaluacion() async {
    if (!_formularioCompleto) return;

    setState(() => _isSaving = true);

    try {
      // 1. Calcular métricas
      final respuestasPositivas = _respuestas.where((r) => r == 1).length;
      final totalPreguntas = _preguntas.length;
      final porcentaje = (respuestasPositivas / totalPreguntas * 100).toStringAsFixed(1);

      // 2. Obtener usuario actual
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      // 3. Generar PDF y subirlo a Firebase Storage
      final pdfBytes = await _generarPdfBytes();
      final pdfUrl = await _guardarPDFEnFirebase(pdfBytes);

      // 4. Crear estructura de datos para Firestore
      final evaluacionData = {
        'sistema': widget.sistemaSeleccionado,
        'fecha': FieldValue.serverTimestamp(),
        'usuario': {
          'uid': user.uid,
          'email': user.email,
          'nombre': user.displayName,
        },
        'respuestas': _respuestas,
        'preguntas': _preguntas,
        'porcentaje': double.parse(porcentaje),
        'pdfUrl': pdfUrl, // URL del PDF en Storage
        'detalles': _preguntas.asMap().map((index, pregunta) => MapEntry(
          index.toString(),
          {
            'pregunta': pregunta,
            'respuesta': _respuestas[index] == 1
                ? 'Cumple'
                : 'No cumple',
            'valor': _respuestas[index],
          },
        )),
        'completo': true,
        'fechaVisualizacion': DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now()),
      };

      // 5. Guardar en Firestore
      await FirebaseFirestore.instance
          .collection('evaluaciones')
          .add(evaluacionData);

      // 6. Mostrar confirmación
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Evaluación guardada'),
          content: Text(
            'Área: ${widget.sistemaSeleccionado}\n'
                'Cumplimiento: $porcentaje%\n'
                'Respuestas: ${_respuestas.where((r) => r == 1).length}✔️ '
                '${_respuestas.where((r) => r == 0).length}❌\n\n'
                'El PDF se ha guardado correctamente en la nube.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );

    } catch (e) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Error'),
          content: Text('No se pudo guardar la evaluación: ${e.toString()}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<Uint8List> _generarPdfBytes() async {
    final pdf = pw.Document();
    final font = await rootBundle.load("assets/fonts/Roboto-Regular.ttf");
    final ttf = pw.Font.ttf(font);

    final logo = await rootBundle.load("assets/images/logo_empresa.png");
    final image = pw.MemoryImage(logo.buffer.asUint8List());

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return _buildPdfContent(ttf, image);
        },
      ),
    );

    return await pdf.save();
  }

  Future<String> _guardarPDFEnFirebase(Uint8List pdfBytes) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      final fileName = 'Evaluacion_${widget.sistemaSeleccionado}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final ref = FirebaseStorage.instance.ref()
          .child('pdf_evaluaciones')
          .child(user.uid)
          .child(fileName);

      await ref.putData(pdfBytes);
      return await ref.getDownloadURL();
    } catch (e) {
      if (!mounted) return '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar PDF: $e')),
      );
      rethrow;
    }
  }

  Future<void> _generarPDF(BuildContext context) async {
    if (!_formularioCompleto) return;

    setState(() => _isGeneratingPdf = true);

    final status = await Permission.storage.request();
    if (!status.isGranted) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permiso denegado para guardar PDF')),
      );
      setState(() => _isGeneratingPdf = false);
      return;
    }

    try {
      final bytes = await _generarPdfBytes();

      final action = await showDialog<PrintAction>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Exportar reporte'),
          content: const Text('Seleccione una opción:'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, PrintAction.saveLocal),
              child: const Text('Guardar local'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, PrintAction.share),
              child: const Text('Compartir'),
            ),
          ],
        ),
      );

      switch (action) {
        case PrintAction.saveLocal:
          final directory = await getApplicationSupportDirectory();
          final file = File('${directory.path}/Evaluacion_${widget.sistemaSeleccionado}.pdf');
          await file.writeAsBytes(bytes);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('PDF guardado en: ${file.path}')),
          );
          break;
        case PrintAction.share:
          await Printing.sharePdf(
            bytes: bytes,
            filename: 'Evaluacion_${widget.sistemaSeleccionado}.pdf',
          );
          break;
        default:
          break;
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al generar PDF: $e')),
      );
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  pw.Widget _buildPdfContent(pw.Font ttf, pw.ImageProvider image) {
    final respuestasPositivas = _respuestas.where((r) => r == 1).length;
    final totalPreguntas = _preguntas.length;
    final porcentaje = (respuestasPositivas / totalPreguntas * 100).toStringAsFixed(1);

    return pw.Padding(
      padding: const pw.EdgeInsets.all(25),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              pw.Image(image, height: 50),
              pw.SizedBox(width: 20),
              pw.Text(
                'Reporte de Evaluación',
                style: pw.TextStyle(font: ttf, fontSize: 24, fontWeight: pw.FontWeight.bold),
              ),
            ],
          ),
          pw.SizedBox(height: 20),

          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(15),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(width: 1),
              borderRadius: pw.BorderRadius.circular(5),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Área evaluada:', style: pw.TextStyle(font: ttf, fontWeight: pw.FontWeight.bold)),
                pw.Text(widget.sistemaSeleccionado, style: pw.TextStyle(font: ttf)),
                pw.SizedBox(height: 10),
                pw.Text('Fecha:', style: pw.TextStyle(font: ttf, fontWeight: pw.FontWeight.bold)),
                pw.Text(DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now()), style: pw.TextStyle(font: ttf)),
                pw.SizedBox(height: 10),
                pw.Text('Resultado:', style: pw.TextStyle(font: ttf, fontWeight: pw.FontWeight.bold)),
                pw.Text('$respuestasPositivas/$totalPreguntas ($porcentaje%)', style: pw.TextStyle(font: ttf)),
              ],
            ),
          ),
          pw.SizedBox(height: 25),

          pw.Text('Detalles:', style: pw.TextStyle(font: ttf, fontWeight: pw.FontWeight.bold, fontSize: 18)),
          pw.SizedBox(height: 10),
          pw.Table(
            border: pw.TableBorder.all(),
            columnWidths: {0: const pw.FlexColumnWidth(5), 1: const pw.FlexColumnWidth(1)},
            children: [
              pw.TableRow(
                decoration: pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text('Pregunta', style: pw.TextStyle(font: ttf, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text('Resultado', style: pw.TextStyle(font: ttf, fontWeight: pw.FontWeight.bold)),
                  ),
                ],
              ),
              ..._preguntas.asMap().entries.map((entry) => pw.TableRow(
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(entry.value, style: pw.TextStyle(font: ttf)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(
                      _respuestas[entry.key] == 1 ? '✔️ Cumple' : '❌ No cumple',
                      style: pw.TextStyle(
                        font: ttf,
                        color: _respuestas[entry.key] == 1 ? PdfColors.green : PdfColors.red,
                      ),
                    ),
                  ),
                ],
              )),
            ],
          ),
          pw.SizedBox(height: 30),

          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: pw.BorderRadius.circular(5),
              ),
              child: pw.Text(
                'Resultado final: $respuestasPositivas/$totalPreguntas ($porcentaje%)',
                style: pw.TextStyle(font: ttf, fontSize: 16, fontWeight: pw.FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum PrintAction { saveLocal, share }