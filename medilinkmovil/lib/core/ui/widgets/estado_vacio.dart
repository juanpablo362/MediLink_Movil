import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/core/ui/widgets/superficie.dart';

class EstadoVacio extends StatelessWidget {
  const EstadoVacio({
    super.key,
    required this.titulo,
    required this.descripcion,
    this.onLimpiar,
  });
  final String titulo;
  final String descripcion;
  final VoidCallback? onLimpiar;
  @override
  Widget build(BuildContext context) => Superficie(
    child: Column(
      children: [
        const Icon(
          Icons.search_off_outlined,
          size: 36,
          color: medilinkTextoSecundario,
        ),
        const SizedBox(height: 16),
        Text(
          titulo,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Text(
          descripcion,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: medilinkTextoSecundario,
            fontSize: 16,
            height: 1.5,
          ),
        ),
        if (onLimpiar != null) ...[
          const SizedBox(height: 16),
          TextButton(
            onPressed: onLimpiar,
            child: const Text('Limpiar búsqueda'),
          ),
        ],
      ],
    ),
  );
}
