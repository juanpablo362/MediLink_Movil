import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/session/paciente.dart';
import 'package:medilinkmovil/core/theme/medilink_theme.dart';
import 'package:medilinkmovil/core/ui/paciente_widgets.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/data/estudios_repositorio.dart';

/// Lista de estudios del paciente con búsqueda y filtro por estado.
/// Conserva estos valores en su State y recibe la navegación desde PacienteShell.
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
  // Permite entrar desde Inicio con «Todos» (null) o «En proceso» seleccionado.
  final EstadoEstudio? filtroInicial;
  @override
  State<EstudiosPage> createState() => _EstudiosPageState();
}

class _EstudiosPageState extends State<EstudiosPage> {
  // Mantiene el texto del buscador; null en _filtro incluye todos los estados.
  final _busqueda = TextEditingController();
  EstadoEstudio? _filtro;
  @override
  void initState() {
    super.initState();
    // Aplica el filtro que PacienteShell recibió del botón de Inicio.
    _filtro = widget.filtroInicial;
  }

  @override
  void dispose() {
    // Libera los recursos del campo de texto al destruir esta pantalla.
    _busqueda.dispose();
    super.dispose();
  }

  // Restablece la consulta completa desde el mensaje de lista vacía.
  void _limpiar() => setState(() {
    _filtro = null;
    _busqueda.clear();
  });

  @override
  Widget build(BuildContext context) {
    // Combina paciente, estado y texto sobre los estudios cargados en memoria.
    // El repositorio normaliza mayúsculas y acentos para comparar la búsqueda.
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
          // Cada cambio vuelve a ejecutar build y recalcula la lista visible.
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
                    // La cruz borra el texto y conserva el filtro de estado.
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
        // Anuncia a los lectores de pantalla cuántos estudios coinciden.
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
            // Mantiene la identidad de cada tarjeta cuando cambia el filtrado.
            key: ValueKey(estudio.id),
            estudio: estudio,
            // Entrega el estudio elegido al contenedor para abrir su detalle.
            onAbrir: () => widget.onDetalle(estudio),
          ),
          const SizedBox(height: 16),
        ],
        // Ofrece recuperar la lista cuando la combinación de filtros queda vacía.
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

  // Cada chip cuenta todos los estudios de su estado, sin aplicar el buscador.
  // Al elegirlo, setState actualiza el filtro y reconstruye la lista.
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
