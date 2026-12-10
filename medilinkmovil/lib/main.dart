import 'package:firebase_core/firebase_core.dart';
import 'package:medilinkmovil/app.dart';
import 'package:medilinkmovil/core/notifications/push_notification_service.dart';
import 'package:medilinkmovil/firebase_options.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (DefaultFirebaseOptions.available) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await PushNotificationService.instance.initialize();
  }
  runApp(const MedilinkApp());
}
