import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/features/acceso/ui/acceso_page.dart';
import 'package:medilinkmovil/features/shell/ui/paciente_shell.dart';

class MedilinkApp extends StatefulWidget {
  const MedilinkApp({super.key, this.sesion});
  final SesionController? sesion;

  @override
  State<MedilinkApp> createState() => _MedilinkAppState();
}

class _MedilinkAppState extends State<MedilinkApp> {
  late final SesionController _sesion = widget.sesion ?? SesionController();

  @override
  void dispose() {
    if (widget.sesion == null) _sesion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _sesion,
      builder: (context, _) {
        return MaterialApp(
          key: ValueKey(_sesion.revision),
          title: 'MediLink',
          debugShowCheckedModeBanner: false,
          locale: const Locale('es'),
          supportedLocales: const [Locale('es')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: medilinkTheme(),
          home: _sesion.activa
              ? PacienteShell(
                  key: ValueKey(_sesion.paciente!.id),
                  sesion: _sesion,
                  repositorio: _sesion.repositorio,
                )
              : AccesoPage(sesion: _sesion),
        );
      },
    );
  }
}
