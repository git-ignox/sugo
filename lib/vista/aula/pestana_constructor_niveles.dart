import 'package:flutter/material.dart';
import '../../modelo/entidades/aula_virtual.dart';
import '../../modelo/entidades/perfil_usuario.dart';
import '../../modelo/repositorios/impl_firebase/aulas_firestore.dart';
import '../../core/tema_app.dart';
import '../mapa/vista_mapa.dart';
import 'editor_ejercicios_modal.dart';

class PestanaConstructorNiveles extends StatefulWidget {
  final AulaVirtual aula;
  final PerfilUsuario perfilUsuario;

  const PestanaConstructorNiveles({super.key, required this.aula, required this.perfilUsuario});

  @override
  State<PestanaConstructorNiveles> createState() => _PestanaConstructorNivelesState();
}

class _PestanaConstructorNivelesState extends State<PestanaConstructorNiveles> {
  List<NodoNivelAula> _arbol = [];
  bool _cargando = true;
  ModoVistaMapa _modoActual = ModoVistaMapa.edicion;

  @override
  void initState() {
    super.initState();
    _cargarArbol();
  }

  void _cargarArbol() {
    aulasFirestore.obtenerArbolNiveles(widget.aula.id).listen((nodos) {
      if (mounted) {
        setState(() {
          if (nodos.isEmpty) {
            _arbol = [
              NodoNivelAula(
                id: 'nivel_1',
                titulo: 'Nivel 1',
                tema: 'Suma Básica',
                numeroLeccion: 1,
              )
            ];
            aulasFirestore.guardarArbolNiveles(widget.aula.id, _arbol);
          } else {
            _arbol = nodos;
          }
          _cargando = false;
        });
      }
    }, onError: (e) {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error cargando niveles: $e')),
        );
      }
    });
  }

  void _onAgregarHijo(NodoNivelAula nodoPadre) {
    final nuevoId = 'nivel_${DateTime.now().millisecondsSinceEpoch}';
    final numeroLeccion = _arbol.length + 1;
    
    final nuevoNodo = NodoNivelAula(
      id: nuevoId,
      titulo: 'Nivel $numeroLeccion',
      tema: 'Nuevo Tema',
      parentId: nodoPadre.id,
      numeroLeccion: numeroLeccion,
    );

    setState(() {
      _arbol = List.from(_arbol)..add(nuevoNodo);
    });

    aulasFirestore.guardarArbolNiveles(widget.aula.id, _arbol);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nueva lección enlazada')),
    );
  }

  void _onEditarNodo(NodoNivelAula nodo) {
    showDialog(
      context: context,
      builder: (ctx) => EditorEjerciciosModal(
        nodo: nodo,
        onGuardar: (nodoEditado) {
          setState(() {
            final idx = _arbol.indexWhere((n) => n.id == nodo.id);
            if (idx != -1) {
              final nuevaLista = List<NodoNivelAula>.from(_arbol);
              nuevaLista[idx] = nodoEditado;
              _arbol = nuevaLista;
            }
          });
          aulasFirestore.guardarArbolNiveles(widget.aula.id, _arbol);
          Navigator.pop(ctx);
        },
      ),
    );
  }

  void _onEliminarNodo(String id) {
    setState(() {
      List<String> dependientes = [];
      void buscarHijos(String idPadre) {
        dependientes.add(idPadre);
        final hijos = _arbol.where((n) => n.parentId == idPadre).toList();
        for (var h in hijos) {
          buscarHijos(h.id);
        }
      }

      buscarHijos(id);
      _arbol = _arbol.where((n) => !dependientes.contains(n.id)).toList();
    });

    aulasFirestore.guardarArbolNiveles(widget.aula.id, _arbol);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nodo y dependencias eliminados')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    final esProfesor = widget.perfilUsuario.rol == 'profesor';
    final modoEfectivo = esProfesor ? _modoActual : ModoVistaMapa.estudiante;

    return Stack(
      children: [
        // Mapa Central
        VistaMapa(
          cursoActual: 'Personalizado',
          tema: widget.perfilUsuario.tema,
          modo: modoEfectivo,
          nodosProporcionados: _arbol,
          onAgregarHijo: esProfesor ? _onAgregarHijo : null,
          onEditarNodo: esProfesor ? _onEditarNodo : null,
          onEliminarNodo: esProfesor ? _onEliminarNodo : null,
        ),
        
        // Botón Fallback si el árbol está vacío
        if (_arbol.isEmpty && esProfesor && _modoActual == ModoVistaMapa.edicion)
          Center(
            child: ElevatedButton.icon(
              onPressed: () {
                final nuevoNodo = NodoNivelAula(
                  id: 'nivel_1',
                  titulo: 'Nivel 1',
                  tema: 'Nuevo Tema',
                  numeroLeccion: 1,
                );
                setState(() {
                  _arbol = [nuevoNodo];
                });
                aulasFirestore.guardarArbolNiveles(widget.aula.id, _arbol);
              },
              icon: const Icon(Icons.add_circle_outline),
              label: const Text("Comenzar Árbol"),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColoresApp.azulPrimario,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),

        // Barra / Toggle Flotante Superior (Solo profesor)
        if (esProfesor)
          Positioned(
            top: 16,
            right: 16,
            child: Card(
              color: ColoresApp.azulOscuro.withValues(alpha: 0.9),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _BotonModo(
                      icono: Icons.edit,
                      etiqueta: 'Edición',
                      activo: _modoActual == ModoVistaMapa.edicion,
                      onTap: () => setState(() => _modoActual = ModoVistaMapa.edicion),
                    ),
                    _BotonModo(
                      icono: Icons.local_fire_department,
                      etiqueta: 'Calor',
                      activo: _modoActual == ModoVistaMapa.calor,
                      onTap: () => setState(() => _modoActual = ModoVistaMapa.calor),
                    ),
                    _BotonModo(
                      icono: Icons.play_arrow,
                      etiqueta: 'Simular',
                      activo: _modoActual == ModoVistaMapa.simulacion,
                      onTap: () => setState(() => _modoActual = ModoVistaMapa.simulacion),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BotonModo extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final bool activo;
  final VoidCallback onTap;

  const _BotonModo({
    required this.icono,
    required this.etiqueta,
    required this.activo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: activo ? ColoresApp.azulPrimario : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icono, color: activo ? Colors.white : Colors.white54, size: 20),
            if (activo) ...[
              const SizedBox(width: 6),
              Text(etiqueta, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
            ]
          ],
        ),
      ),
    );
  }
}
