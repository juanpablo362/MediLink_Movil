import 'package:material_ui/material_ui.dart';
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
  @override
  void dispose() {
    _enlace.dispose();
    super.dispose();
  }

  void _abrir() {
    final estado = widget.sesion.abrirEnlace(_enlace.text);
    if (estado == EstadoEnlace.valido) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      setState(() => _estado = estado);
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
            autocorrect: false,
            keyboardType: TextInputType.url,
            onSubmitted: (_) => _abrir(),
            decoration: InputDecoration(
              labelText: 'Enlace o código de demostración',
              hintText: 'demo-andrea',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _abrir,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            child: const Text('Consultar resultados'),
          ),
          if (_estado != null) ...[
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
                          : 'No encontramos este enlace',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: medilinkInk,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Revisa el código o solicita un nuevo enlace a tu laboratorio.',
                      style: TextStyle(fontSize: 16, height: 1.5),
                    ),
                    const SizedBox(height: 12),
                    const SelectableText(
                      'Laboratorio Clínico Aurora\n55 0000 1200\ncontacto@example.com',
                      style: TextStyle(fontSize: 14, height: 1.8),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 28),
          const Text(
            'Códigos para explorar',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          const SelectableText(
            'demo-andrea\ndemo-roberto\ndemo-vencido',
            style: TextStyle(color: medilinkTextoSecundario, height: 1.8),
          ),
          const NotaDemo(),
        ],
      ),
    ),
  );
}
