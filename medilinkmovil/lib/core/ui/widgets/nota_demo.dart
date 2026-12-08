import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';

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
