import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/session/paciente_demo.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/core/ui/paciente_widgets.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/ui/informe_page.dart';
import 'package:medilinkmovil/features/estudios/ui/imagen_demo_page.dart';
import 'package:medilinkmovil/features/inicio/inicio_page.dart';

class EstudioDetallePage extends StatelessWidget {
  const EstudioDetallePage({
    super.key,
    required this.estudio,
    required this.paciente,
  });
  final Estudio estudio;
  final PacienteDemo paciente;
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
                  _dato('Fecha de registro', estudio.fecha),
                  _dato('Médico solicitante', estudio.medico),
                  _dato('Laboratorio', estudio.lugar),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (estudio.disponible) ...[
              Superficie(
                color: const Color(0xFFEDF4EF),
                child: Row(
                  children: [
                    IconoPaciente(
                      estudio.esImagen
                          ? Icons.layers_outlined
                          : Icons.picture_as_pdf_outlined,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            estudio.esImagen
                                ? 'Imagen de muestra'
                                : 'Informe de laboratorio',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            estudio.esImagen
                                ? 'Simulación del visor de imágenes'
                                : 'PDF de demostración',
                            style: const TextStyle(
                              color: medilinkTextoSecundario,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => estudio.esImagen
                        ? ImagenDemoPage(estudio: estudio)
                        : InformePage(estudio: estudio, paciente: paciente),
                  ),
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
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
              Text(
                estudio.esImagen
                    ? 'El visor contiene una ilustración generada. No lee archivos DICOM ni representa imágenes clínicas.'
                    : 'El informe contiene datos ficticios. Puedes exportarlo desde la pantalla de consulta.',
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: medilinkTextoSecundario,
                ),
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
                        color: medilinkInk,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const ProgresoEstudio(),
                    const SizedBox(height: 24),
                    Text(
                      'Entrega estimada: ${estudio.entrega}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Podrás consultar el informe cuando el laboratorio libere los resultados.',
                      style: TextStyle(
                        color: medilinkTextoSecundario,
                        fontSize: 16,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const NotaDemo(),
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
          style: const TextStyle(
            color: medilinkInk,
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
        ),
      ],
    ),
  );
}
