class Paciente {
  const Paciente({
    required this.id,
    required this.nombre,
    this.apellidos = '',
    this.nacimiento = '',
    this.telefono = '',
    this.correo = '',
    this.esDemo = false,
  });
  final String id;
  final String nombre;
  final String apellidos;
  final String nacimiento;
  final String telefono;
  final String correo;
  final bool esDemo;
  String get nombreCompleto => '$nombre $apellidos'.trim();
  String get iniciales {
    final partes = nombreCompleto
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    return partes.isEmpty
        ? 'P'
        : '${partes.first[0]}${partes.length > 1 ? partes.last[0] : ''}'
              .toUpperCase();
  }
}
