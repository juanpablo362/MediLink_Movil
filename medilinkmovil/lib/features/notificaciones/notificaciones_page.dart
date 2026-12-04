import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/notifications/push_notification_service.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/core/ui/paciente_widgets.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/firebase_options.dart';

class NotificacionesPage extends StatelessWidget {
  const NotificacionesPage({
    super.key,
    required this.estudios,
    required this.leidos,
    required this.onAbrir,
    required this.onMarcarTodos,
    this.registrarPush,
    this.esDemo = true,
  });
  final List<Estudio> estudios;
  final Set<String> leidos;
  final ValueChanged<Estudio> onAbrir;
  final VoidCallback onMarcarTodos;
  final bool esDemo;
  final Future<void> Function(String fid)? registrarPush;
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
        if (registrarPush != null && DefaultFirebaseOptions.available)
          _AvisosPush(registrar: registrarPush!),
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
                      [e.folio, if (e.fecha.isNotEmpty) e.fecha].join(' · '),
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
              : 'Puedes consultar las novedades con Actualizar resultados.',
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

class _AvisosPush extends StatefulWidget {
  const _AvisosPush({required this.registrar});
  final Future<void> Function(String fid) registrar;

  @override
  State<_AvisosPush> createState() => _AvisosPushState();
}

class _AvisosPushState extends State<_AvisosPush> {
  final _push = PushNotificationService.instance;
  RemoteMessage? _mensajeInicial;
  StreamSubscription<String>? _registro;
  bool _solicitando = false;
  bool _activados = false;

  @override
  void initState() {
    super.initState();
    _mensajeInicial = _push.takeInitialMessage();
    _registro = _push.registrations.listen((fid) {
      if (_activados && !_solicitando) unawaited(_renovar(fid));
    });
    if (_push.optedIn) unawaited(_activar(solicitarPermiso: false));
  }

  @override
  void dispose() {
    unawaited(_registro?.cancel());
    super.dispose();
  }

  Future<void> _renovar(String fid) async {
    try {
      await widget.registrar(fid);
    } catch (_) {
      if (mounted) setState(() => _activados = false);
    }
  }

  Future<void> _activar({required bool solicitarPermiso}) async {
    setState(() => _solicitando = true);
    try {
      final fid = await _push.register(requestPermission: solicitarPermiso);
      if (!mounted) return;
      if (fid != null) {
        await widget.registrar(fid);
        if (solicitarPermiso) await _push.rememberOptIn();
        if (mounted) setState(() => _activados = true);
        return;
      }
      if (!solicitarPermiso) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se activaron los avisos. Revisa los permisos de la app.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted || !solicitarPermiso) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudieron activar los avisos.')),
      );
    } finally {
      if (mounted) setState(() => _solicitando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      OutlinedButton.icon(
        onPressed: _solicitando || _activados
            ? null
            : () => _activar(solicitarPermiso: true),
        icon: const Icon(Icons.notifications_outlined),
        label: Text(
          _activados ? 'Notificaciones activadas' : 'Activar notificaciones',
        ),
      ),
      StreamBuilder<RemoteMessage>(
        stream: _push.messages,
        initialData: _mensajeInicial,
        builder: (context, snapshot) => snapshot.hasData
            ? const Text(
                'Recibiste un aviso. Actualiza tus resultados para consultar novedades.',
              )
            : const SizedBox.shrink(),
      ),
      const SizedBox(height: 12),
    ],
  );
}
