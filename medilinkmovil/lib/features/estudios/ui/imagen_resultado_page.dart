import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:medilinkmovil/core/api/resultados_api.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/view_models/imagen_resultado_view_model.dart';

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
  late final _modelo = ImagenResultadoViewModel(widget.estudio, widget.sesion);
  bool _exportando = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _modelo.dispose();
    _transformacion.dispose();
    super.dispose();
  }

  void _cargar({Adjunto? adjunto}) {
    _transformacion.value = Matrix4.identity();
    _modelo.cargar(adjunto: adjunto);
  }

  Future<void> _guardar() async {
    if (_exportando) return;
    setState(() => _exportando = true);
    try {
      final bytes = await _modelo.original;
      if (!mounted || !widget.sesion.activa) return;
      final render = context.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'application/dicom')],
          fileNameOverrides: [_modelo.adjunto.nombreSeguro],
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
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _modelo,
    builder: (context, _) => _contenido(context),
  );

  Widget _contenido(BuildContext context) => Scaffold(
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
                value: _modelo.adjunto,
                isExpanded: true,
                dropdownColor: const Color(0xFF18282A),
                style: const TextStyle(color: Colors.white),
                onChanged: _exportando
                    ? null
                    : (a) {
                        if (a != null) {
                          _cargar(adjunto: a);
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
            child: _modelo.cargando
                ? const Center(
                    child: CircularProgressIndicator(
                      semanticsLabel: 'Descargando imagen',
                    ),
                  )
                : _modelo.error != null
                ? _fallo(_modelo.error!)
                : FutureBuilder<Uint8List>(
                    future: _modelo.imagen,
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
                                  'Corte ${_modelo.frame + 1} del estudio ${widget.estudio.nombre}',
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (_modelo.dicom != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Corte ${_modelo.frame + 1} de ${_modelo.dicom!.frames}',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Invertir imagen',
                    onPressed: _modelo.invertir,
                    icon: Icon(
                      Icons.contrast,
                      color: _modelo.invertido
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
            if (_modelo.dicom!.frames > 1)
              Slider(
                value: _modelo.seleccionFrame.toDouble(),
                max: (_modelo.dicom!.frames - 1).toDouble(),
                divisions: _modelo.dicom!.frames - 1,
                semanticFormatterCallback: (v) =>
                    'Corte ${v.round() + 1} de ${_modelo.dicom!.frames}',
                onChanged: (v) => _modelo.seleccionarFrame(v.round()),
                onChangeEnd: (_) => _modelo.confirmarFrame(),
              ),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                'DICOM · ${_modelo.dicom!.columnas} × ${_modelo.dicom!.filas} · Vista de consulta',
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
          onPressed: _modelo.cargando || _exportando ? null : _guardar,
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
