/// Identidades ficticias. No representan pacientes ni cuentas reales.
library;

import 'package:medilinkmovil/core/session/paciente.dart';

class PacienteDemo extends Paciente {
  const PacienteDemo({
    required super.id,
    required super.nombre,
    required super.apellidos,
    required super.nacimiento,
    required super.telefono,
    required super.correo,
  }) : super(esDemo: true);

  static const andrea = PacienteDemo(
    id: 'andrea',
    nombre: 'Andrea',
    apellidos: 'Salgado Núñez',
    nacimiento: '14/03/1988',
    telefono: '55 0000 1001',
    correo: 'andrea.salgado@example.com',
  );
  static const roberto = PacienteDemo(
    id: 'roberto',
    nombre: 'Roberto',
    apellidos: 'Mendoza Ayala',
    nacimiento: '02/11/1975',
    telefono: '55 0000 1002',
    correo: 'roberto.mendoza@example.com',
  );
}
