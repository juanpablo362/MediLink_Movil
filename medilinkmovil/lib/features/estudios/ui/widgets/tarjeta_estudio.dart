import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/core/ui/widgets/icono_paciente.dart';
import 'package:medilinkmovil/core/ui/widgets/superficie.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/ui/widgets/estado_pill.dart';

class TarjetaEstudio extends StatelessWidget {
  const TarjetaEstudio({
    super.key,
    required this.estudio,
    required this.onAbrir,
  });
  final Estudio estudio;
  final VoidCallback onAbrir;
  @override
  Widget build(BuildContext context) => Superficie(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconoPaciente(
              estudio.esImagen
                  ? Icons.layers_outlined
                  : Icons.description_outlined,
              calido: !estudio.disponible,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 9),
                child: Text(
                  estudio.categoria.toUpperCase(),
                  style: const TextStyle(
                    color: medilinkTextoSecundario,
                    fontSize: 12,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ),
            Flexible(
              flex: 2,
              child: Align(
                alignment: Alignment.topRight,
                child: EstadoPill(disponible: estudio.disponible),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          estudio.nombre,
          style: const TextStyle(
            color: medilinkInk,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          [
            estudio.folio,
            if (estudio.fecha.isNotEmpty) estudio.fecha,
          ].join(' · '),
          style: const TextStyle(color: medilinkTextoSecundario, fontSize: 14),
        ),
        if (estudio.medico.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.person_outline,
                size: 16,
                color: medilinkTextoSecundario,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  estudio.medico,
                  style: const TextStyle(
                    color: medilinkTextoSecundario,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        if (!estudio.disponible) ...[
          Text(
            'Entrega estimada: ${estudio.entrega}',
            style: const TextStyle(color: Color(0xFF80571E), fontSize: 14),
          ),
          const SizedBox(height: 10),
        ],
        FilledButton.icon(
          onPressed: onAbrir,
          icon: Icon(
            estudio.disponible ? Icons.visibility_outlined : Icons.schedule,
            size: 19,
          ),
          label: Text(
            estudio.disponible ? 'Ver resultado' : 'Consultar estado',
          ),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            backgroundColor: estudio.disponible ? medilinkInk : medilinkFondo,
            foregroundColor: estudio.disponible ? Colors.white : medilinkInk,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    ),
  );
}
