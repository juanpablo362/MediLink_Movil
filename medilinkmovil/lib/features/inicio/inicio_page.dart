import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/session/paciente.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/core/ui/paciente_widgets.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/data/estudios_repositorio.dart';

class InicioPage extends StatelessWidget {
  const InicioPage({
    super.key,
    required this.paciente,
    required this.repositorio,
    required this.onEstudios,
    required this.onDetalle,
    required this.onAyuda,
  });
  final Paciente paciente;
  final EstudiosRepositorio repositorio;
  final ValueChanged<EstadoEstudio?> onEstudios;
  final ValueChanged<Estudio> onDetalle;
  final VoidCallback onAyuda;

  @override
  Widget build(BuildContext context) {
    final disponibles = repositorio.listar(
      pacienteId: paciente.id,
      estado: EstadoEstudio.lista,
    );
    final pendientes = repositorio.listar(
      pacienteId: paciente.id,
      estado: EstadoEstudio.enProceso,
    );
    return PaginaPaciente(
      children: [
        EncabezadoPaciente(
          titulo: 'Hola, ${paciente.nombre}.',
          descripcion: 'Tu información, más cerca de ti.',
          etiqueta: 'TU ESPACIO DE SALUD',
        ),
        _HeroResultados(
          cantidad: disponibles.length,
          esDemo: paciente.esDemo,
          onConsultar: () => onEstudios(EstadoEstudio.lista),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Tus estudios',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                  color: medilinkInk,
                ),
              ),
            ),
            TextButton(
              onPressed: () => onEstudios(null),
              child: const Text('Ver todos'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (disponibles.isNotEmpty)
          TarjetaEstudio(
            estudio: disponibles.first,
            onAbrir: () => onDetalle(disponibles.first),
          )
        else
          const EstadoVacio(
            titulo: 'Tu historial comienza aquí',
            descripcion:
                'Tus resultados aparecerán cuando el laboratorio los libere.',
          ),
        if (pendientes.isNotEmpty) ...[
          const SizedBox(height: 18),
          Superficie(
            color: const Color(0xFFF0F3EC),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    IconoPaciente(Icons.schedule, calido: true),
                    EstadoPill(disponible: false),
                  ],
                ),
                const SizedBox(height: 18),
                const Text(
                  'Estamos preparando\ntus resultados',
                  style: TextStyle(
                    color: medilinkInk,
                    fontSize: 23,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                    letterSpacing: -.5,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${pendientes.length} ${pendientes.length == 1 ? 'estudio en proceso' : 'estudios en proceso'} · ${pendientes.first.folio}',
                  style: const TextStyle(
                    color: medilinkTextoSecundario,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),
                const ProgresoEstudio(),
                const SizedBox(height: 22),
                const Divider(color: medilinkBorde),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 20,
                      color: medilinkTextoSecundario,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Entrega estimada',
                            style: TextStyle(
                              color: medilinkTextoSecundario,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            pendientes.first.entrega,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: medilinkInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => onEstudios(EstadoEstudio.enProceso),
                  child: const Text('Consultar estado'),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: onAyuda,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const IconoPaciente(Icons.chat_bubble_outline),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estamos para ayudarte',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Contacta a tu laboratorio',
                          style: TextStyle(
                            color: medilinkTextoSecundario,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 20),
                ],
              ),
            ),
          ),
        ),
        NotaDemo(visible: paciente.esDemo),
      ],
    );
  }
}

class _HeroResultados extends StatelessWidget {
  const _HeroResultados({
    required this.cantidad,
    required this.onConsultar,
    required this.esDemo,
  });
  final bool esDemo;
  final int cantidad;
  final VoidCallback onConsultar;
  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: medilinkInk,
      borderRadius: BorderRadius.circular(25),
    ),
    child: Stack(
      children: [
        const Positioned(
          right: -40,
          top: 50,
          child: ExcludeSemantics(
            child: Icon(
              Icons.task_outlined,
              size: 130,
              color: Color(0xFF53796A),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: Color(0xFFCBE3D4),
                  size: 17,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'TODO A UN TOQUE',
                    style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 1.2,
                      color: Color(0xFFCBE3D4),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              cantidad == 0
                  ? esDemo
                        ? 'Cuidamos cada\ndetalle.'
                        : 'Tus resultados,\nen un solo lugar.'
                  : 'Tus resultados\nestán listos.',
              style: const TextStyle(
                fontSize: 31,
                fontWeight: FontWeight.w600,
                height: 1.12,
                letterSpacing: -.8,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.only(right: 28),
              child: Text(
                cantidad == 0
                    ? esDemo
                          ? 'Consulta aquí el estado de tus estudios.'
                          : 'Aún no hay resultados liberados para este enlace.'
                    : 'Tienes $cantidad ${cantidad == 1 ? 'estudio disponible' : 'estudios disponibles'} para consultar.',
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.6,
                  color: Color(0xFFD1E1D9),
                ),
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: onConsultar,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFFDDC7),
                foregroundColor: medilinkInk,
                minimumSize: const Size(0, 49),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              icon: const Icon(Icons.folder_open_outlined, size: 20),
              label: const Text('Ver mis resultados'),
            ),
          ],
        ),
      ],
    ),
  );
}

class ProgresoEstudio extends StatelessWidget {
  const ProgresoEstudio({super.key, this.disponible = false});
  final bool disponible;
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        top: 11,
        left: 36,
        right: 36,
        child: Container(height: 2, color: medilinkBorde),
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _paso('Recibida', true)),
          Expanded(child: _paso('En proceso', true)),
          Expanded(child: _paso('Lista', disponible)),
        ],
      ),
    ],
  );
  Widget _paso(String texto, bool activo) => Column(
    children: [
      Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: activo ? const Color(0xFF60856A) : medilinkBorde,
        ),
        child: activo
            ? const Icon(Icons.check, size: 15, color: Colors.white)
            : null,
      ),
      const SizedBox(height: 8),
      Text(
        texto,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          color: activo ? medilinkInk : medilinkTextoSecundario,
        ),
      ),
    ],
  );
}
