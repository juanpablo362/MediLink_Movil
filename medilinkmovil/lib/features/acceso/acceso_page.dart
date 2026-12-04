import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';
import 'package:medilinkmovil/core/theme/medilink_logo.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/core/ui/paciente_widgets.dart';
import 'package:medilinkmovil/features/acceso/enlace_page.dart';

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
    if (_form.currentState!.validate()) widget.sesion.entrar(_usuario.text);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: PaginaPaciente(
        children: [
          const SizedBox(height: 12),
          const Center(child: MedilinkLogo()),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: medilinkInk,
              borderRadius: BorderRadius.circular(26),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.health_and_safety_outlined,
                  color: Color(0xFFFFDDC7),
                  size: 34,
                ),
                SizedBox(height: 20),
                Text(
                  'Tu salud,\nsiempre contigo.',
                  style: TextStyle(
                    fontSize: 34,
                    letterSpacing: -1,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 14),
                Text(
                  'Tus estudios y resultados, en un solo lugar.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFFD1E1D9),
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          if (widget.sesion.error != null) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                widget.sesion.error!,
                style: const TextStyle(color: medilinkCoralDark, fontSize: 16),
              ),
            ),
            const SizedBox(height: 16),
          ],
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => EnlacePage(sesion: widget.sesion),
              ),
            ),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            icon: const Icon(Icons.link),
            label: const Text('Abrir con enlace'),
          ),
          const SizedBox(height: 10),
          const Text(
            'Consulta los resultados que compartió tu laboratorio.',
            style: TextStyle(
              color: medilinkTextoSecundario,
              fontSize: 16,
              height: 1.5,
            ),
          ),
          const Divider(height: 40),
          const Text(
            'Explora la demostración',
            style: TextStyle(
              color: medilinkInk,
              fontSize: 24,
              fontWeight: FontWeight.w600,
              letterSpacing: -.5,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Acceso de demostración. Usa andrea o roberto y cualquier contraseña.',
            style: TextStyle(
              color: medilinkTextoSecundario,
              fontSize: 14,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 22),
          Form(
            key: _form,
            child: Column(
              children: [
                TextFormField(
                  key: const Key('usuario'),
                  controller: _usuario,
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  decoration: _campo('Usuario', Icons.person_outline),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Escribe tu usuario.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('contrasena'),
                  controller: _contrasena,
                  obscureText: _oculta,
                  enableSuggestions: false,
                  autocorrect: false,
                  onFieldSubmitted: (_) => _entrar(),
                  decoration: _campo('Contraseña', Icons.lock_outline).copyWith(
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
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: _entrar,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Entrar'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 28),
          OutlinedButton(
            onPressed: () => widget.sesion.entrar('andrea'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('Explorar demostración'),
          ),
          const NotaDemo(),
        ],
      ),
    ),
  );

  InputDecoration _campo(String etiqueta, IconData icono) => InputDecoration(
    labelText: etiqueta,
    prefixIcon: Icon(icono),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.all(18),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: medilinkBorde),
    ),
  );
}
