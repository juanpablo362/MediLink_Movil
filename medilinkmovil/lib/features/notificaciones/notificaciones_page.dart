import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/core/ui/paciente_widgets.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';

class NotificacionesPage extends StatelessWidget {
  const NotificacionesPage({
    super.key,
    required this.estudios,
    required this.leidos,
    required this.onAbrir,
    required this.onMarcarTodos,
    this.esDemo = true,
  });
  final List<Estudio> estudios;
  final Set<String> leidos;
  final ValueChanged<Estudio> onAbrir;
  final VoidCallback onMarcarTodos;
  final bool esDemo;
  @override
  Widget build(BuildContext context) {
    final pendientes = estudios.where((e) => !leidos.contains(e.id)).length;
    return PaginaPaciente(
      children: [
        const EncabezadoPaciente(
          titulo: 'Tus avisos.',
          descripcion: 'Novedades sobre tus estudios.',
          etiqueta: 'AL TANTO DE TU SALUD',
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                '$pendientes sin leer',
                style: const TextStyle(
                  color: medilinkTextoSecundario,
                  fontSize: 14,
                ),
              ),
            ),
            TextButton(
              onPressed: pendientes > 0 ? onMarcarTodos : null,
              child: const Text('Marcar como leídos'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        for (final e in estudios) ...[
          Material(
            color: leidos.contains(e.id)
                ? Colors.white
                : const Color(0xFFEDF4EF),
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: () => onAbrir(e),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconoPaciente(
                          e.disponible ? Icons.task_alt : Icons.schedule,
                          calido: !e.disponible,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            e.disponible
                                ? 'Tu resultado está listo'
                                : 'Recibimos tu orden',
                            style: const TextStyle(
                              color: medilinkInk,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (!leidos.contains(e.id))
                          const Padding(
                            padding: EdgeInsets.only(left: 8),
                            child: Icon(
                              Icons.circle,
                              size: 8,
                              color: medilinkCoralDark,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      e.nombre,
                      style: const TextStyle(fontSize: 16, height: 1.4),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${e.folio} · ${e.fecha}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: medilinkTextoSecundario,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      leidos.contains(e.id)
                          ? 'Leído · Toca para consultar'
                          : 'Sin leer · Toca para consultar',
                      style: const TextStyle(
                        fontSize: 12,
                        color: medilinkTextoSecundario,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (estudios.isEmpty)
          const EstadoVacio(
            titulo: 'Todo al día',
            descripcion: 'Aquí encontrarás los avisos sobre tus estudios.',
          ),
        const SizedBox(height: 12),
        Text(
          esDemo
              ? 'Avisos simulados en este dispositivo. Este prototipo no envía notificaciones push.'
              : 'Puedes consultar las novedades con Actualizar resultados. Los avisos push todavía no están disponibles.',
          style: TextStyle(
            color: medilinkTextoSecundario,
            fontSize: 14,
            height: 1.6,
          ),
        ),
        NotaDemo(visible: esDemo),
      ],
    );
  }
}
