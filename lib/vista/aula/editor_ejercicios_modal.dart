import 'package:flutter/material.dart';
import '../../modelo/entidades/aula_virtual.dart';
import '../../modelo/entidades/ejercicio.dart';
import '../../core/tema_app.dart';
import 'formulario_ejercicio.dart';

class EditorEjerciciosModal extends StatefulWidget {
  final NodoNivelAula nodo;
  final ValueChanged<NodoNivelAula> onGuardar;

  const EditorEjerciciosModal({
    super.key,
    required this.nodo,
    required this.onGuardar,
  });

  @override
  State<EditorEjerciciosModal> createState() => _EditorEjerciciosModalState();
}

class _EditorEjerciciosModalState extends State<EditorEjerciciosModal> {
  late TextEditingController _ctrlTitulo;
  late TextEditingController _ctrlTema;
  late String _tipoNodo;
  late List<Ejercicio> _ejercicios;

  @override
  void initState() {
    super.initState();
    _ctrlTitulo = TextEditingController(text: widget.nodo.titulo);
    _ctrlTema = TextEditingController(text: widget.nodo.tema);
    _tipoNodo = widget.nodo.tipo;
    _ejercicios = List.from(widget.nodo.ejercicios ?? []);
  }

  @override
  void dispose() {
    _ctrlTitulo.dispose();
    _ctrlTema.dispose();
    super.dispose();
  }

  void _guardar() {
    final nodoActualizado = NodoNivelAula(
      id: widget.nodo.id,
      titulo: _ctrlTitulo.text,
      tema: _ctrlTema.text,
      parentId: widget.nodo.parentId,
      tipo: _tipoNodo,
      iconoCode: widget.nodo.iconoCode,
      numeroLeccion: widget.nodo.numeroLeccion,
      coloresTemaHex: widget.nodo.coloresTemaHex,
      ejercicios: _ejercicios,
    );
    widget.onGuardar(nodoActualizado);
  }

  void _abrirFormulario(Ejercicio? ej, [int? index]) {
    final ejercicioBase = ej ?? Ejercicio(
      id: DateTime.now().millisecondsSinceEpoch,
      a: 0,
      b: 0,
      resultado: 0,
    );

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: FormularioEjercicio(
          ejercicioInicial: ejercicioBase,
          onCancelar: () => Navigator.pop(ctx),
          onGuardar: (ejercicioModificado) {
            setState(() {
              if (index != null) {
                _ejercicios[index] = ejercicioModificado;
              } else {
                _ejercicios.add(ejercicioModificado);
              }
            });
            Navigator.pop(ctx);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: ColoresApp.fondoOscuro,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 800),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Editor de Nodo',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white54),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(color: Colors.white24),
              const SizedBox(height: 16),
              
              TextField(
                controller: _ctrlTitulo,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Título del Nivel',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                ),
              ),
              const SizedBox(height: 16),
              
              TextField(
                controller: _ctrlTema,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Tema Principal',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                ),
              ),
              const SizedBox(height: 24),
              
              const Text('Tipo de Nodo', style: TextStyle(color: Colors.white70, fontSize: 16)),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'leccion', label: Text('Lección'), icon: Icon(Icons.menu_book)),
                  ButtonSegment(value: 'examen', label: Text('Examen'), icon: Icon(Icons.diamond)),
                ],
                selected: {_tipoNodo},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    _tipoNodo = newSelection.first;
                  });
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return ColoresApp.azulPrimario;
                    }
                    return Colors.transparent;
                  }),
                  foregroundColor: WidgetStateProperty.all(Colors.white),
                ),
              ),
              
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Ejercicios', style: TextStyle(color: Colors.white70, fontSize: 16)),
                  TextButton.icon(
                    icon: const Icon(Icons.add, color: ColoresApp.azulPrimario),
                    label: const Text('Nuevo Ejercicio', style: TextStyle(color: ColoresApp.azulPrimario)),
                    onPressed: () => _abrirFormulario(null),
                  )
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _ejercicios.isEmpty 
                    ? const Center(child: Text('No hay ejercicios', style: TextStyle(color: Colors.white54)))
                    : ReorderableListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: _ejercicios.length,
                        onReorder: (oldIndex, newIndex) {
                          setState(() {
                            if (newIndex > oldIndex) newIndex -= 1;
                            final item = _ejercicios.removeAt(oldIndex);
                            _ejercicios.insert(newIndex, item);
                          });
                        },
                        itemBuilder: (context, index) {
                          final ej = _ejercicios[index];
                          final esRazonamiento = (ej.tipo == TipoEjercicio.razonamientoMatematico || ej.tipo == TipoEjercicio.respuestaAbierta);
                          return Card(
                            key: ValueKey(ej.id),
                            color: ColoresApp.fondoOscuro,
                            margin: const EdgeInsets.only(bottom: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                            ),
                            child: ListTile(
                              leading: const Icon(Icons.drag_handle, color: Colors.white54),
                              title: Text(
                                esRazonamiento
                                  ? (ej.enunciado ?? 'Razonamiento')
                                  : '${ej.a} ${ej.operacion} ${ej.b} = ${ej.resultado}',
                                style: const TextStyle(color: Colors.white),
                              ),
                              subtitle: Text(ej.tipo.name, style: const TextStyle(color: Colors.white54)),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: ColoresApp.rojoSuave),
                                onPressed: () {
                                  setState(() {
                                    _ejercicios.removeAt(index);
                                  });
                                },
                              ),
                              onTap: () => _abrirFormulario(ej, index),
                            ),
                          );
                        },
                      ),
                ),
              ),
              
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _guardar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColoresApp.verdeExito,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('GUARDAR CAMBIOS', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
