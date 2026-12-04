import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';

class NotificacionesPage extends StatefulWidget {
  const NotificacionesPage({super.key});

  @override
  State<NotificacionesPage> createState() => _NotificacionesPageState();
}

class _NotificacionesPageState extends State<NotificacionesPage> {
  final List<_Notificacion> _notificaciones = [
    _Notificacion(
      titulo: 'Tus resultados ya están listos',
      detalle: 'Orden ML-01040',
      antiguedad: 'hace 2 h',
      noLeida: true,
    ),
    _Notificacion(
      titulo: 'Nuevo estudio disponible',
      detalle: 'Tomografía ML-01043',
      antiguedad: 'hace 5 h',
      noLeida: true,
    ),
    _Notificacion(
      titulo: 'Un enlace de resultados vence mañana',
      antiguedad: 'ayer',
      noLeida: false,
    ),
  ];

  void _marcarTodasComoLeidas() {
    setState(() {
      for (final notificacion in _notificaciones) {
        notificacion.noLeida = false;
      }
    });
  }

  void _alternarLeida(_Notificacion notificacion) {
    setState(() => notificacion.noLeida = !notificacion.noLeida);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: medilinkInk,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'M',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Notificaciones',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: medilinkInk,
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: _marcarTodasComoLeidas,
                    icon: const Icon(Icons.check_circle_outline, size: 21),
                    label: const Text('Marcar todas como leídas'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: medilinkBone600,
                      backgroundColor: Colors.white,
                      alignment: Alignment.centerLeft,
                      minimumSize: const Size.fromHeight(48),
                      side: const BorderSide(color: medilinkBone200),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _notificaciones.length,
                separatorBuilder: (context, index) => const Divider(
                  height: 1,
                  thickness: 1,
                  color: medilinkBone200,
                ),
                itemBuilder: (context, index) {
                  final notificacion = _notificaciones[index];
                  return _FilaNotificacion(
                    notificacion: notificacion,
                    onTap: () => _alternarLeida(notificacion),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Notificacion {
  _Notificacion({
    required this.titulo,
    required this.antiguedad,
    required this.noLeida,
    this.detalle,
  });

  final String titulo;
  final String? detalle;
  final String antiguedad;
  bool noLeida;
}

class _FilaNotificacion extends StatelessWidget {
  const _FilaNotificacion({required this.notificacion, required this.onTap});

  final _Notificacion notificacion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: notificacion.noLeida
                      ? medilinkCoral
                      : const Color(0xFFB8B8B8),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notificacion.titulo,
                    style: TextStyle(
                      color: medilinkBone700,
                      fontSize: 14,
                      fontWeight: notificacion.noLeida
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                  if (notificacion.detalle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      notificacion.detalle!,
                      style: const TextStyle(
                        color: medilinkBone600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              notificacion.antiguedad,
              style: const TextStyle(color: medilinkBone500, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
