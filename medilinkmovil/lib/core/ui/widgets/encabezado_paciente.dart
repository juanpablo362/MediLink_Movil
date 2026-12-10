import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';

class EncabezadoPaciente extends StatelessWidget {
  const EncabezadoPaciente({
    super.key,
    required this.titulo,
    required this.descripcion,
    this.etiqueta,
  });
  final String titulo;
  final String descripcion;
  final String? etiqueta;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 26),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (etiqueta != null) ...[
          Text(
            etiqueta!,
            style: const TextStyle(
              color: medilinkTextoSecundario,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 9),
        ],
        Text(
          titulo,
          style: const TextStyle(
            color: medilinkInk,
            fontSize: 32,
            height: 1.2,
            letterSpacing: -1.1,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          descripcion,
          style: const TextStyle(
            color: medilinkTextoSecundario,
            fontSize: 16,
            height: 1.5,
          ),
        ),
      ],
    ),
  );
}
