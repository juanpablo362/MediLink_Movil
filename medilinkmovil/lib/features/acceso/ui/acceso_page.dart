import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';
import 'package:medilinkmovil/core/theme/medilink_logo.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/features/acceso/ui/enlace_page.dart';
import 'package:medilinkmovil/features/acceso/ui/enlace_cuenta_page.dart';

class AccesoPage extends StatefulWidget {
  const AccesoPage({super.key, required this.sesion});
  final SesionController sesion;
  @override
  State<AccesoPage> createState() => _AccesoPageState();
}

class _AccesoPageState extends State<AccesoPage> {
  final _form = GlobalKey<FormState>();
  final _usuario = TextEditingController();
  final _contrasena = TextEditingController();
  bool _oculta = true;
  @override
  void dispose() {
    _usuario.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  void _entrar() {
    if (widget.sesion.cargando || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    widget.sesion.entrarCuenta(_usuario.text.trim(), _contrasena.text);
  }

  Future<void> _enlazarCuenta() async {
    final usuario = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => EnlaceCuentaPage(api: widget.sesion.api),
      ),
    );
    if (!mounted || usuario == null) return;
    _usuario.text = usuario;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cuenta activada. Inicia sesión.')),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: medilinkFondo,
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: _contenido(),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _contenido() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Center(child: MedilinkLogo()),
      const SizedBox(height: 18),
      Semantics(
        header: true,
        child: const Text(
          'Te damos la bienvenida',
          style: TextStyle(
            color: medilinkInk,
            fontSize: 28,
            fontWeight: FontWeight.w600,
            letterSpacing: -.5,
          ),
        ),
      ),
      const SizedBox(height: 6),
      const Text(
        'Ingresa con tu cuenta para ver tus estudios.',
        style: TextStyle(color: medilinkTextoSecundario, height: 1.5),
      ),
      const SizedBox(height: 24),
      Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _etiqueta('Usuario'),
            Semantics(
              label: 'Usuario',
              child: TextFormField(
                key: const Key('usuario'),
                controller: _usuario,
                autocorrect: false,
                autofillHints: const [AutofillHints.username],
                textInputAction: TextInputAction.next,
                decoration: _campo(),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Escribe tu usuario.'
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            _etiqueta('Contraseña'),
            Semantics(
              label: 'Contraseña',
              child: TextFormField(
                key: const Key('contrasena'),
                controller: _contrasena,
                obscureText: _oculta,
                enableSuggestions: false,
                autocorrect: false,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => _entrar(),
                decoration: _campo().copyWith(
                  suffixIcon: IconButton(
                    tooltip: _oculta
                        ? 'Mostrar contraseña'
                        : 'Ocultar contraseña',
                    onPressed: () => setState(() => _oculta = !_oculta),
                    icon: Icon(
                      _oculta
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Escribe tu contraseña.'
                    : null,
              ),
            ),
            if (widget.sesion.error != null) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  widget.sesion.error!,
                  style: const TextStyle(color: medilinkCoralDark),
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: widget.sesion.cargando ? null : _entrar,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                widget.sesion.cargando ? 'Iniciando sesión…' : 'Iniciar sesión',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      TextButton(
        onPressed: widget.sesion.cargando ? null : _enlazarCuenta,
        child: const Text('Enlace de cuenta'),
      ),
      const SizedBox(height: 12),
      const Row(
        children: [
          Expanded(child: Divider(color: medilinkBorde)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text('o', style: TextStyle(color: medilinkTextoSecundario)),
          ),
          Expanded(child: Divider(color: medilinkBorde)),
        ],
      ),
      const SizedBox(height: 12),
      const Text(
        'Si tu laboratorio te envió un enlace, puedes consultar los resultados que compartió.',
        style: TextStyle(color: medilinkTextoSecundario, height: 1.5),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: widget.sesion.cargando
            ? null
            : () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => EnlacePage(sesion: widget.sesion),
                ),
              ),
        style: OutlinedButton.styleFrom(
          foregroundColor: medilinkInk,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: medilinkTextoSecundario),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: const Icon(Icons.link),
        label: const Text('Abrir con enlace'),
      ),
    ],
  );

  Widget _etiqueta(String texto) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: ExcludeSemantics(
      child: Text(
        texto,
        style: const TextStyle(color: medilinkInk, fontWeight: FontWeight.w600),
      ),
    ),
  );

  InputDecoration _campo() => InputDecoration(
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: medilinkBorde),
    ),
  );
}
