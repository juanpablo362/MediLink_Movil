import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:medilinkmovil/core/api/resultados_api.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/data/dicom_archivo.dart';

Uint8List _pintar(({DicomArchivo archivo, int frame, bool invertir}) entrada) =>
    entrada.archivo.png(entrada.frame, invertir: entrada.invertir);

class ImagenResultadoPage extends StatefulWidget {
  const ImagenResultadoPage({
    super.key,
    required this.estudio,
    required this.sesion,
  });
  final Estudio estudio;
  final SesionController sesion;
  @override
  State<ImagenResultadoPage> createState() => _ImagenResultadoPageState();
}

class _ImagenResultadoPageState extends State<ImagenResultadoPage> {
  final _transformacion = TransformationController();
  late Adjunto _adjunto = widget.estudio.imagenes.first;
  late Future<Uint8List> _original;
  Future<Uint8List>? _imagen;
  DicomArchivo? _dicom;
  String? _error;
  bool _cargando = true, _exportando = false, _invertido = false;
  int _frame = 0, _seleccionFrame = 0, _peticion = 0;
  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _peticion++;
    _transformacion.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    final peticion = ++_peticion;
    setState(() {
      _cargando = true;
      _error = null;
      _dicom = null;
      _imagen = null;
      _frame = 0;
      _seleccionFrame = 0;
      _invertido = false;
      _transformacion.value = Matrix4.identity();
    });
    _original = widget.sesion.archivo(widget.estudio, _adjunto);
    try {
      final bytes = await _original;
      if (!mounted || peticion != _peticion) return;
      final dicom = DicomArchivo.leer(bytes);
      setState(() {
        _dicom = dicom;
        _cargando = false;
        _renderizar();
      });
    } catch (e) {
      if (mounted && peticion == _peticion) {
        setState(() {
          _cargando = false;
          _error = e is ErrorApi
              ? e.mensaje
              : e is DicomNoCompatible
              ? e.mensaje
              : 'No pudimos abrir la imagen. Vuelve a intentar.';
        });
      }
    }
  }

  void _renderizar() {
    if (_dicom != null) {
      _imagen = compute(_pintar, (
        archivo: _dicom!,
        frame: _frame,
        invertir: _invertido,
      ));
    }
  }

  Future<void> _guardar() async {
    if (_exportando) return;
    setState(() => _exportando = true);
    try {
      final bytes = await _original;
      if (!mounted || !widget.sesion.activa) return;
      final render = context.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'application/dicom')],
          fileNameOverrides: [_adjunto.nombreSeguro],
          sharePositionOrigin: render == null
              ? null
              : render.localToGlobal(Offset.zero) & render.size,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is ErrorApi
                  ? e.mensaje
                  : 'No pudimos guardar el archivo. Vuelve a intentar.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _exportando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF101C1D),
    appBar: AppBar(
      title: const Text('Imágenes del estudio'),
      backgroundColor: const Color(0xFF18282A),
      foregroundColor: Colors.white,
    ),
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              widget.estudio.nombre,
              style: const TextStyle(color: Colors.white, fontSize: 20),
            ),
          ),
          if (widget.estudio.imagenes.length > 1)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: DropdownButton<Adjunto>(
                value: _adjunto,
                isExpanded: true,
                dropdownColor: const Color(0xFF18282A),
                style: const TextStyle(color: Colors.white),
                onChanged: _exportando
                    ? null
                    : (a) {
                        if (a != null) {
                          _adjunto = a;
                          _cargar();
                        }
                      },
                items: widget.estudio.imagenes
                    .map(
                      (a) => DropdownMenuItem(
                        value: a,
                        child: Text(
                          a.nombreSeguro,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          Expanded(
            child: _cargando
                ? const Center(
                    child: CircularProgressIndicator(
                      semanticsLabel: 'Descargando imagen',
                    ),
                  )
                : _error != null
                ? _fallo(_error!)
                : FutureBuilder<Uint8List>(
                    future: _imagen,
                    builder: (_, s) {
                      if (s.hasError) {
                        return _fallo(
                          'No pudimos representar esta imagen. Puedes guardar el archivo original.',
                        );
                      }
                      if (s.connectionState != ConnectionState.done ||
                          !s.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(
                            semanticsLabel: 'Preparando corte',
                          ),
                        );
                      }
                      return ClipRect(
                        child: InteractiveViewer(
                          transformationController: _transformacion,
                          minScale: 1,
                          maxScale: 6,
                          child: Center(
                            child: Image.memory(
                              s.data!,
                              gaplessPlayback: false,
                              fit: BoxFit.contain,
                              semanticLabel:
                                  'Corte ${_frame + 1} del estudio ${widget.estudio.nombre}',
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (_dicom != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Corte ${_frame + 1} de ${_dicom!.frames}',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Invertir imagen',
                    onPressed: () => setState(() {
                      _invertido = !_invertido;
                      _renderizar();
                    }),
                    icon: Icon(
                      Icons.contrast,
                      color: _invertido
                          ? const Color(0xFFFFC7B0)
                          : Colors.white,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Restablecer zoom',
                    onPressed: () => _transformacion.value = Matrix4.identity(),
                    icon: const Icon(
                      Icons.center_focus_strong,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            if (_dicom!.frames > 1)
              Slider(
                value: _seleccionFrame.toDouble(),
                max: (_dicom!.frames - 1).toDouble(),
                divisions: _dicom!.frames - 1,
                semanticFormatterCallback: (v) =>
                    'Corte ${v.round() + 1} de ${_dicom!.frames}',
                onChanged: (v) => setState(() => _seleccionFrame = v.round()),
                onChangeEnd: (_) => setState(() {
                  _frame = _seleccionFrame;
                  _renderizar();
                }),
              ),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                'DICOM · ${_dicom!.columnas} × ${_dicom!.filas} · Vista de consulta',
                style: const TextStyle(color: Color(0xFFB4C8BF), fontSize: 14),
              ),
            ),
          ],
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: _cargando || _exportando ? null : _guardar,
          icon: const Icon(Icons.save_alt),
          label: Text(
            _exportando
                ? 'Preparando archivo…'
                : 'Guardar archivo DICOM original',
          ),
        ),
      ),
    ),
  );
  Widget _fallo(String mensaje) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            mensaje,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _cargar,
            child: const Text(
              'Volver a intentar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    ),
  );
}
