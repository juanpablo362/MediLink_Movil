import 'package:medilinkmovil/features/estudios/data/estudio.dart';

/// Catálogo en memoria. No realiza solicitudes de red ni almacena expedientes.
class EstudiosRepositorio {
  const EstudiosRepositorio() : _datos = _estudios;
  EstudiosRepositorio.remoto(List<Estudio> datos)
    : _datos = List.unmodifiable(datos);
  final List<Estudio> _datos;

  static const _estudios = [
    Estudio(
      id: 'bh-andrea',
      folio: 'ML-01040',
      nombre: 'Biometría hemática completa',
      categoria: 'Hematología',
      lugar: 'Laboratorio Clínico Aurora',
      fecha: '21/11/2026',
      entrega: '22/11/2026',
      estado: EstadoEstudio.lista,
    ),
    Estudio(
      id: 'qs-andrea',
      folio: 'ML-01040',
      nombre: 'Química sanguínea de 6 elementos',
      categoria: 'Bioquímica',
      lugar: 'Laboratorio Clínico Aurora',
      fecha: '21/11/2026',
      entrega: '22/11/2026',
      estado: EstadoEstudio.lista,
    ),
    Estudio(
      id: 'lipidos-andrea',
      folio: 'ML-01040',
      nombre: 'Perfil de lípidos',
      categoria: 'Bioquímica',
      lugar: 'Laboratorio Clínico Aurora',
      fecha: '21/11/2026',
      entrega: '22/11/2026',
      estado: EstadoEstudio.lista,
    ),
    Estudio(
      id: 'hb-andrea',
      folio: 'ML-01052',
      nombre: 'Hemoglobina glucosilada',
      categoria: 'Bioquímica',
      lugar: 'Laboratorio Clínico Aurora',
      fecha: '29/11/2026',
      entrega: '01/12/2026',
      medico: 'Dra. Sofía Cárdenas',
      estado: EstadoEstudio.enProceso,
    ),
    Estudio(
      id: 'lipidos-roberto',
      pacienteId: 'roberto',
      folio: 'ML-01041',
      nombre: 'Perfil de lípidos',
      categoria: 'Bioquímica',
      lugar: 'Laboratorio Clínico Aurora',
      fecha: '22/11/2026',
      entrega: '23/11/2026',
      medico: 'Dr. Rodrigo Saldaña',
      estado: EstadoEstudio.lista,
    ),
    Estudio(
      id: 'rx-roberto',
      pacienteId: 'roberto',
      folio: 'ML-01041',
      nombre: 'Radiografía de tórax',
      categoria: 'Imagenología',
      lugar: 'Laboratorio Clínico Aurora',
      fecha: '22/11/2026',
      entrega: '23/11/2026',
      medico: 'Dr. Rodrigo Saldaña',
      estado: EstadoEstudio.lista,
      esImagen: true,
    ),
    Estudio(
      id: 'tc-roberto',
      pacienteId: 'roberto',
      folio: 'ML-01053',
      nombre: 'Tomografía de cráneo',
      categoria: 'Imagenología',
      lugar: 'Centro Diagnóstico Norte',
      fecha: '30/11/2026',
      entrega: '02/12/2026',
      medico: 'Dr. Rodrigo Saldaña',
      estado: EstadoEstudio.enProceso,
      esImagen: true,
    ),
  ];

  List<Estudio> listar({
    String pacienteId = 'andrea',
    EstadoEstudio? estado,
    String consulta = '',
  }) {
    final texto = normalizarBusqueda(consulta.trim());
    return List.unmodifiable(
      _datos.where(
        (e) =>
            e.pacienteId == pacienteId &&
            (estado == null || e.estado == estado) &&
            (texto.isEmpty ||
                normalizarBusqueda(
                  '${e.nombre} ${e.folio} ${e.medico} ${e.categoria}',
                ).contains(texto)),
      ),
    );
  }
}

String normalizarBusqueda(String valor) {
  const acentos = 'áéíóúüñ';
  const simples = 'aeiouun';
  var texto = valor.toLowerCase();
  for (var i = 0; i < acentos.length; i++) {
    texto = texto.replaceAll(acentos[i], simples[i]);
  }
  return texto;
}
