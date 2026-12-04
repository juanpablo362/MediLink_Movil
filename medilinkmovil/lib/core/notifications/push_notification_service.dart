import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:medilinkmovil/firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

class PushNotificationService {
  PushNotificationService._();

  static final PushNotificationService instance = PushNotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final StreamController<RemoteMessage> _messages =
      StreamController<RemoteMessage>.broadcast();

  RemoteMessage? _initialMessage;

  Stream<RemoteMessage> get messages => _messages.stream;
  Stream<String> get registrations => _messaging.onRegistered;
  bool get optedIn => _messaging.isAutoInitEnabled;

  Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    FirebaseMessaging.onMessage.listen(_messages.add);
    FirebaseMessaging.onMessageOpenedApp.listen(_messages.add);
    _initialMessage = await _messaging.getInitialMessage();
  }

  RemoteMessage? takeInitialMessage() {
    final message = _initialMessage;
    _initialMessage = null;
    return message;
  }

  Future<NotificationSettings> get settings =>
      _messaging.getNotificationSettings();

  Future<String?> register({required bool requestPermission}) async {
    final settings = requestPermission
        ? await _messaging.requestPermission(
            alert: true,
            badge: true,
            sound: true,
          )
        : await _messaging.getNotificationSettings();

    if (settings.authorizationStatus != AuthorizationStatus.authorized &&
        settings.authorizationStatus != AuthorizationStatus.provisional) {
      return null;
    }

    final fid = Completer<String>();
    final subscription = registrations.listen((id) {
      if (!fid.isCompleted) fid.complete(id);
    });
    try {
      await _messaging.register().timeout(const Duration(seconds: 15));
      return await fid.future.timeout(const Duration(seconds: 10));
    } finally {
      await subscription.cancel();
    }
  }

  Future<void> rememberOptIn() => _messaging.setAutoInitEnabled(true);
}
