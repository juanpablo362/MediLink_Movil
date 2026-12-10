import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

class DicomNoCompatible implements Exception {
  const DicomNoCompatible(this.mensaje);
  final String mensaje;
  @override
  String toString() => mensaje;
}

/// Vista de consulta para Part 10 monocromo sin compresión, little endian.
/// Los formatos no interpretables se conservan para exportar el original.
class DicomArchivo {
  DicomArchivo._(
    this.bytes,
    this.filas,
    this.columnas,
    this.frames,
    this.bits,
    this.bitsGuardados,
    this.bitAlto,
    this.conSigno,
    this.monocromo1,
    this.pendiente,
    this.intercepto,
    this.centro,
    this.ancho,
    this.pixelOffset,
  );
  final Uint8List bytes;
  final int filas, columnas, frames, bits, bitsGuardados, bitAlto, pixelOffset;
  final bool conSigno, monocromo1;
  final double pendiente, intercepto;
  final double? centro, ancho;

  factory DicomArchivo.leer(Uint8List bytes) => _Lector(bytes).leer();

  Uint8List png(int frame, {bool invertir = false}) {
    if (frame < 0 || frame >= frames) {
      throw const DicomNoCompatible('El corte seleccionado no existe.');
    }
    final datos = ByteData.sublistView(bytes);
    final inicio = pixelOffset + frame * filas * columnas * (bits ~/ 8);
    final valores = Float64List(filas * columnas);
    var minimo = double.infinity, maximo = double.negativeInfinity;
    final mascara = (1 << bitsGuardados) - 1;
    for (var i = 0; i < valores.length; i++) {
      final raw = bits == 8
          ? datos.getUint8(inicio + i)
          : datos.getUint16(inicio + i * 2, Endian.little);
      var valor = (raw >> (bitAlto + 1 - bitsGuardados)) & mascara;
      if (conSigno && valor >= (1 << (bitsGuardados - 1))) {
        valor -= 1 << bitsGuardados;
      }
      final transformado = valor * pendiente + intercepto;
      if (!transformado.isFinite) {
        throw const DicomNoCompatible(
          'El archivo contiene valores de imagen inválidos.',
        );
      }
      valores[i] = transformado;
      minimo = math.min(minimo, transformado);
      maximo = math.max(maximo, transformado);
    }
    final c = centro ?? (minimo + maximo + 1) / 2;
    final w = ancho ?? math.max(1.0, maximo - minimo + 1);
    final imagen = img.Image(width: columnas, height: filas, numChannels: 1);
    for (var i = 0; i < valores.length; i++) {
      final x = valores[i];
      final normal = w == 1
          ? (x > c - .5 ? 255.0 : 0.0)
          : ((x - (c - .5)) / (w - 1) + .5) * 255;
      var gris = normal.clamp(0, 255).round();
      if (monocromo1 != invertir) gris = 255 - gris;
      imagen.setPixelRgb(i % columnas, i ~/ columnas, gris, gris, gris);
    }
    return Uint8List.fromList(img.encodePng(imagen));
  }
}

class _Elemento {
  const _Elemento(this.tag, this.valor, this.longitud);
  final int tag, valor, longitud;
  int get fin => valor + longitud;
}

class _Lector {
  _Lector(this.bytes) : datos = ByteData.sublistView(bytes);
  final Uint8List bytes;
  final ByteData datos;
  bool explicito = true;
  final Map<int, _Elemento> elementos = {};
  bool tieneVoiLut = false;
  void _rango(int posicion, int longitud) {
    if (posicion < 0 || longitud < 0 || posicion + longitud > bytes.length) {
      throw const DicomNoCompatible(
        'El archivo DICOM está incompleto o dañado.',
      );
    }
  }

  int _u16(int p) {
    _rango(p, 2);
    return datos.getUint16(p, Endian.little);
  }

  int _u32(int p) {
    _rango(p, 4);
    return datos.getUint32(p, Endian.little);
  }

  _Elemento _elemento(int p, {bool? vrExplicito}) {
    _rango(p, 8);
    final tag = (_u16(p) << 16) | _u16(p + 2);
    if (!(vrExplicito ?? explicito) || tag >> 16 == 0xfffe) {
      return _Elemento(tag, p + 8, _u32(p + 4));
    }
    final vr = String.fromCharCodes(bytes.sublist(p + 4, p + 6));
    if (!RegExp(r'^[A-Z]{2}$').hasMatch(vr)) {
      throw const DicomNoCompatible('La codificación DICOM no es compatible.');
    }
    final largo = const {
      'OB',
      'OD',
      'OF',
      'OL',
      'OV',
      'OW',
      'SQ',
      'UC',
      'UR',
      'UT',
      'UN',
      'SV',
      'UV',
    }.contains(vr);
    return largo
        ? _Elemento(tag, p + 12, _u32(p + 8))
        : _Elemento(tag, p + 8, _u16(p + 6));
  }

  String _texto(_Elemento e) {
    _rango(e.valor, e.longitud);
    return String.fromCharCodes(bytes.sublist(e.valor, e.fin))
        .replaceAll('\u0000', '')
        .trim();
  }

  int _saltarIndefinido(int p, int fin, int profundidad) {
    if (profundidad > 32) {
      throw const DicomNoCompatible(
        'La estructura del archivo DICOM es demasiado compleja.',
      );
    }
    var elementosLeidos = 0;
    while (p < bytes.length && elementosLeidos++ < 100000) {
      final e = _elemento(p);
      if (e.tag == fin) {
        if (e.longitud != 0) {
          throw const DicomNoCompatible('El archivo DICOM está dañado.');
        }
        return e.valor;
      }
      if (e.longitud == 0xffffffff) {
        p = _saltarIndefinido(
          e.valor,
          e.tag == 0xfffee000 ? 0xfffee00d : 0xfffee0dd,
          profundidad + 1,
        );
      } else {
        _rango(e.valor, e.longitud);
        p = e.fin;
      }
    }
    throw const DicomNoCompatible('El archivo DICOM está incompleto.');
  }

  int _numero(int tag, [int defecto = 0]) {
    final e = elementos[tag];
    if (e != null && e.longitud != 2) {
      throw const DicomNoCompatible(
        'El archivo contiene metadatos de imagen inválidos.',
      );
    }
    return e == null ? defecto : _u16(e.valor);
  }

  double? _decimal(int tag) {
    final e = elementos[tag];
    if (e == null) return null;
    final numero = double.tryParse(_texto(e).split('\\').first);
    if (numero == null || !numero.isFinite) {
      throw const DicomNoCompatible(
        'El archivo contiene valores de visualización inválidos.',
      );
    }
    return numero;
  }

  DicomArchivo leer() {
    if (bytes.length < 132 ||
        String.fromCharCodes(bytes.sublist(128, 132)) != 'DICM') {
      throw const DicomNoCompatible(
        'Este archivo no tiene cabecera DICOM Part 10.',
      );
    }
    var p = 132;
    String? sintaxis;
    while (p + 8 <= bytes.length && _u16(p) == 2) {
      final e = _elemento(p, vrExplicito: true);
      _rango(e.valor, e.longitud);
      if (e.tag == 0x00020010) sintaxis = _texto(e);
      p = e.fin;
    }
    if (!['1.2.840.10008.1.2', '1.2.840.10008.1.2.1'].contains(sintaxis)) {
      throw const DicomNoCompatible(
        'Este archivo usa compresión u otra codificación. Guarda el original para abrirlo en un visor DICOM compatible.',
      );
    }
    explicito = sintaxis == '1.2.840.10008.1.2.1';
    var leidos = 0;
    while (p + 8 <= bytes.length && leidos++ < 100000) {
      final e = _elemento(p);
      if (e.tag == 0x00283010) tieneVoiLut = true;
      if (e.tag == 0x52009229 || e.tag == 0x52009230 || e.tag == 0x00283000) {
        throw const DicomNoCompatible(
          'Este archivo utiliza transformaciones avanzadas. Abre el original en un visor DICOM compatible.',
        );
      }
      if (e.longitud == 0xffffffff) {
        if (e.tag == 0x7fe00010) {
          throw const DicomNoCompatible(
            'El archivo contiene píxeles encapsulados no compatibles.',
          );
        }
        p = _saltarIndefinido(e.valor, 0xfffee0dd, 0);
        continue;
      }
      _rango(e.valor, e.longitud);
      elementos[e.tag] = e;
      p = e.fin;
      if (e.tag == 0x7fe00010) break;
    }
    final filas = _numero(0x00280010), columnas = _numero(0x00280011);
    final bits = _numero(0x00280100),
        guardados = _numero(0x00280101, bits),
        alto = _numero(0x00280102, guardados - 1);
    final representacion = _numero(0x00280103),
        muestras = _numero(0x00280002, 1);
    final foto = elementos[0x00280004] == null
        ? ''
        : _texto(elementos[0x00280004]!);
    final frames = elementos[0x00280008] == null
        ? 1
        : int.tryParse(_texto(elementos[0x00280008]!)) ?? 0;
    final funcion = elementos[0x00281056] == null
        ? 'LINEAR'
        : _texto(elementos[0x00281056]!);
    if (filas < 1 ||
        columnas < 1 ||
        filas * columnas > 16000000 ||
        frames < 1 ||
        frames > 512) {
      throw const DicomNoCompatible(
        'Las dimensiones del archivo superan los límites del visor móvil.',
      );
    }
    if (![8, 16].contains(bits) ||
        guardados < 1 ||
        guardados > bits ||
        alto < guardados - 1 ||
        alto >= bits ||
        ![0, 1].contains(representacion) ||
        muestras != 1 ||
        !['MONOCHROME1', 'MONOCHROME2'].contains(foto) ||
        funcion != 'LINEAR') {
      throw const DicomNoCompatible(
        'Este formato de imagen no es compatible con la vista móvil. Puedes guardar el archivo original.',
      );
    }
    final pixels = elementos[0x7fe00010];
    if (pixels == null ||
        pixels.longitud < filas * columnas * frames * (bits ~/ 8)) {
      throw const DicomNoCompatible(
        'El archivo no contiene todos los píxeles de la imagen.',
      );
    }
    final centro = _decimal(0x00281050), ancho = _decimal(0x00281051);
    if ((centro == null) != (ancho == null) || (ancho != null && ancho < 1)) {
      throw const DicomNoCompatible(
        'Los parámetros de visualización del archivo no son válidos.',
      );
    }
    if (tieneVoiLut && centro == null) {
      throw const DicomNoCompatible(
        'La tabla de visualización de este archivo requiere un visor DICOM compatible.',
      );
    }
    return DicomArchivo._(
      bytes,
      filas,
      columnas,
      frames,
      bits,
      guardados,
      alto,
      representacion == 1,
      foto == 'MONOCHROME1',
      _decimal(0x00281053) ?? 1,
      _decimal(0x00281052) ?? 0,
      centro,
      ancho,
      pixels.valor,
    );
  }
}
