import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:medilinkmovil/core/api/resultados_api.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/core/ui/widgets/encabezado_paciente.dart';
import 'package:medilinkmovil/core/ui/widgets/icono_paciente.dart';
import 'package:medilinkmovil/core/ui/widgets/nota_demo.dart';
import 'package:medilinkmovil/core/ui/widgets/pagina_paciente.dart';
import 'package:medilinkmovil/core/ui/widgets/superficie.dart';

class AyudaPage extends StatelessWidget {
  const AyudaPage({super.key, this.contacto, this.esDemo = true});
  final ContactoLaboratorio? contacto;
  final bool esDemo;
  Future<void> _contactar(BuildContext context, Uri uri, String dato) async {
    try {
      if (await launchUrl(uri)) return;
    } catch (_) {
      /* Ofrecer copiar el contacto. */
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('No hay una aplicación disponible. $dato'),
        action: SnackBarAction(
          label: 'Copiar',
          onPressed: () => Clipboard.setData(ClipboardData(text: dato)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = esDemo
        ? const ContactoLaboratorio(
            nombre: 'Laboratorio Clínico Aurora',
            telefono: '55 0000 1200',
            correo: 'contacto@example.com',
          )
        : contacto;
    return Scaffold(
      appBar: AppBar(title: const Text('Ayuda y contacto')),
      body: SafeArea(
        child: PaginaPaciente(
          children: [
            const EncabezadoPaciente(
              titulo: '¿Te ayudamos?',
              descripcion: 'Tu laboratorio te acompaña en cada paso.',
              etiqueta: 'CERCA DE TI',
            ),
            Superficie(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: IconoPaciente(Icons.apartment_outlined),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    c?.nombre ?? 'Contacto no disponible',
                    style: const TextStyle(
                      color: medilinkInk,
                      fontSize: 25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (c == null)
                    const Padding(
                      padding: EdgeInsets.only(top: 16),
                      child: Text(
                        'Vuelve a tu cuenta y actualiza tus resultados para cargar los datos del laboratorio.',
                      ),
                    ),
                  if (c != null && c.telefono.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    FilledButton.icon(
                      onPressed: () => _contactar(
                        context,
                        Uri(
                          scheme: 'tel',
                          path: c.telefono.replaceAll(RegExp(r'[^+\d]'), ''),
                        ),
                        c.telefono,
                      ),
                      icon: const Icon(Icons.phone_outlined),
                      label: const Text('Llamar al laboratorio'),
                    ),
                    const SizedBox(height: 10),
                    SelectableText(c.telefono),
                  ],
                  if (c != null && c.correo.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => _contactar(
                        context,
                        Uri(scheme: 'mailto', path: c.correo),
                        c.correo,
                      ),
                      icon: const Icon(Icons.mail_outline),
                      label: const Text('Enviar correo'),
                    ),
                    const SizedBox(height: 10),
                    SelectableText(c.correo),
                  ],
                  if (esDemo)
                    const Padding(
                      padding: EdgeInsets.only(top: 14),
                      child: Text(
                        'Los datos de contacto son ficticios.',
                        style: TextStyle(
                          color: medilinkTextoSecundario,
                          fontSize: 14,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Preguntas frecuentes',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            for (final pregunta in [
              (
                '¿Cómo guardo mis resultados?',
                esDemo
                    ? 'Abre un estudio disponible, consulta su PDF de muestra y pulsa Guardar o compartir PDF.'
                    : 'Abre un estudio, elige un informe y pulsa Consultar PDF. Desde esa pantalla puedes guardar o compartir el archivo original.',
              ),
              (
                '¿Qué estudios puedo consultar?',
                esDemo
                    ? 'La demostración incluye resultados disponibles y estudios en proceso.'
                    : 'El laboratorio comparte los resultados ya liberados que corresponden a tu enlace. Pulsa Actualizar resultados para consultar cambios.',
              ),
              (
                '¿Puedo compartir mi enlace?',
                'El enlace permite consultar información personal. Compártelo solo con tu médico o una persona de confianza.',
              ),
              (
                '¿Qué pasa si mi enlace vence?',
                'Pide un enlace nuevo a tu laboratorio. Los enlaces vencidos o revocados dejan de permitir la consulta y descarga de archivos.',
              ),
            ])
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 20),
                title: Text(pregunta.$1),
                children: [
                  Text(
                    pregunta.$2,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.6,
                      color: medilinkTextoSecundario,
                    ),
                  ),
                ],
              ),
            NotaDemo(visible: esDemo),
          ],
        ),
      ),
    );
  }
}
