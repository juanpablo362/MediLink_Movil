import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';
import 'package:medilinkmovil/core/theme/medilink_logo.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/features/cuenta/cuenta_page.dart';
import 'package:medilinkmovil/features/ayuda/ayuda_page.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/data/estudios_repositorio.dart';
import 'package:medilinkmovil/features/estudios/ui/estudios_page.dart';
import 'package:medilinkmovil/features/estudios/ui/estudio_detalle_page.dart';
import 'package:medilinkmovil/features/inicio/inicio_page.dart';
import 'package:medilinkmovil/features/notificaciones/notificaciones_page.dart';

class PacienteShell extends StatefulWidget {
  const PacienteShell({
    super.key,
    required this.sesion,
    this.repositorio = const EstudiosRepositorio(),
  });
  final SesionController sesion;
  final EstudiosRepositorio repositorio;
  @override
  State<PacienteShell> createState() => _PacienteShellState();
}

class _PacienteShellState extends State<PacienteShell> {
  int _indice = 0;
  int _revisionFiltro = 0;
  EstadoEstudio? _filtro;
  final Set<String> _leidos = {};

  void _irA(int indice) => setState(() => _indice = indice);
  void _verEstudios(EstadoEstudio? estado) => setState(() {
    _filtro = estado;
    _revisionFiltro++;
    _indice = 1;
  });
  void _detalle(Estudio estudio) {
    if (estudio.pacienteId != widget.sesion.paciente?.id) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EstudioDetallePage(
          estudio: estudio,
          paciente: widget.sesion.paciente!,
          sesion: widget.sesion,
        ),
      ),
    );
  }

  void _ayuda() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => AyudaPage(
        contacto: widget.sesion.contacto,
        esDemo: widget.sesion.esDemo,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final paciente = widget.sesion.paciente!;
    final avisos = paciente.esDemo
        ? widget.repositorio.listar(pacienteId: paciente.id)
        : <Estudio>[];
    final sinLeer = avisos.where((e) => !_leidos.contains(e.id)).length;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: medilinkBorde)),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 724),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 10, 14, 10),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: MedilinkLogo(compacto: true),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Ver notificaciones',
                          onPressed: () => _irA(2),
                          icon: Badge(
                            isLabelVisible: sinLeer > 0,
                            label: Text('$sinLeer'),
                            backgroundColor: medilinkCoralDark,
                            child: const Icon(
                              Icons.notifications_outlined,
                              color: medilinkInk,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Tooltip(
                          message: 'Ver mi cuenta',
                          child: Semantics(
                            button: true,
                            label: 'Ver mi cuenta',
                            child: InkWell(
                              onTap: () => _irA(3),
                              customBorder: const CircleBorder(),
                              child: CircleAvatar(
                                radius: 23,
                                backgroundColor: const Color(0xFFE6EEE7),
                                foregroundColor: medilinkInk,
                                child: Text(
                                  paciente.iniciales,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (!paciente.esDemo)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: widget.sesion.actualizando
                            ? null
                            : widget.sesion.recargar,
                        icon: const Icon(Icons.refresh),
                        label: Text(
                          widget.sesion.actualizando
                              ? 'Actualizando…'
                              : 'Actualizar resultados',
                        ),
                      ),
                    ),
                    if (widget.sesion.errorActualizacion != null)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          widget.sesion.errorActualizacion!,
                          style: const TextStyle(color: medilinkCoralDark),
                        ),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: IndexedStack(
                index: _indice,
                children: [
                  InicioPage(
                    paciente: paciente,
                    repositorio: widget.repositorio,
                    onEstudios: _verEstudios,
                    onDetalle: _detalle,
                    onAyuda: _ayuda,
                  ),
                  EstudiosPage(
                    key: ValueKey('estudios-$_revisionFiltro'),
                    repositorio: widget.repositorio,
                    paciente: paciente,
                    filtroInicial: _filtro,
                    onDetalle: _detalle,
                  ),
                  NotificacionesPage(
                    esDemo: paciente.esDemo,
                    estudios: avisos,
                    leidos: _leidos,
                    onAbrir: (e) {
                      setState(() => _leidos.add(e.id));
                      _detalle(e);
                    },
                    onMarcarTodos: () =>
                        setState(() => _leidos.addAll(avisos.map((e) => e.id))),
                  ),
                  CuentaPage(sesion: widget.sesion, onAyuda: _ayuda),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: medilinkBorde)),
        ),
        child: NavigationBar(
          selectedIndex: _indice,
          onDestinationSelected: _irA,
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFE4EEE6),
          elevation: 0,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Inicio',
            ),
            NavigationDestination(
              icon: Icon(Icons.folder_open_outlined),
              selectedIcon: Icon(Icons.folder),
              label: 'Estudios',
            ),
            NavigationDestination(
              icon: Icon(Icons.notifications_none),
              selectedIcon: Icon(Icons.notifications),
              label: 'Avisos',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Cuenta',
            ),
          ],
        ),
      ),
    );
  }
}
