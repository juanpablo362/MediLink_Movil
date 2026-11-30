/// Identidades ficticias. No representan pacientes ni cuentas reales.
class PacienteDemo {
  const PacienteDemo({
    required this.id,
    required this.nombre,
    required this.apellidos,
    required this.nacimiento,
    required this.telefono,
    required this.correo,
  });

  final String id;
  final String nombre;
  final String apellidos;
  final String nacimiento;
  final String telefono;
  final String correo;

  String get nombreCompleto => '$nombre $apellidos';
  String get iniciales => '${nombre[0]}${apellidos[0]}';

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
