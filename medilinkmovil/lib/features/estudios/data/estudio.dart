enum EstadoEstudio { lista, enProceso }

class Estudio {
  const Estudio({
    required this.folio,
    required this.nombre,
    required this.categoria,
    required this.lugar,
    required this.fecha,
    required this.estado,
    this.id = '',
    this.pacienteId = 'andrea',
    this.medico = 'Dra. Elena Márquez',
    this.entrega = '',
    this.esImagen = false,
  });

  final String id;
  final String pacienteId;
  final String folio;
  final String nombre;
  final String categoria;
  final String lugar;
  final String fecha;
  final EstadoEstudio estado;
  final String medico;
  final String entrega;
  final bool esImagen;

  bool get disponible => estado == EstadoEstudio.lista;

  String get estadoTexto => switch (estado) {
    EstadoEstudio.lista => 'Disponible',
    EstadoEstudio.enProceso => 'En proceso',
  };
}
