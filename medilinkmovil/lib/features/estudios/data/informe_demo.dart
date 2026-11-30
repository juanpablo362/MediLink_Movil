import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:medilinkmovil/core/session/paciente_demo.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';

/// Genera un documento de muestra en memoria; nunca incluye valores clínicos.
class InformeDemo {
  const InformeDemo();

  Future<Uint8List> generar(Estudio estudio, PacienteDemo paciente) async {
    if (!estudio.disponible ||
        estudio.esImagen ||
        estudio.pacienteId != paciente.id) {
      throw StateError('El informe no está disponible para este paciente.');
    }
    final tinta = PdfColor.fromHex('#1c3c42');
    final doc = pw.Document(
      title: 'MediLink - ${estudio.nombre}',
      author: 'MediLink - Demostración',
    );
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(48),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'MediLink',
              style: pw.TextStyle(
                color: tinta,
                fontSize: 28,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              'Laboratorio Clínico Aurora',
              style: const pw.TextStyle(fontSize: 13),
            ),
            pw.SizedBox(height: 28),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(14),
              color: PdfColor.fromHex('#fff0e6'),
              child: pw.Text(
                'DOCUMENTO DE DEMOSTRACIÓN',
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                  color: tinta,
                ),
              ),
            ),
            pw.SizedBox(height: 28),
            pw.Text(
              estudio.nombre,
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
                color: tinta,
              ),
            ),
            pw.SizedBox(height: 24),
            for (final fila in <String, String>{
              'Paciente': paciente.nombreCompleto,
              'Folio': estudio.folio,
              'Fecha de registro': estudio.fecha,
              'Área': estudio.categoria,
              'Médico solicitante': estudio.medico,
            }.entries) ...[
              pw.Text(
                '${fila.key}: ${fila.value}',
                style: const pw.TextStyle(fontSize: 12),
              ),
              pw.SizedBox(height: 12),
            ],
            pw.SizedBox(height: 25),
            pw.Divider(color: PdfColors.grey300),
            pw.SizedBox(height: 20),
            pw.Text(
              'Este documento muestra el recorrido de consulta y exportación de resultados en el prototipo móvil de MediLink. Todos los datos son ficticios.',
              style: const pw.TextStyle(fontSize: 13, lineSpacing: 5),
            ),
            pw.SizedBox(height: 18),
            pw.Text(
              'No contiene mediciones, diagnósticos ni resultados clínicos. No es válido para atención médica.',
              style: const pw.TextStyle(fontSize: 13, lineSpacing: 5),
            ),
            pw.Spacer(),
            pw.Text(
              'Prototipo Flutter | Sin conexión a servicios clínicos',
              style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 10),
            ),
          ],
        ),
      ),
    );
    return doc.save();
  }
}
