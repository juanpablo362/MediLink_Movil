import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/core/ui/widgets/encabezado_paciente.dart';
import 'package:medilinkmovil/core/ui/widgets/nota_demo.dart';
import 'package:medilinkmovil/core/ui/widgets/pagina_paciente.dart';
import 'package:medilinkmovil/core/ui/widgets/superficie.dart';

class CuentaPage extends StatelessWidget {
  const CuentaPage({
    super.key,
    required this.sesion,
    required this.onAyuda,
    required this.onAvisos,
  });
  final SesionController sesion;
  final VoidCallback onAyuda;
  final VoidCallback onAvisos;

  void _informacion(BuildContext context, String titulo, String mensaje) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _cerrar(BuildContext context) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Salir de MediLink?'),
        content: const Text(
          'Volverás a la pantalla de acceso. Los filtros y los avisos leídos de esta sesión se restablecerán.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Continuar aquí'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
    if (confirmado == true) sesion.cerrar();
  }

  @override
  Widget build(BuildContext context) {
    final p = sesion.paciente!;
    return PaginaPaciente(
      children: [
        const EncabezadoPaciente(
          titulo: 'Mi cuenta.',
          descripcion: 'Tu información, en un solo lugar.',
          etiqueta: 'ESTE ES TU ESPACIO',
        ),
        Superficie(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: const Color(0xFFE6EEE7),
                foregroundColor: medilinkInk,
                child: Text(
                  p.iniciales,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                p.nombreCompleto,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  color: medilinkInk,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                p.esDemo
                    ? 'Paciente de demostración'
                    : sesion.esCuenta
                    ? 'Cuenta de paciente'
                    : 'Acceso mediante enlace del laboratorio',
                style: TextStyle(color: medilinkTextoSecundario, fontSize: 14),
              ),
              const Divider(height: 36),
              if (p.nacimiento.isNotEmpty)
                _dato('Fecha de nacimiento', p.nacimiento),
              if (p.telefono.isNotEmpty) _dato('Teléfono', p.telefono),
              if (p.correo.isNotEmpty) _dato('Correo', p.correo),
              if (!p.esDemo)
                Text(
                  sesion.contacto?.nombre ??
                      'Resultados compartidos por tu laboratorio',
                  style: const TextStyle(fontSize: 16),
                ),
              const SizedBox(height: 4),
              const Text(
                'Para corregir algún dato, comunícate con tu laboratorio.',
                style: TextStyle(
                  color: medilinkTextoSecundario,
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Superficie(
          color: const Color(0xFFEDF4EF),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.shield_outlined, color: medilinkInk),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tu acceso personal',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      sesion.expiracion == null
                          ? 'Esta sesión de prueba vive en memoria y termina al cerrar la aplicación o salir.'
                          : sesion.esCuenta
                          ? 'Sesión vigente hasta ${_fecha(sesion.expiracion!)}.'
                          : 'Enlace vigente hasta ${_fecha(sesion.expiracion!)}. Compártelo solo con personas de confianza.',
                      style: const TextStyle(
                        color: medilinkTextoSecundario,
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        ListTile(
          leading: const Icon(Icons.notifications_outlined),
          title: const Text('Notificaciones'),
          trailing: const Icon(Icons.chevron_right),
          onTap: onAvisos,
        ),
        ListTile(
          leading: const Icon(Icons.local_shipping_outlined),
          title: const Text('Preferencia de entrega'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _informacion(
            context,
            'Preferencia de entrega',
            'Contacta a tu laboratorio para solicitar la entrega por enlace, correo o en sucursal.',
          ),
        ),
        ListTile(
          leading: const Icon(Icons.lock_outline),
          title: const Text('Privacidad'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _informacion(
            context,
            'Privacidad',
            'Cierra sesión si compartes el dispositivo. Comparte los enlaces de resultados solo con personas autorizadas para consultarlos.',
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onAyuda,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
          ),
          icon: const Icon(Icons.chat_bubble_outline),
          label: const Text('Ayuda y contacto'),
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: () => _cerrar(context),
          style: TextButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            foregroundColor: medilinkCoralDark,
          ),
          icon: const Icon(Icons.logout),
          label: const Text('Cerrar sesión'),
        ),
        NotaDemo(visible: p.esDemo),
      ],
    );
  }

  Widget _dato(String titulo, String valor) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(fontSize: 14, color: medilinkTextoSecundario),
        ),
        const SizedBox(height: 5),
        SelectableText(
          valor,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: medilinkInk,
          ),
        ),
      ],
    ),
  );
  String _fecha(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}
