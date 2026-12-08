import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/core/ui/widgets/encabezado_paciente.dart';
import 'package:medilinkmovil/core/ui/widgets/icono_paciente.dart';
import 'package:medilinkmovil/core/ui/widgets/pagina_paciente.dart';
import 'package:medilinkmovil/core/ui/widgets/superficie.dart';
import 'package:medilinkmovil/features/acceso/view_models/enlace_view_model.dart';

class EnlacePage extends StatefulWidget {
  const EnlacePage({super.key, required this.sesion});
  final SesionController sesion;
  @override
  State<EnlacePage> createState() => _EnlacePageState();
}

class _EnlacePageState extends State<EnlacePage> {
  final _enlace = TextEditingController();
  late final _modelo = EnlaceViewModel(widget.sesion);

  @override
  void dispose() {
    _modelo.dispose();
    _enlace.dispose();
    super.dispose();
  }

  void _abrir() {
    if (_modelo.cargando) return;
    FocusScope.of(context).unfocus();
    _modelo.abrir(_enlace.text);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _modelo,
    builder: (context, _) => _contenido(),
  );

  Widget _contenido() => Scaffold(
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
            enabled: !_modelo.cargando,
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
            onPressed: _modelo.cargando ? null : _abrir,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            icon: _modelo.cargando
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.folder_open_outlined),
            label: Text(
              _modelo.cargando
                  ? 'Consultando resultados…'
                  : 'Consultar resultados',
            ),
          ),
          if (_modelo.estado != null &&
              _modelo.estado != EstadoEnlace.cancelado &&
              _modelo.estado != EstadoEnlace.valido) ...[
            const SizedBox(height: 24),
            Semantics(
              liveRegion: true,
              child: Superficie(
                color: const Color(0xFFFFF4EC),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _modelo.estado == EstadoEnlace.vencido
                          ? 'Este enlace ya venció'
                          : _modelo.estado == EstadoEnlace.invalido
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
                      _modelo.error ?? 'Vuelve a intentar.',
                      style: const TextStyle(fontSize: 16, height: 1.5),
                    ),
                    if (_modelo.contacto != null) ...[
                      const SizedBox(height: 16),
                      SelectableText(
                        [
                          _modelo.contacto!.nombre,
                          _modelo.contacto!.telefono,
                          _modelo.contacto!.correo,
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
