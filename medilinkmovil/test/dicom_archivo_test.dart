import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:medilinkmovil/features/estudios/data/dicom_archivo.dart';

import 'api_fixtures.dart';

void main() {
  for (final implicito in [false, true]) {
    test(
      'representa píxeles originales con VR ${implicito ? 'implícito' : 'explícito'}',
      () {
        final d = DicomArchivo.leer(dicomFixture(implicito: implicito));
        final imagen = img.decodePng(d.png(0))!;
        expect(imagen.width, 2);
        expect(imagen.height, 2);
        expect(imagen.getPixel(0, 0).r, 0);
        expect(imagen.getPixel(1, 1).r, 255);
      },
    );
  }
  test(
    'aplica MONOCHROME1 y la inversión del usuario sin cambiar el original',
    () {
      final original = dicomFixture(foto: 'MONOCHROME1');
      final d = DicomArchivo.leer(original);
      expect(img.decodePng(d.png(0))!.getPixel(0, 0).r, 255);
      expect(img.decodePng(d.png(0, invertir: true))!.getPixel(0, 0).r, 0);
      expect(d.bytes, original);
    },
  );
  test('representa imágenes de 16 bits con signo y múltiples cortes', () {
    final d = DicomArchivo.leer(
      dicomFixture(
        bits: 16,
        conSigno: true,
        frames: 2,
        valores: [-1000, -500, 0, 1000, 1000, 0, -500, -1000],
      ),
    );
    expect(d.frames, 2);
    expect(img.decodePng(d.png(0))!.getPixel(0, 0).r, 0);
    expect(img.decodePng(d.png(1))!.getPixel(0, 0).r, 255);
    expect(() => d.png(2), throwsA(isA<DicomNoCompatible>()));
  });
  test('omite las secuencias de metadatos de longitud indefinida', () {
    final d = DicomArchivo.leer(dicomFixture(secuencia: true));
    expect(img.decodePng(d.png(0))!.width, 2);
  });
  test('rechaza compresión y formatos no interpretables sin generar una ilustración', () {
    for (final bytes in [
      dicomFixture(sintaxis: '1.2.840.10008.1.2.4.50'),
      dicomFixture(foto: 'RGB'),
      Uint8List(100),
      dicomFixture(filas: 65535, columnas: 65535),
    ]) {
      expect(() => DicomArchivo.leer(bytes), throwsA(isA<DicomNoCompatible>()));
    }
    final truncado = dicomFixture();
    expect(
      () => DicomArchivo.leer(truncado.sublist(0, truncado.length - 2)),
      throwsA(isA<DicomNoCompatible>()),
    );
  });
}
