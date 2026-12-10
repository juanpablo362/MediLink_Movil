import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';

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
