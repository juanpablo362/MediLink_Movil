import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';

/// Ilustración procedural para probar controles, sin leer datos DICOM.
class ImagenDemoPage extends StatefulWidget {
  const ImagenDemoPage({super.key, required this.estudio});
  final Estudio estudio;
  @override
  State<ImagenDemoPage> createState() => _ImagenDemoPageState();
}

class _ImagenDemoPageState extends State<ImagenDemoPage> {
  final _transformacion = TransformationController();
  double _corte = 6;
  bool _invertido = false;
  @override
  void dispose() {
    _transformacion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF101C1D),
    appBar: AppBar(
      title: const Text('Imagen de muestra'),
      backgroundColor: const Color(0xFF18282A),
      foregroundColor: Colors.white,
    ),
    body: SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFFFFE5D9),
            padding: const EdgeInsets.all(14),
            child: const Text(
              'Ilustración simulada · Sin validez clínica',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF6C2B18), fontSize: 14),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Text(
              widget.estudio.nombre,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Text(
            'Pellizca para ampliar y arrastra para explorar',
            style: TextStyle(color: Color(0xFFB4C8BF), fontSize: 14),
          ),
          Expanded(
            child: ClipRect(
              child: InteractiveViewer(
                transformationController: _transformacion,
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: AspectRatio(
                    aspectRatio: .85,
                    child: CustomPaint(
                      painter: _ImagenPainter(
                        corte: _corte,
                        invertido: _invertido,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Corte ${_corte.round()} de 12',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                IconButton(
                  tooltip: 'Invertir imagen',
                  onPressed: () => setState(() => _invertido = !_invertido),
                  icon: Icon(
                    Icons.contrast,
                    color: _invertido ? const Color(0xFFFFC7B0) : Colors.white,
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
          Slider(
            semanticFormatterCallback: (v) => 'Corte ${v.round()} de 12',
            value: _corte,
            min: 1,
            max: 12,
            divisions: 11,
            onChanged: (v) => setState(() => _corte = v),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Text(
              'El visor clínico DICOM y sus archivos originales se integrarán en una etapa posterior.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFB4C8BF),
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _ImagenPainter extends CustomPainter {
  const _ImagenPainter({required this.corte, required this.invertido});
  final double corte;
  final bool invertido;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..color = invertido ? const Color(0xFFE6EDE8) : const Color(0xFF101C1D),
    );
    final centro = Offset(size.width / 2, size.height / 2);
    final radio = math.min(size.width, size.height) * .36;
    final tono = invertido ? const Color(0xFF24413A) : const Color(0xFFB4C8BF);
    final contorno = Paint()
      ..color = tono.withValues(alpha: .4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawOval(
      Rect.fromCenter(center: centro, width: radio * 2.1, height: radio * 2.5),
      contorno,
    );
    for (final lado in [-1, 1]) {
      final pulmon = Rect.fromCenter(
        center: centro + Offset(lado * radio * .45, -radio * .05),
        width: radio * .62,
        height: radio * (1.5 + corte / 70),
      );
      canvas.drawOval(pulmon, Paint()..color = tono.withValues(alpha: .16));
      canvas.drawOval(pulmon, contorno);
      for (var i = 0; i < 7; i++) {
        canvas.drawArc(
          Rect.fromCenter(
            center:
                centro +
                Offset(lado * radio * .2, -radio * .6 + i * radio * .22),
            width: radio * 1.5,
            height: radio * .6,
          ),
          lado == 1 ? -.5 : math.pi - .9,
          1.3,
          false,
          Paint()
            ..color = tono.withValues(alpha: .3)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
    }
    canvas.drawLine(
      centro + Offset(0, -radio),
      centro + Offset(0, radio),
      Paint()
        ..color = tono.withValues(alpha: .5)
        ..strokeWidth = 5,
    );
  }

  @override
  bool shouldRepaint(covariant _ImagenPainter oldDelegate) =>
      oldDelegate.corte != corte || oldDelegate.invertido != invertido;
}
