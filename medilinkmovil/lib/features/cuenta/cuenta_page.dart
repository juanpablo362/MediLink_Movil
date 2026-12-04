import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';

class CuentaPage extends StatefulWidget {
  const CuentaPage({super.key, required this.sesion});

  final SesionController sesion;

  @override
  State<CuentaPage> createState() => _CuentaPageState();
}

class _CuentaPageState extends State<CuentaPage> {
  bool _notificacionesPush = true;
  _PreferenciaEntrega _preferenciaEntrega = _PreferenciaEntrega.enlace;

  static const _nombre = 'Andrea Salgado Núñez';
  static const _telefono = '+52 55 0000 1001';
  static const _correo = 'andrea.salgado@ejemplo.com';

  void _abrir(Widget pagina) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (context) => pagina));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          children: [
            Text(
              'Cuenta',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: medilinkInk,
                fontSize: 38,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: 18),
            const _PerfilPaciente(
              nombre: _nombre,
              telefono: _telefono,
              correo: _correo,
            ),
            const SizedBox(height: 18),
            _TarjetaPush(
              activado: _notificacionesPush,
              onChanged: (valor) => setState(() => _notificacionesPush = valor),
            ),
            const SizedBox(height: 10),
            _OpcionCuenta(
              icono: Icons.person_outline,
              titulo: 'Datos personales',
              onTap: () => _abrir(
                const _DetalleCuentaPage(
                  titulo: 'Datos personales',
                  icono: Icons.person_outline,
                  child: _DatosPersonales(
                    nombre: _nombre,
                    telefono: _telefono,
                    correo: _correo,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _OpcionCuenta(
              icono: Icons.local_shipping_outlined,
              titulo: 'Preferencia de entrega',
              onTap: () => _abrir(
                _PreferenciaEntregaPage(
                  seleccionada: _preferenciaEntrega,
                  onChanged: (valor) =>
                      setState(() => _preferenciaEntrega = valor),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _OpcionCuenta(
              icono: Icons.lock_outline,
              titulo: 'Privacidad',
              onTap: () => _abrir(const _PrivacidadPage()),
            ),
            const SizedBox(height: 16),
            const _AyudaEnlace(),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: widget.sesion.cerrar,
              style: OutlinedButton.styleFrom(
                foregroundColor: medilinkCoral,
                minimumSize: const Size.fromHeight(48),
                side: const BorderSide(color: medilinkCoral, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Cerrar sesión'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PerfilPaciente extends StatelessWidget {
  const _PerfilPaciente({
    required this.nombre,
    required this.telefono,
    required this.correo,
  });

  final String nombre;
  final String telefono;
  final String correo;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 76,
          height: 76,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: medilinkInk,
            shape: BoxShape.circle,
          ),
          child: const Text(
            'AS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                nombre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: medilinkInk,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                telefono,
                style: const TextStyle(color: medilinkInk, fontSize: 14),
              ),
              const SizedBox(height: 3),
              Text(
                correo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: medilinkInk, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TarjetaPush extends StatelessWidget {
  const _TarjetaPush({required this.activado, required this.onChanged});

  final bool activado;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return _Superficie(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          const Icon(Icons.notifications_none, color: medilinkCoral, size: 30),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notificaciones push',
                  style: TextStyle(
                    color: medilinkInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Avisos cuando un resultado esté listo',
                  style: TextStyle(color: medilinkBone500, fontSize: 12),
                ),
              ],
            ),
          ),
          Switch(value: activado, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _OpcionCuenta extends StatelessWidget {
  const _OpcionCuenta({
    required this.icono,
    required this.titulo,
    required this.onTap,
  });

  final IconData icono;
  final String titulo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Superficie(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(icono, color: medilinkInk, size: 27),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    titulo,
                    style: const TextStyle(
                      color: medilinkInk,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: medilinkBone500,
                  size: 21,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Superficie extends StatelessWidget {
  const _Superficie({required this.child, required this.padding});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF0ECE6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A1E1B17),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class _AyudaEnlace extends StatelessWidget {
  const _AyudaEnlace();

  @override
  Widget build(BuildContext context) {
    return _Superficie(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.link, color: medilinkCoral, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'También puedes abrir un resultado con un enlace, sin iniciar sesión.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: medilinkBone700, height: 1.4, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetalleCuentaPage extends StatelessWidget {
  const _DetalleCuentaPage({
    required this.titulo,
    required this.icono,
    required this.child,
  });

  final String titulo;
  final IconData icono;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titulo),
        foregroundColor: medilinkInk,
        backgroundColor: medilinkCrema,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Icon(icono, color: medilinkCoral, size: 36),
            const SizedBox(height: 18),
            _Superficie(padding: const EdgeInsets.all(18), child: child),
          ],
        ),
      ),
    );
  }
}

class _DatosPersonales extends StatelessWidget {
  const _DatosPersonales({
    required this.nombre,
    required this.telefono,
    required this.correo,
  });

  final String nombre;
  final String telefono;
  final String correo;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _DatoPersonal(etiqueta: 'Nombre completo', valor: nombre),
        const Divider(height: 24, color: medilinkBone200),
        _DatoPersonal(etiqueta: 'Teléfono', valor: telefono),
        const Divider(height: 24, color: medilinkBone200),
        _DatoPersonal(etiqueta: 'Correo electrónico', valor: correo),
      ],
    );
  }
}

class _DatoPersonal extends StatelessWidget {
  const _DatoPersonal({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          etiqueta,
          style: const TextStyle(color: medilinkBone500, fontSize: 13),
        ),
        const SizedBox(height: 5),
        Text(
          valor,
          style: const TextStyle(
            color: medilinkInk,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

enum _PreferenciaEntrega { enlace, correo, sucursal }

class _PreferenciaEntregaPage extends StatefulWidget {
  const _PreferenciaEntregaPage({
    required this.seleccionada,
    required this.onChanged,
  });

  final _PreferenciaEntrega seleccionada;
  final ValueChanged<_PreferenciaEntrega> onChanged;

  @override
  State<_PreferenciaEntregaPage> createState() =>
      _PreferenciaEntregaPageState();
}

class _PreferenciaEntregaPageState extends State<_PreferenciaEntregaPage> {
  late _PreferenciaEntrega _seleccionada = widget.seleccionada;

  void _seleccionar(_PreferenciaEntrega valor) {
    setState(() => _seleccionada = valor);
    widget.onChanged(valor);
  }

  @override
  Widget build(BuildContext context) {
    return _DetalleCuentaPage(
      titulo: 'Preferencia de entrega',
      icono: Icons.local_shipping_outlined,
      child: Column(
        children: [
          _OpcionEntrega(
            titulo: 'Enlace seguro',
            detalle: 'Recibir un enlace para consultar mis resultados.',
            valor: _PreferenciaEntrega.enlace,
            grupo: _seleccionada,
            onChanged: _seleccionar,
          ),
          const Divider(height: 16, color: medilinkBone200),
          _OpcionEntrega(
            titulo: 'Correo electrónico',
            detalle: 'Enviar un aviso a mi correo cuando estén listos.',
            valor: _PreferenciaEntrega.correo,
            grupo: _seleccionada,
            onChanged: _seleccionar,
          ),
          const Divider(height: 16, color: medilinkBone200),
          _OpcionEntrega(
            titulo: 'Recoger en sucursal',
            detalle: 'Consultar disponibilidad con el laboratorio.',
            valor: _PreferenciaEntrega.sucursal,
            grupo: _seleccionada,
            onChanged: _seleccionar,
          ),
        ],
      ),
    );
  }
}

class _OpcionEntrega extends StatelessWidget {
  const _OpcionEntrega({
    required this.titulo,
    required this.detalle,
    required this.valor,
    required this.grupo,
    required this.onChanged,
  });

  final String titulo;
  final String detalle;
  final _PreferenciaEntrega valor;
  final _PreferenciaEntrega grupo;
  final ValueChanged<_PreferenciaEntrega> onChanged;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<_PreferenciaEntrega>(
      value: valor,
      groupValue: grupo,
      onChanged: (nuevoValor) {
        if (nuevoValor != null) onChanged(nuevoValor);
      },
      activeColor: medilinkCoral,
      contentPadding: EdgeInsets.zero,
      title: Text(
        titulo,
        style: const TextStyle(
          color: medilinkInk,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
      subtitle: Text(detalle, style: const TextStyle(fontSize: 12)),
    );
  }
}

class _PrivacidadPage extends StatelessWidget {
  const _PrivacidadPage();

  @override
  Widget build(BuildContext context) {
    return const _DetalleCuentaPage(
      titulo: 'Privacidad',
      icono: Icons.lock_outline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tu información',
            style: TextStyle(
              color: medilinkInk,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Tus datos de cuenta y estudios son personales. Cierra sesión si compartes el dispositivo.',
            style: TextStyle(color: medilinkBone700, height: 1.5),
          ),
          SizedBox(height: 20),
          Text(
            'Enlaces de resultados',
            style: TextStyle(
              color: medilinkInk,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Comparte los enlaces de resultados solo con las personas que quieras que puedan consultarlos.',
            style: TextStyle(color: medilinkBone700, height: 1.5),
          ),
        ],
      ),
    );
  }
}
