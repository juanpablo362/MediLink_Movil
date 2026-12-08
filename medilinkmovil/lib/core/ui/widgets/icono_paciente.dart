import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';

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
