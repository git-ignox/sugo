import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';

import '../../modelo/datos/datos_ejercicios.dart';
import '../../controlador/controlador_perfil.dart';
import '../../core/tema_app.dart';

import '../../servicios/servicio_ia.dart';
import '../../servicios/motor_cognitivo.dart';
import '../../servicios/generador_ejercicios.dart';
import '../../modelo/entidades/habilidad.dart';
import '../../modelo/entidades/sesion_estudio.dart';
import '../../servicios/generador_matematico.dart';

class PantallaFracciones extends StatefulWidget {
  final int numeroLeccion;
  final bool modoOscuro;

  const PantallaFracciones({
    super.key,
    required this.numeroLeccion,
    this.modoOscuro = false,
  });

  @override
  State<PantallaFracciones> createState() => _PantallaFraccionesState();
}

class _PantallaFraccionesState extends State<PantallaFracciones>
    with TickerProviderStateMixin {
  late List<EjercicioModelo> ejercicios = [];
  int indiceActual = 0;

  bool revisado = false;
  bool correcto = false;
  String? feedbackIA;
  bool analizandoIA = false;

  DateTime? tiempoInicio;
  final Stopwatch _cronometro = Stopwatch();
  int cantidadAciertos = 0;
  int _edadEstudiante = 8;

  ProblemaFraccion? problemaFraccion;
  
  // Estado para las respuestas (usado en inputs directos si se quieren añadir, 
  // pero para fracciones muchas veces opción múltiple es más claro)
  String seleccion = '';
  
  // Usaremos teclado solo si el usuario debe escribir la fracción "A/B". En lugar de eso,
  // dado que las fracciones son complejas de tipear en un teclado simple, 
  // mostraremos opciones para todas las lecciones de fracciones por su naturaleza.
  // La lógica en GeneradorMatematico ya provee "opciones" o variables para comparar.
  
  final AudioPlayer reproductorAudio = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _cargarEjercicios();
  }

  @override
  void dispose() {
    reproductorAudio.dispose();
    super.dispose();
  }

  Future<void> _cargarEjercicios() async {
    final perfil = await controladorPerfil.cargarPerfil();
    if (perfil == null) return;

    if (mounted) {
      setState(() {
        _edadEstudiante = perfil.edad;
        
      });
      
      final ejerciciosCargados = await GeneradorEjercicios.obtenerEjerciciosParaLeccion(
        numeroLeccion: widget.numeroLeccion,
        curso: 'Fracciones',
        perfil: perfil,
        cantidad: 10,
      );

      if (mounted) {
        setState(() {
          ejercicios = ejerciciosCargados;
          tiempoInicio = DateTime.now();
          _cronometro.start();
          configurarEjercicioActual();
        });
      }
    }
  }

  void configurarEjercicioActual() {
    revisado = false;
    correcto = false;
    feedbackIA = null;
    seleccion = '';

    problemaFraccion = GeneradorMatematico.generarProblemaFraccion(
      leccionId: widget.numeroLeccion,
    );
  }

  Future<void> reproducirSonido(bool exito) async {
    try {
      if (exito) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.mediumImpact();
      }
    } catch (e) {
      debugPrint("Error al reproducir sonido: \$e");
    }
  }

  void alSeleccionarOpcion(String opcion) {
    if (revisado) return;
    setState(() {
      seleccion = opcion;
    });
  }

  Future<void> verificarRespuesta() async {
    if (correcto) {
      siguienteEjercicio();
      return;
    }

    if (revisado) {
      setState(() {
        revisado = false;
        correcto = false;
        seleccion = '';
      });
      return;
    }

    if (seleccion.isEmpty) return; // Debe seleccionar algo
    
    final esCorrecto = seleccion == problemaFraccion!.respuestaCorrecta;
    
    if (!esCorrecto) {
      setState(() => analizandoIA = true);
      final ej = problemaFraccion!.ejercicio;
      
      ServicioIA.analizarError(
              edad: _edadEstudiante,
              a: ej.a,
              b: ej.b,
              resultadoEsperado: 1, // Placeholder
              respuestaUsuario: seleccion,
              operacion: 'fraccion')
          .then((analisis) {
        if (mounted) {
          setState(() {
            analizandoIA = false;
            if (analisis != null) {
              feedbackIA = "\u{1F4A1} ${analisis.pista}";
            } else {
               feedbackIA = "\u{26A0}\u{FE0F} Revisa bien los numeradores y denominadores.";
            }
          });
        }
      });
    }

    setState(() {
      revisado = true;
      correcto = esCorrecto;
      if (correcto) {
        cantidadAciertos++;
        reproducirSonido(true);
      } else {
        reproducirSonido(false);
      }
    });

    if (esCorrecto) {
      Future.delayed(const Duration(milliseconds: 700), siguienteEjercicio);
    }
  }

  void siguienteEjercicio() {
    if (indiceActual < ejercicios.length - 1) {
      setState(() {
        indiceActual++;
        configurarEjercicioActual();
      });
    } else {
      finalizarLeccion();
    }
  }

  void finalizarLeccion() {
    _cronometro.stop();
    final tiempoUsado = _cronometro.elapsed.inSeconds.toDouble();
    final tiempoEsperado = ejercicios.length * 5.0;

    int calificacion = MotorCognitivo.calificarSesion(
        aciertos: cantidadAciertos,
        total: ejercicios.length,
        tiempoUsado: tiempoUsado,
        tiempoEsperado: tiempoEsperado);

    final sesion = SesionEstudio(
      fecha: DateTime.now(),
      calificacion: calificacion,
      comentariosIA: "Excelente trabajo en fracciones",
    );

    final habilidad = Habilidad(
      id: "fracciones",
      fuerza: MotorCognitivo.actualizarFuerza(
          0.5, cantidadAciertos > ejercicios.length * 0.7),
      ultimaPractica: DateTime.now(),
    );

    controladorPerfil.actualizarEstadisticas(
      nuevasHabilidades: [habilidad],
      nuevaSesion: sesion,
    );
    
    Navigator.pop(context, cantidadAciertos >= ejercicios.length * 0.7);
  }

  @override
  Widget build(BuildContext context) {
    if (ejercicios.isEmpty || problemaFraccion == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final colorFondo = ColoresApp.fondo(context);
    final colorTarjeta = ColoresApp.tarjeta(context);
    final colorTexto = ColoresApp.texto(context);
    final colorSubtexto = ColoresApp.textoSecundario(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: colorTexto, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Nivel ${widget.numeroLeccion}",
              style: TextStyle(
                fontFamily: TipografiaApp.fuentePrincipal,
                color: colorTexto,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            Text(
              '${indiceActual + 1} / ${ejercicios.length}',
              style: TextStyle(
                fontFamily: TipografiaApp.fuentePrincipal,
                color: colorSubtexto,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
      body: Container(
        color: colorFondo,
        child: Column(
          children: [
            const SizedBox(height: 100),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 120),
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: colorTarjeta,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(widget.modoOscuro ? 50 : 10),
                          offset: const Offset(0, 4),
                          blurRadius: 12,
                        )
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _obtenerInstruccion(),
                            style: TextStyle(
                              color: colorSubtexto,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: TipografiaApp.fuentePrincipal,
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        
                        _construirPanelProblema(colorTexto),

                        const SizedBox(height: 40),
                        
                        _construirPanelOpciones(colorTexto),

                        if (analizandoIA)
                          _construirIndicadorIA(colorTexto)
                        else if (feedbackIA != null)
                          _construirAlertaIA(colorTexto),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomSheet: _construirBarraInferior(),
    );
  }

  String _obtenerInstruccion() {
    switch (problemaFraccion!.tipoLeccion) {
      case 'basico':
        return "¿Qué fracción es esta?";
      case 'equivalentes':
        return "Encuentra la fracción equivalente:";
      case 'comparar':
        return "¿Cuál fracción es mayor?";
      case 'suma':
        return "Suma las fracciones:";
      default:
        return "Resuelve:";
    }
  }

  Widget _construirPanelProblema(Color colorTexto) {
    final pb = problemaFraccion!;
    
    if (pb.tipoLeccion == 'basico' || pb.tipoLeccion == 'equivalentes') {
      return _construirVisualizacionFraccion(pb.ejercicio.a, pb.ejercicio.b, colorTexto, tamano: 60);
    } else if (pb.tipoLeccion == 'comparar') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _construirVisualizacionFraccion(pb.ejercicio.a, pb.ejercicio.b, colorTexto, tamano: 50),
          Text("vs", style: TextStyle(color: colorTexto, fontSize: 24, fontWeight: FontWeight.bold)),
          _construirVisualizacionFraccion(pb.a2!, pb.b2!, colorTexto, tamano: 50),
        ],
      );
    } else if (pb.tipoLeccion == 'suma') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _construirVisualizacionFraccion(pb.ejercicio.a, pb.ejercicio.b, colorTexto, tamano: 45),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text("+", style: TextStyle(color: colorTexto, fontSize: 36, fontWeight: FontWeight.bold)),
          ),
          _construirVisualizacionFraccion(pb.a2!, pb.b2!, colorTexto, tamano: 45),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text("=", style: TextStyle(color: colorTexto, fontSize: 36, fontWeight: FontWeight.bold)),
          ),
          const Text("?", style: TextStyle(color: ColoresApp.azulPrimario, fontSize: 48, fontWeight: FontWeight.bold)),
        ],
      );
    }
    return const SizedBox();
  }

  Widget _construirPanelOpciones(Color colorTexto) {
    final pb = problemaFraccion!;
    List<String> opciones = pb.opciones;
    
    if (pb.tipoLeccion == 'comparar') {
      opciones = ['${pb.ejercicio.a}/${pb.ejercicio.b}', '${pb.a2!}/${pb.b2!}'];
    }
    
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      alignment: WrapAlignment.center,
      children: opciones.map((opc) {
        final seleccionado = seleccion == opc;
        final partes = opc.split('/');
        final num = int.parse(partes[0]);
        final den = int.parse(partes[1]);
        
        Color colorFondo = widget.modoOscuro ? const Color(0xFF444444) : Colors.white;
        Color colorBorde = widget.modoOscuro ? Colors.grey.shade600 : Colors.grey.shade300;
        
        if (revisado && seleccion == opc) {
          if (correcto) {
            colorFondo = ColoresApp.verdeExito.withAlpha(50);
            colorBorde = ColoresApp.verdeExito;
          } else {
            colorFondo = ColoresApp.rojoSuave.withAlpha(50);
            colorBorde = ColoresApp.rojoSuave;
          }
        } else if (revisado && opc == pb.respuestaCorrecta && !correcto) {
           colorBorde = ColoresApp.verdeExito; // Muestra la correcta
        } else if (seleccionado) {
           colorFondo = ColoresApp.azulPrimario.withAlpha(30);
           colorBorde = ColoresApp.azulPrimario;
        }

        return GestureDetector(
          onTap: () => alSeleccionarOpcion(opc),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: colorFondo,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colorBorde, width: 3),
            ),
            child: _construirVisualizacionFraccion(num, den, colorTexto, tamano: 32),
          ),
        );
      }).toList(),
    );
  }

  Widget _construirVisualizacionFraccion(int numerador, int denominador, Color colorTexto, {double tamano = 40}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          numerador.toString(),
          style: TextStyle(
            fontFamily: TipografiaApp.fuentePrincipal,
            fontSize: tamano,
            fontWeight: FontWeight.bold,
            color: colorTexto,
            height: 1.0,
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          height: tamano * 0.1,
          width: tamano * 1.2,
          color: colorTexto,
        ),
        Text(
          denominador.toString(),
          style: TextStyle(
            fontFamily: TipografiaApp.fuentePrincipal,
            fontSize: tamano,
            fontWeight: FontWeight.bold,
            color: colorTexto,
            height: 1.0,
          ),
        ),
      ],
    );
  }

  Widget _construirIndicadorIA(Color colorTexto) {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColoresApp.azulPrimario.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColoresApp.azulPrimario),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(ColoresApp.azulPrimario),
            ),
          ),
          const SizedBox(width: 10),
          Text("El maestro SuGo está pensando...", style: TextStyle(color: colorTexto)),
        ],
      ),
    );
  }

  Widget _construirAlertaIA(Color colorTexto) {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColoresApp.amarilloAtencion.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColoresApp.amarilloAtencion),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb, color: ColoresApp.amarilloAtencion),
          const SizedBox(width: 10),
          Expanded(
            child: Text(feedbackIA!, style: TextStyle(color: colorTexto, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _construirBarraInferior() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: widget.modoOscuro ? const Color(0xFF202020) : const Color(0xFFFBF7F2),
        boxShadow: const [BoxShadow(color: Colors.black12, offset: Offset(0, -2), blurRadius: 10)],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: seleccion.isEmpty ? null : verificarRespuesta,
          style: ElevatedButton.styleFrom(
            backgroundColor: revisado
                ? (correcto ? const Color(0xFF58CC02) : const Color(0xFFFF4B4B))
                : (seleccion.isEmpty ? Colors.grey : const Color(0xFF58CC02)),
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 0,
          ),
          child: Text(
            revisado ? "CONTINUAR" : "COMPROBAR",
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.0),
          ),
        ),
      ),
    );
  }
}



