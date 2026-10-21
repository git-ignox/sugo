import 'package:flutter/material.dart';

import '../../modelo/entidades/perfil_usuario.dart';
import '../../controlador/controlador_perfil.dart';
import '../../core/tema_app.dart';
import '../../widgets/componentes_ui.dart';
import '../../core/constantes_app.dart';
import '../../servicios/progreso_service.dart';
import '../leccion/pantalla_leccion.dart';
import '../leccion/pantalla_fracciones.dart';
import '../leccion/pantalla_intro_tabla.dart';
import '../../widgets/nodo_isometrico.dart';
import '../../widgets/nodo_examen.dart';

import '../../modelo/entidades/aula_virtual.dart';

enum ModoVistaMapa { estudiante, edicion, simulacion, calor }

class VistaMapa extends StatefulWidget {
  final String cursoActual;
  final String tema;
  final ModoVistaMapa modo;
  final List<NodoNivelAula> nodosProporcionados;
  final void Function(NodoNivelAula)? onAgregarHijo;
  final void Function(NodoNivelAula)? onEditarNodo;
  final void Function(String)? onEliminarNodo;

  const VistaMapa({
    super.key,
    required this.cursoActual,
    required this.tema,
    this.modo = ModoVistaMapa.estudiante,
    this.nodosProporcionados = const [],
    this.onAgregarHijo,
    this.onEditarNodo,
    this.onEliminarNodo,
  });

  @override
  State<VistaMapa> createState() => _EstadoVistaMapa();
}

class _EstadoVistaMapa extends State<VistaMapa> {
  // Controlador de scroll
  final ScrollController controladorScroll = ScrollController();

  int nivelMaximo = 1;
  Map<int, String> leccionesCompletadas = {};
  PerfilUsuario? _perfilTemp;

  // Grafos de nodos
  List<NodoNivelAula> _nodosCrudos = [];
  List<List<NodoNivelAula>> _nivelesEstructurales = [];
  final Map<String, Offset> _posicionesNodos = {};

  final double _nodoSize = 70.0;
  final double _nivelHeight = 180.0;

  @override
  void initState() {
    super.initState();
    _nodosCrudos = widget.nodosProporcionados;
    cargarProgreso();
  }

  @override
  void didUpdateWidget(VistaMapa oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nodosProporcionados != widget.nodosProporcionados) {
      setState(() {
        _nodosCrudos = widget.nodosProporcionados;
      });
    }
  }

  Future<void> cargarProgreso() async {
    final perfil = await controladorPerfil.cargarPerfil();
    if (perfil != null && mounted) {
      setState(() {
        _perfilTemp = perfil;
        nivelMaximo = perfil.nivelesMaximosPorCurso[widget.cursoActual] ?? 1;
        final list = perfil.leccionesCompletadasPorCurso[widget.cursoActual] ?? [];
        leccionesCompletadas = { for (var l in list) l : "completed" };
      });
    }
  }

  void _calcularEstructuraGrafos(double screenWidth) {
    if (_nodosCrudos.isEmpty) return;

    // 1. Calcular Profundidades
    Map<String, int> profundidades = {};
    Map<String, NodoNivelAula> mapaNodos = { for (var n in _nodosCrudos) n.id : n };
    
    int obtenerProfundidad(String id) {
      if (profundidades.containsKey(id)) return profundidades[id]!;
      final nodo = mapaNodos[id]!;
      if (nodo.parentId == null || !mapaNodos.containsKey(nodo.parentId)) {
        profundidades[id] = 0;
        return 0;
      }
      int profPadre = obtenerProfundidad(nodo.parentId!);
      profundidades[id] = profPadre + 1;
      return profPadre + 1;
    }

    for (var n in _nodosCrudos) {
      obtenerProfundidad(n.id);
    }

    // 2. Agrupar por Niveles (Filas)
    int maxProf = profundidades.values.fold(0, (max, v) => v > max ? v : max);
    _nivelesEstructurales = List.generate(maxProf + 1, (_) => []);
    
    for (var n in _nodosCrudos) {
      _nivelesEstructurales[profundidades[n.id]!].add(n);
    }

    // 3. Asignar Posiciones (X, Y)
    _posicionesNodos.clear();
    double currentY = 100.0; // Margen superior

    for (int i = 0; i < _nivelesEstructurales.length; i++) {
      final nodosEnNivel = _nivelesEstructurales[i];
      final double widthPerNode = screenWidth / nodosEnNivel.length;

      for (int j = 0; j < nodosEnNivel.length; j++) {
        final nodo = nodosEnNivel[j];
        final double currentX = (widthPerNode * j) + (widthPerNode / 2);
        
        _posicionesNodos[nodo.id] = Offset(currentX, currentY);
      }
      currentY += _nivelHeight; 
    }
  }

  bool _estaNodoDesbloqueado(NodoNivelAula nodo) {
    // Si estamos en modo edición o simulación, mostramos todo desbloqueado
    if (widget.modo == ModoVistaMapa.edicion || widget.modo == ModoVistaMapa.simulacion) {
      return true;
    }
    if (nodo.parentId == null) return true;
    final padreOpt = _nodosCrudos.where((n) => n.id == nodo.parentId).toList();
    if (padreOpt.isEmpty) return true;
    final padre = padreOpt.first;
    return leccionesCompletadas.containsKey(padre.numeroLeccion);
  }

  void scrollAlNivel(int nivel) {
    try {
      final nodoOpt = _nodosCrudos.where((n) => n.numeroLeccion == nivel).toList();
      if (nodoOpt.isNotEmpty) {
        final nodoId = nodoOpt.first.id;
        if (_posicionesNodos.containsKey(nodoId)) {
          final dy = _posicionesNodos[nodoId]!.dy;
          final offset = (dy - MediaQuery.of(context).size.height / 2)
              .clamp(0.0, controladorScroll.position.maxScrollExtent);
          controladorScroll.animateTo(offset,
              duration: const Duration(milliseconds: 800), curve: Curves.easeOut);
        }
      }
    } catch (e) {
      debugPrint('Error al hacer scroll al nivel $nivel: $e');
    }
  }

  void _onDoubleTapNodo(NodoNivelAula nodo) {
    if (widget.modo == ModoVistaMapa.edicion) {
      if (widget.onEditarNodo != null) {
        widget.onEditarNodo!(nodo);
      }
    }
  }

  Future<void> alTocarNodo(NodoNivelAula nodo) async {
    switch (widget.modo) {
      case ModoVistaMapa.estudiante:
      case ModoVistaMapa.simulacion:
        await _iniciarNivel(nodo.numeroLeccion, esExamen: nodo.tipo == 'examen', esPruebaSalto: false);
        break;
      case ModoVistaMapa.edicion:
        _mostrarMenuOpciones(nodo);
        break;
      case ModoVistaMapa.calor:
        // Solo visual
        break;
    }
  }

  void _mostrarMenuOpciones(NodoNivelAula nodo) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ColoresApp.fondoOscuro,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.add, color: ColoresApp.azulPrimario),
                title: const Text('Añadir Sub-lección', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(ctx);
                  if (widget.onAgregarHijo != null) widget.onAgregarHijo!(nodo);
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit, color: ColoresApp.moradoAcento),
                title: const Text('Editar Lección', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(ctx);
                  if (widget.onEditarNodo != null) widget.onEditarNodo!(nodo);
                },
              ),
              if (nodo.id != 'nivel_1')
                ListTile(
                  leading: const Icon(Icons.delete, color: ColoresApp.rojoSuave),
                  title: const Text('Eliminar Lección (y sub-lecciones)', style: TextStyle(color: ColoresApp.rojoSuave)),
                  onTap: () {
                    Navigator.pop(ctx);
                    if (widget.onEliminarNodo != null) widget.onEliminarNodo!(nodo.id);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _iniciarNivel(int numeroNivel,
      {required bool esExamen, required bool esPruebaSalto}) async {
    final nodoOpt = _nodosCrudos.where((n) => n.numeroLeccion == numeroNivel).toList();
    bool bloqueado = true;
    if (nodoOpt.isNotEmpty) {
      bloqueado = !_estaNodoDesbloqueado(nodoOpt.first);
    } else {
      bloqueado = numeroNivel > nivelMaximo;
    }
    if (esPruebaSalto) bloqueado = false;

    if (bloqueado && !esExamen) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lección Bloqueada")));
      return;
    }

    if (!mounted || _perfilTemp == null) return;

    // LÓGICA DE PROGRESIÓN Y NAVEGACIÓN
    bool esModoLibre = false;
    String curso = widget.cursoActual;

    if (curso == 'Suma' || curso == 'Resta') {
      if (ProgresoService.desbloqueaModoLibre(_perfilTemp!, curso) && numeroNivel > kMaxLeccionesSuma) {
        esModoLibre = true;
      }
    } else if (curso == 'Multiplicación') {
      if (numeroNivel <= kMaxLeccionesMultBase && ProgresoService.esLeccionOrdenada(numeroNivel)) {
        await Navigator.push(
            context,
            MaterialPageRoute(
                builder: (ctx) => PantallaIntroTabla(
                    numeroTabla: ProgresoService.tablaActiva(numeroNivel),
                    alContinuar: () => Navigator.pop(ctx))));
      } else if (numeroNivel > kFinMultMixto) {
         esModoLibre = true; 
      }
    } else if (curso == 'División') {
      if (numeroNivel > kMaxLeccionesDiv && ProgresoService.desbloqueaFracciones(_perfilTemp!)) {
        curso = 'Fracciones'; 
      }
    }

    final bool? aprobado;
    if (curso == 'Fracciones') {
      aprobado = await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (ctx) => PantallaFracciones(
                  numeroLeccion: numeroNivel,
                  modoOscuro: Theme.of(context).brightness == Brightness.dark,
              )));
    } else {
      aprobado = await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (ctx) => PantallaLeccion(
                  numeroLeccion: numeroNivel,
                  modoOscuro: Theme.of(context).brightness == Brightness.dark,
                  esModoExamen: esExamen || esPruebaSalto,
                  cursoActual: curso,
                  modoLibre: esModoLibre,
              )));
    }

    if (!mounted) return;

    if (aprobado == true) {
      if (esPruebaSalto) {
        for (int i = 1; i <= numeroNivel; i++) {
          if (i > nivelMaximo) nivelMaximo = i;
          leccionesCompletadas[i] = "completed";
        }
        nivelMaximo = numeroNivel + 1;
      } else {
        leccionesCompletadas[numeroNivel] = "completed";
        if (numeroNivel >= nivelMaximo) nivelMaximo = numeroNivel + 1;
      }

      await controladorPerfil.actualizarProgreso(
        nivelMaximo: nivelMaximo,
        progreso: nivelMaximo, 
        leccionesCompletadas: leccionesCompletadas,
        curso: widget.cursoActual,
      );
      if (!mounted) return;
      cargarProgreso();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, restricciones) {
        final double screenWidth = restricciones.maxWidth;
        _calcularEstructuraGrafos(screenWidth);

        final double alturaTotal = (_nivelesEstructurales.length * _nivelHeight) + 300;

        return Stack(
          children: [
            SingleChildScrollView(
              controller: controladorScroll,
              physics: const BouncingScrollPhysics(),
              child: SizedBox(
                width: screenWidth,
                height: alturaTotal,
                child: Stack(
                  children: [
                    // CAPA 1: RAMAS (Curvas Bézier)
                    CustomPaint(
                      size: Size(screenWidth, alturaTotal),
                      painter: RamasPainter(
                        niveles: _nivelesEstructurales,
                        posiciones: _posicionesNodos,
                      ),
                    ),

                    // CAPA 2: NODOS ISOMÉTRICOS
                    ..._construirNodosVisuales(),
                  ],
                ),
              ),
            ),

            // CABECERA FLOTANTE (Oculta en modo edición)
            if (widget.modo != ModoVistaMapa.edicion && widget.modo != ModoVistaMapa.calor)
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TarjetaSuave(
                    relleno: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    hijo: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Nivel Actual",
                                style: TextStyle(color: Colors.grey, fontSize: 12)),
                            Text("$nivelMaximo",
                                style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: ColoresApp.azulPrimario)),
                          ],
                        ),
                        Boton3D(
                          texto: "IR AL NIVEL",
                          alto: 36,
                          icono: Icons.my_location,
                          alPresionar: () => scrollAlNivel(nivelMaximo),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
    });
  }

  List<Widget> _construirNodosVisuales() {
    List<Widget> widgets = [];
    
    for (var nivel in _nivelesEstructurales) {
      for (var nodo in nivel) {
        final pos = _posicionesNodos[nodo.id]!;
        final actualSize = nodo.tipo == 'examen' ? _nodoSize * 1.3 : _nodoSize;
        
        final bool isCompleted = leccionesCompletadas.containsKey(nodo.numeroLeccion);
        final bool isLocked = !_estaNodoDesbloqueado(nodo);
        
        // Calcular nivel de repetición: (esto podría venir de Firestore, por ahora simulado o 0)
        final int repeticion = isCompleted ? 1 : 0; 
        
        Widget nodeWidget;
        
        List<Color>? themeColors;
        if (nodo.coloresTemaHex != null && nodo.coloresTemaHex!.isNotEmpty) {
          themeColors = nodo.coloresTemaHex!.map((c) {
             return Color(int.parse(c.replaceAll('#', '0xff')));
          }).toList();
        }

        // Modo calor visual: Forzar colores según completado o dificultad
        if (widget.modo == ModoVistaMapa.calor) {
          if (isCompleted) {
            themeColors = [Colors.green];
          } else {
            themeColors = [Colors.orange];
          }
        }

        IconData icono = Icons.star;
        if (nodo.iconoCode != null) {
          // ignore: non_const_argument_for_const_parameter
          icono = IconData(nodo.iconoCode!, fontFamily: 'MaterialIcons');
        }

        if (nodo.tipo == 'examen') {
          nodeWidget = NodoExamen(
            size: actualSize,
            isLocked: isLocked,
            isCompleted: isCompleted,
            maxThickness: 20.0, 
            onTap: () => alTocarNodo(nodo),
            onDoubleTap: () => _onDoubleTapNodo(nodo),
            coloresTema: themeColors,
            child: Icon(icono, color: const Color(0xFF1A1A24), size: 40),
          );
        } else {
          nodeWidget = NodoIsometrico(
            size: actualSize,
            isLocked: isLocked,
            isCompleted: isCompleted,
            repetitionLevel: repeticion,
            maxThickness: 24.0, 
            onTap: () => alTocarNodo(nodo),
            onDoubleTap: () => _onDoubleTapNodo(nodo),
            coloresTema: themeColors,
            child: Icon(icono, color: const Color(0xFF1A1A24), size: 32),
          );
        }

        widgets.add(
          Positioned(
            left: pos.dx - actualSize, 
            top: pos.dy - actualSize - 20, 
            child: nodeWidget,
          ),
        );
      }
    }
    return widgets;
  }
}

// Custom Painter para dibujar las ramas que bajan
class RamasPainter extends CustomPainter {
  final List<List<NodoNivelAula>> niveles;
  final Map<String, Offset> posiciones;

  RamasPainter({required this.niveles, required this.posiciones});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paintRuta = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0
      ..strokeCap = StrokeCap.round;

    final Paint paintRutaBorde = Paint()
      ..color = Colors.white10
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14.0
      ..strokeCap = StrokeCap.round;

    for (var nivel in niveles) {
      for (var nodo in nivel) {
        if (nodo.parentId != null && posiciones.containsKey(nodo.parentId)) {
          final Offset start = posiciones[nodo.parentId]!;
          final Offset end = posiciones[nodo.id]!;

          final Path path = Path();
          path.moveTo(start.dx, start.dy);
          
          final double controlY = (start.dy + end.dy) / 2;
          path.cubicTo(
            start.dx, controlY, 
            end.dx, controlY,   
            end.dx, end.dy,     
          );

          canvas.drawPath(path, paintRutaBorde);
          canvas.drawPath(path, paintRuta);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
