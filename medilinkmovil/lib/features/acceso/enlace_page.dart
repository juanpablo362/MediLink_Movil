import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/api/resultados_api.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/core/ui/paciente_widgets.dart';

class EnlacePage extends StatefulWidget {
  const EnlacePage({super.key, required this.sesion});
  final SesionController sesion;
  @override
  State<EnlacePage> createState() => _EnlacePageState();
}

class _EnlacePageState extends State<EnlacePage> {
  final _enlace = TextEditingController();
  EstadoEnlace? _estado;
  ContactoLaboratorio? _contacto;
  bool _cargando = false;
  @override
  void dispose() {
    if (_cargando && !widget.sesion.activa) widget.sesion.cancelarConsulta();
    _enlace.dispose();
    super.dispose();
  }

  Future<void> _abrir() async {
    if (_cargando) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _cargando = true;
      _estado = null;
    });
    final estado = await widget.sesion.abrirEnlace(_enlace.text);
    if (!mounted) return;
    setState(() {
      _cargando = false;
      _estado = estado;
    });
    if (estado != EstadoEnlace.valido && estado != EstadoEnlace.cancelado) {
      try {
        final c = await widget.sesion.api.contacto();
        if (mounted) setState(() => _contacto = c);
      } catch (_) {
        /* El fallo del contacto no sustituye el error del enlace. */
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Acceso con enlace')),
    body: SafeArea(
      child: PaginaPaciente(
        children: [
          const IconoPaciente(Icons.link),
          const SizedBox(height: 24),
          const EncabezadoPaciente(
            titulo: 'Tus resultados,\nsin complicaciones.',
            descripcion: 'Pega el enlace que recibiste de tu laboratorio.',
          ),
          TextField(
            key: const Key('enlace'),
            controller: _enlace,
            enabled: !_cargando,
            autocorrect: false,
            autofillHints: null,
            enableSuggestions: false,
            keyboardType: TextInputType.url,
            onSubmitted: (_) => _abrir(),
            decoration: InputDecoration(
              labelText: 'Enlace o código de acceso',
              hintText: 'https://…/r/…',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _cargando ? null : _abrir,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            icon: _cargando
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.folder_open_outlined),
            label: Text(
              _cargando ? 'Consultando resultados…' : 'Consultar resultados',
            ),
          ),
          if (_estado != null && _estado != EstadoEnlace.cancelado) ...[
            const SizedBox(height: 24),
            Semantics(
              liveRegion: true,
              child: Superficie(
                color: const Color(0xFFFFF4EC),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _estado == EstadoEnlace.vencido
                          ? 'Este enlace ya venció'
                          : _estado == EstadoEnlace.invalido
                          ? 'No encontramos este enlace'
                          : 'No pudimos consultar tus resultados',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: medilinkInk,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.sesion.error ?? 'Vuelve a intentar.',
                      style: const TextStyle(fontSize: 16, height: 1.5),
                    ),
                    if (_contacto != null) ...[
                      const SizedBox(height: 16),
                      SelectableText(
                        [
                          _contacto!.nombre,
                          _contacto!.telefono,
                          _contacto!.correo,
                        ].where((s) => s.isNotEmpty).join('\n'),
                        style: const TextStyle(fontSize: 14, height: 1.8),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 28),
          const Text(
            'Tu enlace es personal. Compártelo solo con personas de confianza.',
            style: TextStyle(
              color: medilinkTextoSecundario,
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    ),
  );
}
