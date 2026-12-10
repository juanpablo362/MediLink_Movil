import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:medilinkmovil/core/notifications/push_notification_service.dart';

class AvisosPushViewModel extends ChangeNotifier {
  AvisosPushViewModel(this._registrar) {
    mensajeInicial = _push.takeInitialMessage();
    _registro = _push.registrations.listen((fid) {
      if (_activados && !_solicitando) unawaited(_renovar(fid));
    });
    if (_push.optedIn) unawaited(activar(solicitarPermiso: false));
  }

  final Future<void> Function(String fid) _registrar;
  final _push = PushNotificationService.instance;
  late final RemoteMessage? mensajeInicial;
  late final StreamSubscription<String> _registro;
  bool _solicitando = false;
  bool _activados = false;
  bool _descartado = false;

  bool get solicitando => _solicitando;
  bool get activados => _activados;
  Stream<RemoteMessage> get mensajes => _push.messages;

  Future<void> _renovar(String fid) async {
    try {
      await _registrar(fid);
    } catch (_) {
      if (_descartado) return;
      _activados = false;
      notifyListeners();
    }
  }

  Future<String?> activar({required bool solicitarPermiso}) async {
    if (_solicitando) return null;
    _solicitando = true;
    notifyListeners();
    try {
      final fid = await _push.register(requestPermission: solicitarPermiso);
      if (_descartado) return null;
      if (fid == null) {
        return solicitarPermiso
            ? 'No se activaron los avisos. Revisa los permisos de la app.'
            : null;
      }
      await _registrar(fid);
      if (solicitarPermiso) await _push.rememberOptIn();
      _activados = true;
      return null;
    } catch (_) {
      return solicitarPermiso ? 'No se pudieron activar los avisos.' : null;
    } finally {
      _solicitando = false;
      if (!_descartado) notifyListeners();
    }
  }

  @override
  void dispose() {
    _descartado = true;
    unawaited(_registro.cancel());
    super.dispose();
  }
}
