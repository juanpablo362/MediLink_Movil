import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import 'package:medilinkmovil/core/session/paciente_demo.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/data/informe_demo.dart';

class InformePage extends StatefulWidget {
  const InformePage({super.key, required this.estudio, required this.paciente});
  final Estudio estudio;
  final PacienteDemo paciente;
  @override
  State<InformePage> createState() => _InformePageState();
}

class _InformePageState extends State<InformePage> {
  late final Future<Uint8List> _pdf = const InformeDemo().generar(
    widget.estudio,
    widget.paciente,
  );
  bool _exportando = false;
  Future<void> _exportar() async {
    if (_exportando) return;
    setState(() => _exportando = true);
    try {
      final datos = await _pdf;
      final exportado = await Printing.sharePdf(
        bytes: datos,
        filename: '${widget.estudio.folio}-${widget.estudio.id}-demo.pdf',
      );
      if (!exportado && mounted) _error();
    } catch (_) {
      if (mounted) _error();
    } finally {
      if (mounted) setState(() => _exportando = false);
    }
  }

  void _error() => ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('No pudimos abrir la exportación. Intenta de nuevo.'),
    ),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Informe de muestra')),
    body: Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          color: medilinkCoralSoft,
          child: const Text(
            'Documento ficticio · Sin validez clínica',
            textAlign: TextAlign.center,
            style: TextStyle(color: medilinkCoralDark, fontSize: 14),
          ),
        ),
        Expanded(
          child: PdfPreview(
            build: (_) => _pdf,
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
          ),
        ),
      ],
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: FilledButton.icon(
          onPressed: _exportando ? null : _exportar,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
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
}
