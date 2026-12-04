import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:medilinkmovil/core/api/resultados_api.dart';

const tokenA = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
const tokenB = 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb';
Map<String, Object?> resultadosFixture({
  String nombre = 'Paciente real de prueba',
  String estudio = 'estudio-real',
  DateTime? expira,
}) => {
  'estado': 'ok',
  'pacienteNombre': nombre,
  'expira': (expira ?? DateTime.now().add(const Duration(hours: 1)))
      .toUtc()
      .toIso8601String(),
  'ordenes': [
    {
      'id': 'orden-real',
      'folio': 42,
      'fechaEntrega': '2026-12-03T18:00:00Z',
      'estudios': [
        {
          'estudioId': estudio,
          'clave': 'BH-REAL',
          'nombre': 'Biometría del servidor',
          'dicom': true,
          'adjuntos': [
            {
              'id': 'pdf-real',
              'nombre': 'informe-original.pdf',
              'tipo': 'pdf',
              'tamano': 1000,
              'fecha': '2026-12-03T17:00:00Z',
            },
            {
              'id': 'dicom-real',
              'nombre': 'imagen-original.dcm',
              'tipo': 'dicom',
              'tamano': 512,
              'fecha': '2026-12-03T17:00:00Z',
            },
          ],
        },
      ],
    },
  ],
};
http.Response jsonFixture(Object data, [int estado = 200]) => http.Response(
  jsonEncode(data),
  estado,
  headers: {'content-type': 'application/json; charset=utf-8'},
);
http.Response contactoFixture() => jsonFixture({
  'nombre': 'Laboratorio del servidor',
  'telefono': '5500001234',
  'correo': 'laboratorio@example.test',
});
ResultadosApi apiFixture({
  Future<http.Response> Function(http.Request request)? responder,
}) => ResultadosApi(
  baseUrl: Uri.parse('https://api.example.test/api/v1'),
  client: MockClient(
    responder ??
        (req) async => req.url.path.endsWith('/contacto')
            ? contactoFixture()
            : jsonFixture(resultadosFixture()),
  ),
);

Uint8List dicomFixture({
  bool implicito = false,
  int bits = 8,
  bool conSigno = false,
  String foto = 'MONOCHROME2',
  int frames = 1,
  List<int>? valores,
  String? sintaxis,
  int filas = 2,
  int columnas = 2,
  bool secuencia = false,
}) {
  final out = BytesBuilder();
  void u16(BytesBuilder b, int v) {
    final d = ByteData(2)..setUint16(0, v, Endian.little);
    b.add(d.buffer.asUint8List());
  }

  void u32(BytesBuilder b, int v) {
    final d = ByteData(4)..setUint32(0, v, Endian.little);
    b.add(d.buffer.asUint8List());
  }

  void elemento(
    int grupo,
    int tag,
    String vr,
    List<int> contenido, {
    bool meta = false,
  }) {
    final valor = [...contenido];
    if (valor.length.isOdd) valor.add(vr == 'UI' ? 0 : 32);
    u16(out, grupo);
    u16(out, tag);
    if (implicito && !meta) {
      u32(out, valor.length);
    } else {
      out.add(ascii.encode(vr));
      if (['OB', 'OW', 'SQ'].contains(vr)) {
        u16(out, 0);
        u32(out, valor.length);
      } else {
        u16(out, valor.length);
      }
    }
    out.add(valor);
  }

  List<int> us(int v) =>
      (ByteData(2)..setUint16(0, v, Endian.little)).buffer.asUint8List();
  out.add(Uint8List(128));
  out.add(ascii.encode('DICM'));
  elemento(
    2,
    0x10,
    'UI',
    ascii.encode(
      sintaxis ?? (implicito ? '1.2.840.10008.1.2' : '1.2.840.10008.1.2.1'),
    ),
    meta: true,
  );
  if (secuencia) {
    u16(out, 8);
    u16(out, 0x1110);
    if (!implicito) {
      out.add(ascii.encode('SQ'));
      u16(out, 0);
    }
    u32(out, 0xffffffff);
    u16(out, 0xfffe);
    u16(out, 0xe000);
    u32(out, 0xffffffff);
    elemento(8, 0x1150, 'UI', ascii.encode('1.2.3'));
    u16(out, 0xfffe);
    u16(out, 0xe00d);
    u32(out, 0);
    u16(out, 0xfffe);
    u16(out, 0xe0dd);
    u32(out, 0);
  }
  elemento(0x28, 2, 'US', us(1));
  elemento(0x28, 4, 'CS', ascii.encode(foto));
  if (frames > 1) elemento(0x28, 8, 'IS', ascii.encode('$frames'));
  elemento(0x28, 0x10, 'US', us(filas));
  elemento(0x28, 0x11, 'US', us(columnas));
  elemento(0x28, 0x100, 'US', us(bits));
  elemento(0x28, 0x101, 'US', us(bits));
  elemento(0x28, 0x102, 'US', us(bits - 1));
  elemento(0x28, 0x103, 'US', us(conSigno ? 1 : 0));
  final pixels = BytesBuilder();
  for (final v in valores ?? List.generate(4 * frames, (i) => (i * 85) % 256)) {
    if (bits == 8) {
      pixels.addByte(v & 255);
    } else {
      u16(pixels, v & 65535);
    }
  }
  elemento(0x7fe0, 0x10, bits == 8 ? 'OB' : 'OW', pixels.takeBytes());
  return out.takeBytes();
}
