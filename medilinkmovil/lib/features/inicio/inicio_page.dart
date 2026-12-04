import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/session/paciente.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/core/ui/paciente_widgets.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/data/estudios_repositorio.dart';

/// Resumen de los estudios del paciente. Recibe los datos cargados por la sesión
/// y delega la navegación a PacienteShell mediante funciones de retorno.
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
  // Un estado abre Estudios con ese filtro; null corresponde a «Ver todos».
  final ValueChanged<EstadoEstudio?> onEstudios;
  // PacienteShell abre el detalle del estudio o la pantalla de ayuda.
  final ValueChanged<Estudio> onDetalle;
  final VoidCallback onAyuda;

  @override
  Widget build(BuildContext context) {
    // Consulta los datos en memoria del paciente actual y los separa por estado.
    // La carga inicial y las actualizaciones desde la API las coordina la sesión.
    final disponibles = repositorio.listar(
      pacienteId: paciente.id,
      estado: EstadoEstudio.lista,
    );
    // La integración actual con la API carga únicamente resultados liberados.
    // Los datos de demostración también incluyen estudios en proceso.
    final pendientes = repositorio.listar(
      pacienteId: paciente.id,
      estado: EstadoEstudio.enProceso,
    );
    return PaginaPaciente(
      children: [
        EncabezadoPaciente(
          // Usa la primera palabra del nombre para personalizar el saludo.
          titulo: 'Hola, ${paciente.nombre.trim().split(RegExp(r'\s+')).first}',
          descripcion: 'Tu información, más cerca de ti.',
        ),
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
        // El resumen muestra el primer disponible en el orden del repositorio.
        // Al tocar su botón, se entrega ese mismo estudio a onDetalle.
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
        // Este bloque aparece cuando existen pendientes. Resume su cantidad
        // y toma el folio y la fecha de entrega del primero de la lista.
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
                  // Cambia a Estudios con el filtro «En proceso» seleccionado.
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
        // Identifica el contenido ficticio cuando se utiliza una sesión demo.
        NotaDemo(visible: paciente.esDemo),
      ],
    );
  }
}

/// Indicador visual reutilizado en Inicio y en el detalle de un pendiente.
/// Recibida y En proceso están activos; disponible activa también Lista.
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
