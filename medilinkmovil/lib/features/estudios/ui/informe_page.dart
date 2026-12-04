import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import 'package:medilinkmovil/core/api/resultados_api.dart';
import 'package:medilinkmovil/core/session/paciente.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/data/informe_demo.dart';

class InformePage extends StatefulWidget {
  const InformePage({
    super.key,
    required this.estudio,
    required this.paciente,
    this.sesion,
  });
  final Estudio estudio;
  final Paciente paciente;
  final SesionController? sesion;
  @override
  State<InformePage> createState() => _InformePageState();
}

class _InformePageState extends State<InformePage> {
  Adjunto? _adjunto;
  late Future<Uint8List> _pdf;
  bool _exportando = false;
  @override
  void initState() {
    super.initState();
    _adjunto = widget.estudio.pdfs.firstOrNull;
    _pdf = _cargar();
  }

  Future<Uint8List> _cargar() {
    if (!widget.estudio.origenApi) {
      return const InformeDemo().generar(widget.estudio, widget.paciente);
    }
    if (_adjunto == null || widget.sesion == null) {
      return Future.error(const ErrorApi('No hay un informe disponible.'));
    }
    return widget.sesion!.archivo(widget.estudio, _adjunto!);
  }

  Future<void> _exportar() async {
    if (_exportando) return;
    setState(() => _exportando = true);
    try {
      final datos = await _pdf;
      if (!mounted) return;
      if (widget.estudio.origenApi && widget.sesion?.activa != true) return;
      final ok = await Printing.sharePdf(
        bytes: datos,
        filename:
            _adjunto?.nombreSeguro ??
            '${widget.estudio.folio}-${widget.estudio.id}-demo.pdf',
      );
      if (!ok && mounted) {
        _error('No pudimos abrir la exportación. Intenta de nuevo.');
      }
    } catch (e) {
      if (mounted) {
        _error(
          e is ErrorApi
              ? e.mensaje
              : 'No pudimos exportar el informe. Vuelve a intentar.',
        );
      }
    } finally {
      if (mounted) setState(() => _exportando = false);
    }
  }

  void _error(String mensaje) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensaje)));
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.estudio.origenApi ? 'Informe del estudio' : 'Informe de muestra',
      ),
    ),
    body: Column(
      children: [
        if (!widget.estudio.origenApi)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            color: medilinkCoralSoft,
            child: const Text(
              'Documento ficticio · Sin validez clínica',
              textAlign: TextAlign.center,
              style: TextStyle(color: medilinkCoralDark),
            ),
          ),
        if (widget.estudio.pdfs.length > 1)
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButton<Adjunto>(
              value: _adjunto,
              isExpanded: true,
              onChanged: _exportando
                  ? null
                  : (a) {
                      if (a != null) {
                        setState(() {
                          _adjunto = a;
                          _pdf = _cargar();
                        });
                      }
                    },
              items: widget.estudio.pdfs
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
          child: FutureBuilder<Uint8List>(
            future: _pdf,
            builder: (context, snapshot) {
              if (snapshot.hasError) return _fallo(snapshot.error);
              if (snapshot.connectionState != ConnectionState.done ||
                  !snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: 'Descargando informe',
                  ),
                );
              }
              return PdfPreview(
                key: ValueKey(_adjunto?.id),
                build: (_) async => snapshot.data!,
                allowPrinting: false,
                allowSharing: false,
                canChangePageFormat: false,
                canChangeOrientation: false,
                canDebug: false,
                maxPageWidth: 720,
                useActions: false,
                onError: (_, _) => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No pudimos mostrar la vista previa. Puedes exportar el PDF para abrirlo en tu dispositivo.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: FilledButton.icon(
          onPressed: _exportando ? null : _exportar,
          icon: _exportando
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.ios_share_outlined),
          label: Text(
            _exportando ? 'Preparando PDF…' : 'Guardar o compartir PDF',
          ),
        ),
      ),
    ),
  );
  Widget _fallo(Object? e) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            e is ErrorApi ? e.mensaje : 'No pudimos cargar el informe.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => setState(() => _pdf = _cargar()),
            child: const Text('Volver a intentar'),
          ),
        ],
      ),
    ),
  );
}
