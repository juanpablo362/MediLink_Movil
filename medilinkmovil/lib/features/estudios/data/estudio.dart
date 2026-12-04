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
    this.origenApi = false,
    this.adjuntos = const [],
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
  final bool origenApi;
  final List<Adjunto> adjuntos;
  List<Adjunto> get pdfs =>
      adjuntos.where((a) => a.tipo == 'pdf').toList(growable: false);
  List<Adjunto> get imagenes =>
      adjuntos.where((a) => a.tipo == 'dicom').toList(growable: false);

  bool get disponible => estado == EstadoEstudio.lista;

  String get estadoTexto => switch (estado) {
    EstadoEstudio.lista => 'Disponible',
    EstadoEstudio.enProceso => 'En proceso',
  };
}

class Adjunto {
  const Adjunto({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.tamano,
  });
  final String id;
  final String nombre;
  final String tipo;
  final int tamano;
  String get nombreSeguro => nombre
      .replaceAll('\\', '/')
      .split('/')
      .last
      .replaceAll(RegExp(r'[\x00-\x1f\x7f]'), '')
      .trim();
}
