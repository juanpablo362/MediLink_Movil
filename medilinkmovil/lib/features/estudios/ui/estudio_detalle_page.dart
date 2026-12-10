import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/session/paciente.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/core/ui/widgets/nota_demo.dart';
import 'package:medilinkmovil/core/ui/widgets/pagina_paciente.dart';
import 'package:medilinkmovil/core/ui/widgets/superficie.dart';
import 'package:medilinkmovil/features/estudios/ui/widgets/estado_pill.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/ui/informe_page.dart';
import 'package:medilinkmovil/features/estudios/ui/imagen_demo_page.dart';
import 'package:medilinkmovil/features/estudios/ui/imagen_resultado_page.dart';
import 'package:medilinkmovil/features/inicio/ui/inicio_page.dart';

class EstudioDetallePage extends StatelessWidget {
  const EstudioDetallePage({
    super.key,
    required this.estudio,
    required this.paciente,
    this.sesion,
  });
  final Estudio estudio;
  final Paciente paciente;
  final SesionController? sesion;
  @override
  Widget build(BuildContext context) {
    if (estudio.pacienteId != paciente.id) {
      return Scaffold(
        appBar: AppBar(title: const Text('Sin acceso')),
        body: const Center(child: Text('Este estudio no está disponible.')),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del estudio')),
      body: SafeArea(
        child: PaginaPaciente(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: EstadoPill(disponible: estudio.disponible),
            ),
            const SizedBox(height: 22),
            Text(
              estudio.nombre,
              style: const TextStyle(
                color: medilinkInk,
                fontSize: 30,
                fontWeight: FontWeight.w600,
                height: 1.2,
                letterSpacing: -.7,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${estudio.categoria} · ${estudio.folio}',
              style: const TextStyle(
                color: medilinkTextoSecundario,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 26),
            Superficie(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _dato('Paciente', paciente.nombreCompleto),
                  if (estudio.fecha.isNotEmpty)
                    _dato('Fecha de registro', estudio.fecha),
                  if (estudio.entrega.isNotEmpty)
                    _dato(
                      estudio.origenApi && estudio.disponible
                          ? 'Fecha de entrega'
                          : 'Entrega estimada',
                      estudio.entrega,
                    ),
                  if (estudio.medico.isNotEmpty)
                    _dato('Médico solicitante', estudio.medico),
                  if ((sesion?.contacto?.nombre ?? estudio.lugar).isNotEmpty)
                    _dato(
                      'Laboratorio',
                      sesion?.contacto?.nombre ?? estudio.lugar,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            if (estudio.disponible && estudio.origenApi) ...[
              const Text(
                'Archivos del estudio',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              for (final a in estudio.adjuntos)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    a.tipo == 'pdf'
                        ? Icons.picture_as_pdf_outlined
                        : Icons.layers_outlined,
                  ),
                  title: Text(a.nombreSeguro),
                  subtitle: Text(
                    '${a.tipo.toUpperCase()} · ${(a.tamano / 1024).ceil()} KB',
                  ),
                ),
              if (estudio.pdfs.isNotEmpty)
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => InformePage(
                        estudio: estudio,
                        paciente: paciente,
                        sesion: sesion,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('Consultar PDF'),
                ),
              if (estudio.imagenes.isNotEmpty) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ImagenResultadoPage(
                        estudio: estudio,
                        sesion: sesion!,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.layers_outlined),
                  label: const Text('Ver imágenes del estudio'),
                ),
              ],
              if (estudio.adjuntos.isEmpty)
                const Text(
                  'No hay archivos disponibles para este estudio. Actualiza tus resultados o contacta al laboratorio.',
                ),
            ] else if (estudio.disponible) ...[
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => estudio.esImagen
                        ? ImagenDemoPage(estudio: estudio)
                        : InformePage(estudio: estudio, paciente: paciente),
                  ),
                ),
                icon: Icon(
                  estudio.esImagen
                      ? Icons.layers_outlined
                      : Icons.picture_as_pdf_outlined,
                ),
                label: Text(
                  estudio.esImagen
                      ? 'Explorar imagen de muestra'
                      : 'Consultar PDF de muestra',
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Contenido de demostración con datos ficticios.',
                style: TextStyle(color: medilinkTextoSecundario),
              ),
            ] else ...[
              Superficie(
                color: const Color(0xFFF0F3EC),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tu estudio está en proceso',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const ProgresoEstudio(),
                    const SizedBox(height: 22),
                    Text('Entrega estimada: ${estudio.entrega}'),
                    const SizedBox(height: 12),
                    const Text(
                      'Podrás consultar el informe cuando el laboratorio libere los resultados.',
                    ),
                  ],
                ),
              ),
            ],
            NotaDemo(visible: paciente.esDemo),
          ],
        ),
      ),
    );
  }

  Widget _dato(String titulo, String valor) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(color: medilinkTextoSecundario, fontSize: 14),
        ),
        const SizedBox(height: 5),
        Text(
          valor,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ],
    ),
  );
}
