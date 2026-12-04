import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';

class PaginaPaciente extends StatelessWidget {
  const PaginaPaciente({super.key, required this.children, this.controller});
  final List<Widget> children;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) => ListView(
    controller: controller,
    padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
    children: [
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    ],
  );
}

class EncabezadoPaciente extends StatelessWidget {
  const EncabezadoPaciente({
    super.key,
    required this.titulo,
    required this.descripcion,
    this.etiqueta,
  });
  final String titulo;
  final String descripcion;
  final String? etiqueta;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 26),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (etiqueta != null) ...[
          Text(
            etiqueta!,
            style: const TextStyle(
              color: medilinkTextoSecundario,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 9),
        ],
        Text(
          titulo,
          style: const TextStyle(
            color: medilinkInk,
            fontSize: 32,
            height: 1.2,
            letterSpacing: -1.1,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          descripcion,
          style: const TextStyle(
            color: medilinkTextoSecundario,
            fontSize: 16,
            height: 1.5,
          ),
        ),
      ],
    ),
  );
}

class Superficie extends StatelessWidget {
  const Superficie({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.padding = const EdgeInsets.all(20),
  });
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      border: Border.all(color: medilinkBorde),
      borderRadius: BorderRadius.circular(22),
    ),
    child: child,
  );
}

class IconoPaciente extends StatelessWidget {
  const IconoPaciente(this.icono, {super.key, this.calido = false});
  final IconData icono;
  final bool calido;
  @override
  Widget build(BuildContext context) => Container(
    width: 46,
    height: 46,
    decoration: BoxDecoration(
      color: calido ? const Color(0xFFFAEAD5) : const Color(0xFFEDF4EF),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(
      icono,
      color: calido ? const Color(0xFF80571E) : medilinkInk,
      size: 23,
    ),
  );
}

class EstadoPill extends StatelessWidget {
  const EstadoPill({super.key, required this.disponible});
  final bool disponible;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: disponible ? medilinkOk50 : const Color(0xFFFCF0DF),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          disponible ? Icons.check_circle_outline : Icons.schedule,
          size: 16,
          color: disponible ? medilinkOk700 : const Color(0xFF80571E),
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            disponible ? 'Disponible' : 'En proceso',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: disponible ? medilinkOk700 : const Color(0xFF80571E),
            ),
          ),
        ),
      ],
    ),
  );
}

class TarjetaEstudio extends StatelessWidget {
  const TarjetaEstudio({
    super.key,
    required this.estudio,
    required this.onAbrir,
  });
  final Estudio estudio;
  final VoidCallback onAbrir;
  @override
  Widget build(BuildContext context) => Superficie(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconoPaciente(
              estudio.esImagen
                  ? Icons.layers_outlined
                  : Icons.description_outlined,
              calido: !estudio.disponible,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 9),
                child: Text(
                  estudio.categoria.toUpperCase(),
                  style: const TextStyle(
                    color: medilinkTextoSecundario,
                    fontSize: 12,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ),
            Flexible(
              flex: 2,
              child: Align(
                alignment: Alignment.topRight,
                child: EstadoPill(disponible: estudio.disponible),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          estudio.nombre,
          style: const TextStyle(
            color: medilinkInk,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          [
            estudio.folio,
            if (estudio.fecha.isNotEmpty) estudio.fecha,
          ].join(' · '),
          style: const TextStyle(color: medilinkTextoSecundario, fontSize: 14),
        ),
        if (estudio.medico.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.person_outline,
                size: 16,
                color: medilinkTextoSecundario,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  estudio.medico,
                  style: const TextStyle(
                    color: medilinkTextoSecundario,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        if (!estudio.disponible) ...[
          Text(
            'Entrega estimada: ${estudio.entrega}',
            style: const TextStyle(color: Color(0xFF80571E), fontSize: 14),
          ),
          const SizedBox(height: 10),
        ],
        FilledButton.icon(
          onPressed: onAbrir,
          icon: Icon(
            estudio.disponible ? Icons.visibility_outlined : Icons.schedule,
            size: 19,
          ),
          label: Text(
            estudio.disponible ? 'Ver resultado' : 'Consultar estado',
          ),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            backgroundColor: estudio.disponible ? medilinkInk : medilinkFondo,
            foregroundColor: estudio.disponible ? Colors.white : medilinkInk,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    ),
  );
}

class NotaDemo extends StatelessWidget {
  const NotaDemo({super.key, this.visible = true});
  final bool visible;
  @override
  Widget build(BuildContext context) => visible
      ? const Padding(
          padding: EdgeInsets.only(top: 26),
          child: Text(
            'MediLink · Prototipo con datos ficticios',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: medilinkTextoSecundario,
              fontSize: 12,
              height: 1.6,
            ),
          ),
        )
      : const SizedBox.shrink();
}

class EstadoVacio extends StatelessWidget {
  const EstadoVacio({
    super.key,
    required this.titulo,
    required this.descripcion,
    this.onLimpiar,
  });
  final String titulo;
  final String descripcion;
  final VoidCallback? onLimpiar;
  @override
  Widget build(BuildContext context) => Superficie(
    child: Column(
      children: [
        const Icon(
          Icons.search_off_outlined,
          size: 36,
          color: medilinkTextoSecundario,
        ),
        const SizedBox(height: 16),
        Text(
          titulo,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Text(
          descripcion,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: medilinkTextoSecundario,
            fontSize: 16,
            height: 1.5,
          ),
        ),
        if (onLimpiar != null) ...[
          const SizedBox(height: 16),
          TextButton(
            onPressed: onLimpiar,
            child: const Text('Limpiar búsqueda'),
          ),
        ],
      ],
    ),
  );
}
