import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/session/paciente.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/core/ui/paciente_widgets.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/data/estudios_repositorio.dart';

class EstudiosPage extends StatefulWidget {
  const EstudiosPage({
    super.key,
    required this.repositorio,
    required this.paciente,
    required this.onDetalle,
    this.filtroInicial,
  });
  final EstudiosRepositorio repositorio;
  final Paciente paciente;
  final ValueChanged<Estudio> onDetalle;
  final EstadoEstudio? filtroInicial;
  @override
  State<EstudiosPage> createState() => _EstudiosPageState();
}

class _EstudiosPageState extends State<EstudiosPage> {
  final _busqueda = TextEditingController();
  EstadoEstudio? _filtro;
  @override
  void initState() {
    super.initState();
    _filtro = widget.filtroInicial;
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  void _limpiar() => setState(() {
    _filtro = null;
    _busqueda.clear();
  });

  @override
  Widget build(BuildContext context) {
    final visibles = widget.repositorio.listar(
      pacienteId: widget.paciente.id,
      estado: _filtro,
      consulta: _busqueda.text,
    );
    return PaginaPaciente(
      children: [
        const EncabezadoPaciente(
          titulo: 'Mis resultados.',
          descripcion: 'Consulta tus estudios y descarga tus informes.',
          etiqueta: 'AQUÍ ESTÁ TU INFORMACIÓN',
        ),
        TextField(
          key: const Key('buscar-estudios'),
          controller: _busqueda,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: widget.paciente.esDemo
                ? 'Buscar estudio, folio o médico'
                : 'Buscar estudio o folio',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _busqueda.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpiar búsqueda',
                    onPressed: () => setState(() => _busqueda.clear()),
                    icon: const Icon(Icons.close),
                  ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: medilinkBorde),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            _chip('Todos', null),
            _chip('Disponibles', EstadoEstudio.lista),
            _chip('En proceso', EstadoEstudio.enProceso),
          ],
        ),
        const SizedBox(height: 18),
        Semantics(
          liveRegion: true,
          child: Text(
            '${visibles.length} ${visibles.length == 1 ? 'estudio encontrado' : 'estudios encontrados'}',
            style: const TextStyle(
              color: medilinkTextoSecundario,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (final estudio in visibles) ...[
          TarjetaEstudio(
            key: ValueKey(estudio.id),
            estudio: estudio,
            onAbrir: () => widget.onDetalle(estudio),
          ),
          const SizedBox(height: 16),
        ],
        if (visibles.isEmpty)
          EstadoVacio(
            titulo: 'No encontramos ese estudio',
            descripcion: 'Prueba con otro nombre o cambia el filtro.',
            onLimpiar: _limpiar,
          ),
        if (!widget.paciente.esDemo)
          const Text(
            'Puedes consultar el estado de tus estudios y abrir los resultados que el laboratorio ya liberó.',
            style: TextStyle(color: medilinkTextoSecundario, fontSize: 14),
          ),
        NotaDemo(visible: widget.paciente.esDemo),
      ],
    );
  }

  Widget _chip(String etiqueta, EstadoEstudio? estado) {
    final cantidad = widget.repositorio
        .listar(pacienteId: widget.paciente.id, estado: estado)
        .length;
    return ChoiceChip(
      label: Text('$etiqueta $cantidad'),
      selected: _filtro == estado,
      onSelected: (_) => setState(() => _filtro = estado),
      showCheckmark: false,
      selectedColor: medilinkInk,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: _filtro == estado ? Colors.white : medilinkInk,
        fontSize: 14,
      ),
      side: const BorderSide(color: medilinkBorde),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    );
  }
}
