import 'dart:io';

import 'package:medilinkmovil/core/api/resultados_api.dart';
import 'package:medilinkmovil/features/estudios/data/dicom_archivo.dart';

/// Comprobación de lectura sobre un enlace autorizado, sin imprimirlo ni guardarlo.
Future<void> main() async {
  final base = Platform.environment['MEDILINK_TEST_API'];
  final entrada = Platform.environment['MEDILINK_TEST_ENLACE'];
  if (base == null || entrada == null) {
    stderr.writeln(
      'Define MEDILINK_TEST_API y MEDILINK_TEST_ENLACE para una API y un enlace de pruebas.',
    );
    exitCode = 2;
    return;
  }
  final api = ResultadosApi(baseUrl: Uri.parse(base));
  try {
    final token = tokenDelEnlace(entrada);
    await api.contacto();
    final resultado = await api.resolver(token, 'comprobacion');
    var pdfs = 0, imagenes = 0;
    for (final estudio in resultado.estudios) {
      for (final adjunto in estudio.adjuntos) {
        final bytes = await api.archivo(token, adjunto);
        if (adjunto.tipo == 'pdf') {
          pdfs++;
        } else {
          final d = DicomArchivo.leer(bytes);
          final png = d.png(0);
          if (png.isEmpty) throw StateError('Imagen vacía.');
          imagenes++;
        }
      }
    }
    stdout.writeln(
      'Conexión real verificada: ${resultado.estudios.length} estudios, $pdfs PDF y $imagenes imágenes originales.',
    );
  } on ErrorApi catch (e) {
    stderr.writeln(e.mensaje);
    exitCode = 1;
  } on DicomNoCompatible catch (e) {
    stderr.writeln(e.mensaje);
    exitCode = 1;
  } catch (_) {
    stderr.writeln('La comprobación no pudo completarse.');
    exitCode = 1;
  } finally {
    api.close();
  }
}
