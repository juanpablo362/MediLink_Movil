import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/api/resultados_api.dart';
import 'package:medilinkmovil/core/ui/paciente_widgets.dart';

class EnlaceCuentaPage extends StatefulWidget {
  const EnlaceCuentaPage({super.key, required this.api});
  final ResultadosApi api;

  @override
  State<EnlaceCuentaPage> createState() => _EnlaceCuentaPageState();
}

class _EnlaceCuentaPageState extends State<EnlaceCuentaPage> {
  final _form = GlobalKey<FormState>();
  final _codigo = TextEditingController();
  final _usuario = TextEditingController();
  final _contrasena = TextEditingController();
  bool _guardando = false;
  String? _error;

  @override
  void dispose() {
    _codigo.dispose();
    _usuario.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _activar() async {
    if (_guardando || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _guardando = true;
      _error = null;
    });
    final usuario = _usuario.text.trim();
    try {
      await widget.api.activar(_codigo.text.trim(), usuario, _contrasena.text);
      if (mounted) Navigator.of(context).pop(usuario);
    } on ErrorApi catch (error) {
      if (!mounted) return;
      setState(() {
        _guardando = false;
        _error = switch (error.estado) {
          404 => 'El código de activación no existe. Revisa que esté completo.',
          410 => 'El código venció o ya se usó. Contacta al laboratorio.',
          _ => error.mensaje,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Enlace de cuenta')),
    body: SafeArea(
      child: Form(
        key: _form,
        child: PaginaPaciente(
          children: [
            const Text(
              'Pega el código de activación que te dio el laboratorio y crea tus credenciales.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _codigo,
              enabled: !_guardando,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Código de activación',
              ),
              validator: (value) =>
                  RegExp(r'^[A-Za-z0-9_-]{43}$').hasMatch(value?.trim() ?? '')
                  ? null
                  : 'Pega el código de activación completo.',
            ),
            TextFormField(
              controller: _usuario,
              enabled: !_guardando,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Usuario'),
              validator: (value) =>
                  RegExp(r'^[A-Za-z0-9._-]{3,80}$')
                      .hasMatch(value?.trim() ?? '')
                  ? null
                  : 'Usa de 3 a 80 letras, números, puntos, guiones o guiones bajos.',
            ),
            TextFormField(
              controller: _contrasena,
              enabled: !_guardando,
              obscureText: true,
              enableSuggestions: false,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Contraseña',
                helperText: 'De 12 a 128 caracteres',
              ),
              onFieldSubmitted: (_) => _activar(),
              validator: (value) =>
                  value == null ||
                      value.trim().isEmpty ||
                      value.length < 12 ||
                      value.length > 128
                  ? 'Escribe una contraseña de 12 a 128 caracteres.'
                  : null,
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Semantics(liveRegion: true, child: Text(_error!)),
            FilledButton(
              onPressed: _guardando ? null : _activar,
              child: Text(_guardando ? 'Activando…' : 'Activar cuenta'),
            ),
          ],
        ),
      ),
    ),
  );
}
