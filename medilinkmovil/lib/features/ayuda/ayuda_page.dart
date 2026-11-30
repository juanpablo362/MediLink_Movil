import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/core/ui/paciente_widgets.dart';

class AyudaPage extends StatelessWidget {
  const AyudaPage({super.key});
  Future<void> _contactar(BuildContext context, Uri uri, String dato) async {
    try {
      if (await launchUrl(uri)) return;
    } catch (_) {
      /* Ofrecer el dato si el dispositivo no tiene una app compatible. */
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
  Widget build(BuildContext context) => Scaffold(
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
                const SizedBox(height: 22),
                const Text(
                  'TU LABORATORIO',
                  style: TextStyle(
                    color: medilinkTextoSecundario,
                    fontSize: 12,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Laboratorio Clínico Aurora',
                  style: TextStyle(
                    fontSize: 25,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: medilinkInk,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Av. de los Insurgentes 1200, Ciudad de México',
                  style: TextStyle(
                    fontSize: 16,
                    color: medilinkTextoSecundario,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => _contactar(
                    context,
                    Uri(scheme: 'tel', path: '+525500001200'),
                    '55 0000 1200',
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  icon: const Icon(Icons.phone_outlined),
                  label: const Text('Llamar al laboratorio'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _contactar(
                    context,
                    Uri(scheme: 'mailto', path: 'contacto@example.com'),
                    'contacto@example.com',
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  icon: const Icon(Icons.mail_outline),
                  label: const Text('Enviar correo'),
                ),
                const SizedBox(height: 16),
                const SelectableText(
                  '55 0000 1200 · contacto@example.com',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: medilinkTextoSecundario,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Los datos de contacto son ficticios.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: medilinkTextoSecundario,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Preguntas frecuentes',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: medilinkInk,
            ),
          ),
          const SizedBox(height: 12),
          for (final pregunta in const [
            (
              '¿Cómo guardo mis resultados?',
              'Abre un estudio disponible, toca Consultar PDF de muestra y después Guardar o compartir PDF. En un teléfono se abre la hoja del sistema; en web se descarga el documento.',
            ),
            (
              '¿Cuándo estarán listos mis estudios?',
              'El detalle de cada estudio en proceso muestra una fecha estimada de entrega. Si necesitas confirmar esa fecha, comunícate con tu laboratorio.',
            ),
            (
              '¿Puedo compartir mi enlace?',
              'El enlace permite consultar información personal. Compártelo únicamente con tu médico o una persona de confianza. También puedes compartir solo el PDF que descargaste.',
            ),
            (
              '¿Qué pasa si mi enlace vence?',
              'Pide un enlace nuevo a tu laboratorio. En este prototipo puedes explorar ese estado usando el código demo-vencido.',
            ),
            (
              '¿Estos datos son reales?',
              'No. El acceso, las identidades, los estudios, los avisos y los documentos son de demostración. La conexión con la API y las notificaciones push se implementarán después.',
            ),
          ])
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 20),
              title: Text(
                pregunta.$1,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    pregunta.$2,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.6,
                      color: medilinkTextoSecundario,
                    ),
                  ),
                ),
              ],
            ),
          const NotaDemo(),
        ],
      ),
    ),
  );
}
