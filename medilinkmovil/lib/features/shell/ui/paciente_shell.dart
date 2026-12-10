import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';
import 'package:medilinkmovil/core/theme/medilink_logo.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/features/cuenta/ui/cuenta_page.dart';
import 'package:medilinkmovil/features/ayuda/ui/ayuda_page.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/data/estudios_repositorio.dart';
import 'package:medilinkmovil/features/estudios/ui/estudios_page.dart';
import 'package:medilinkmovil/features/estudios/ui/estudio_detalle_page.dart';
import 'package:medilinkmovil/features/inicio/ui/inicio_page.dart';
import 'package:medilinkmovil/features/inicio/view_models/inicio_view_model.dart';
import 'package:medilinkmovil/features/notificaciones/ui/notificaciones_page.dart';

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
    final avisos = widget.repositorio.listar(
      pacienteId: paciente.id,
      estado: paciente.esDemo ? null : EstadoEstudio.lista,
    );
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 724),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: MedilinkLogo(compacto: true),
                            ),
                          ),
                          if (!paciente.esDemo)
                            IconButton.outlined(
                              tooltip: widget.sesion.actualizando
                                  ? 'Actualizando resultados'
                                  : 'Actualizar resultados',
                              onPressed: widget.sesion.actualizando
                                  ? null
                                  : widget.sesion.recargar,
                              icon: widget.sesion.actualizando
                                  ? const SizedBox.square(
                                      dimension: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.refresh),
                            ),
                        ],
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
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _indice,
                children: [
                  InicioPage(
                    modelo: InicioViewModel(paciente, widget.repositorio),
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
                    registrarPush: widget.sesion.esCuenta
                        ? widget.sesion.registrarDispositivoPush
                        : null,
                    estudios: avisos,
                    leidos: _leidos,
                    onAbrir: (e) {
                      setState(() => _leidos.add(e.id));
                      _detalle(e);
                    },
                    onMarcarTodos: () =>
                        setState(() => _leidos.addAll(avisos.map((e) => e.id))),
                  ),
                  CuentaPage(
                    sesion: widget.sesion,
                    onAyuda: _ayuda,
                    onAvisos: () => _irA(2),
                  ),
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
          indicatorColor: medilinkInk,
          elevation: 0,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_outlined, color: Colors.white),
              label: 'Inicio',
            ),
            NavigationDestination(
              icon: Icon(Icons.folder_open_outlined),
              selectedIcon: Icon(
                Icons.folder_open_outlined,
                color: Colors.white,
              ),
              label: 'Estudios',
            ),
            NavigationDestination(
              icon: Icon(Icons.notifications_none),
              selectedIcon: Icon(Icons.notifications_none, color: Colors.white),
              label: 'Avisos',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person_outline, color: Colors.white),
              label: 'Cuenta',
            ),
          ],
        ),
      ),
    );
  }
}
