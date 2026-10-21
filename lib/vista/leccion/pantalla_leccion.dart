import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';

import '../../modelo/datos/datos_ejercicios.dart';
import '../../controlador/controlador_perfil.dart';
import '../../core/tema_app.dart';
import '../../widgets/componentes_ui.dart';

import '../../servicios/servicio_ia.dart';
import '../../servicios/motor_cognitivo.dart';
import '../../modelo/entidades/habilidad.dart';
import '../../modelo/entidades/sesion_estudio.dart';
import '../../modelo/entidades/error_matematico.dart';
import '../../servicios/generador_matematico.dart';
import '../../modelo/entidades/estado_estudiante.dart';
import '../../servicios/adaptativo/generador_adaptativo.dart';

import 'dart:math';

class PantallaLeccion extends StatefulWidget {
  final int numeroLeccion;
  final bool modoOscuro;
  final bool esModoExamen;
  final String cursoActual;
  final bool modoLibre;
  final bool modoRepaso;

  const PantallaLeccion({
    super.key,
    required this.numeroLeccion,
    this.modoOscuro = false,
    this.esModoExamen = false,
    this.cursoActual = 'Suma',
    this.modoLibre = false,
    this.modoRepaso = false,
  });

  @override
  State<PantallaLeccion> createState() => _PantallaLeccionState();
}

class _PantallaLeccionState extends State<PantallaLeccion>
    with TickerProviderStateMixin {
  late List<EjercicioModelo> ejercicios = [];
  int indiceActual = 0;

  StudentState? _studentState;
  final List<ErrorType> _recentErrors = [];
  bool get _esModeloPRO => true; // SIEMPRE encendido para escalar de 1 a 500 niveles de forma fluida.

  // ESTADO GENÉRICO DE LA LECCIÓN
  bool revisado = false;
  bool correcto = false;
  String? feedbackIA;
  bool analizandoIA = false;

  // Puntuación y Tiempo
  DateTime? tiempoInicio;
  final Stopwatch _cronometro = Stopwatch();
  int cantidadAciertos = 0;
  int _edadEstudiante = 12;
  int _cursoEstudiante = 1;

  // -- ESTADO PARA COMPLETAR (Huecos) --
  ProblemaHueco? problemaHueco;
  final List<String> respuestasUsuario = [];
  int indiceCajaActiva = -1;
  bool tecladoVisible = false;

  // -- ESTADO PARA OPCIÓN MÚLTIPLE --
  ProblemaGenerado? problemaOpcionMultiple;

  // -- ESTADO PARA EMPAREJAR --
  ProblemaEmparejar? problemaEmparejar;
  List<ItemPareja> columnaIzq = [];
  List<ItemPareja> columnaDer = [];
  ItemPareja? seleccionadoIzq;
  ItemPareja? seleccionadoDer;
  int paresEncontrados = 0;

  final AudioPlayer reproductorAudio = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _cargarEjercicios();
  }

  Future<void> _cargarEjercicios() async {
    final perfil = await controladorPerfil.cargarPerfil();
    if (perfil == null) return;

    if (mounted) {
      setState(() {
        _edadEstudiante = perfil.edad;
        _cursoEstudiante = perfil.gradoEscolar;
        
        // Siempre utilizamos el Motor Cognitivo Adaptativo PRO para todas las partidas.
        _studentState = StudentState(
          level: widget.modoRepaso ? widget.numeroLeccion : widget.numeroLeccion, 
          streak: 0, 
          avgTime: 0.0, 
          accuracy: 1.0, 
          recentErrors: const []
        );
        ejercicios = [GeneradorAdaptativo.generateExercise(_studentState!, widget.cursoActual)];

        tiempoInicio = DateTime.now();
        _cronometro.start();
        configurarEjercicioActual();

        // Tutorial calls removed
      });
    }
  }

  OperacionMath _getOpEnum() {
    switch (widget.cursoActual) {
      case 'Resta':          return OperacionMath.resta;
      case 'Multiplicación': return OperacionMath.multiplicacion;
      case 'División':       return OperacionMath.division;
      case 'Fracciones':     return OperacionMath.fraccion;
      default:               return OperacionMath.suma;
    }
  }

  void configurarEjercicioActual() {
    final ejercicio = ejercicios[indiceActual];
    revisado = false;
    correcto = false;
    feedbackIA = null;
    indiceCajaActiva = -1;
    tecladoVisible = false;

    // Reseteamos estados
    problemaHueco = null;
    problemaOpcionMultiple = null;
    problemaEmparejar = null;
    respuestasUsuario.clear();

    final op = _getOpEnum();

    switch (ejercicio.tipo) {
      case TipoEjercicio.emparejar:
        problemaEmparejar = GeneradorMatematico.generarEmparejar(
          operacion: op,
          leccionId: widget.numeroLeccion,
        );
        _iniciarPares();
        break;

      case TipoEjercicio.opcionMultiple:
        problemaOpcionMultiple = GeneradorMatematico.generarProblema(
          operacion: op,
          leccionId: widget.numeroLeccion,
        );
        break;

      case TipoEjercicio.completar:
        problemaHueco = GeneradorMatematico.generarProblemaHueco(
          operacion: op,
          leccionId: widget.numeroLeccion,
        );
        respuestasUsuario.addAll(List.filled(problemaHueco!.respuestaCorrecta.length, ''));
        break;
    }
  }

  // ── LÓGICA DE EMPAREJAR ────────────────────────────────────
  void _iniciarPares() {
    paresEncontrados = 0;
    columnaIzq.clear();
    columnaDer.clear();
    seleccionadoIzq = null;
    seleccionadoDer = null;

    final pb = problemaEmparejar!;
    for (int i = 0; i < pb.expresiones.length; i++) {
        columnaIzq.add(ItemPareja(id: i, texto: pb.expresiones[i], esPregunta: true));
        columnaDer.add(ItemPareja(id: i, texto: pb.resultados[i], esPregunta: false));
    }
    columnaIzq.shuffle();
    columnaDer.shuffle();
  }

  void _seleccionarPar(ItemPareja item) {
    if (item.encontrado || revisado) return;

    setState(() {
      if (item.esPregunta) {
        seleccionadoIzq = seleccionadoIzq == item ? null : item;
      } else {
        seleccionadoDer = seleccionadoDer == item ? null : item;
      }

      if (seleccionadoIzq != null && seleccionadoDer != null) {
        _verificarEmparejamiento();
      }
    });
  }

  void _verificarEmparejamiento() {
    final izq = seleccionadoIzq!;
    final der = seleccionadoDer!;

    if (izq.id == der.id) {
      // Correcto
      izq.encontrado = true;
      der.encontrado = true;
      seleccionadoIzq = null;
      seleccionadoDer = null;
      paresEncontrados++;
      reproducirSonido(true);

      if (paresEncontrados >= problemaEmparejar!.expresiones.length) {
        // Todo completado
        setState(() {
          revisado = true;
          correcto = true;
          cantidadAciertos++;
        });
      }
    } else {
      // Incorrecto
      reproducirSonido(false);
      setState(() {
        izq.errorVisual = true;
        der.errorVisual = true;
        seleccionadoIzq = null;
        seleccionadoDer = null;
      });

      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            izq.errorVisual = false;
            der.errorVisual = false;
          });
        }
      });
    }
  }

  // ── LÓGICA DE AUDIO ────────────────────────────────────────
  @override
  void dispose() {
    reproductorAudio.dispose();
    super.dispose();
  }

  Future<void> reproducirSonido(bool exito) async {
    try {
      if (exito) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.mediumImpact();
      }
    } catch (e) {
      debugPrint("Error al reproducir sonido: $e");
    }
  }

  // ── INGRESOS DEL USUARIO (Huecos / Teclado) ────────────────
  void alPresionarNumero(String numero) {
    if (revisado && correcto) return;
    if (revisado) setState(() => revisado = false);

    if (indiceCajaActiva >= 0 && indiceCajaActiva < respuestasUsuario.length) {
      setState(() {
        respuestasUsuario[indiceCajaActiva] = numero;
        if (indiceCajaActiva < respuestasUsuario.length - 1) {
          indiceCajaActiva++;
        } else {
          if (respuestasUsuario.every((s) => s.isNotEmpty)) {
            verificarRespuesta();
          }
        }
      });
    }
  }

  void alPresionarBorrar() {
    if (revisado && correcto) return;
    if (revisado) setState(() => revisado = false);

    setState(() {
      if (indiceCajaActiva >= 0 && indiceCajaActiva < respuestasUsuario.length) {
        if (respuestasUsuario[indiceCajaActiva].isNotEmpty) {
          respuestasUsuario[indiceCajaActiva] = "";
        } else {
          if (indiceCajaActiva > 0) {
            indiceCajaActiva--;
            respuestasUsuario[indiceCajaActiva] = "";
          }
        }
      }
    });
  }

  void ocultarTeclado() {
    setState(() {
      tecladoVisible = false;
      indiceCajaActiva = -1;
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
        feedbackIA = null;
      });
      return;
    }

    final ejercicioActual = ejercicios[indiceActual];

    bool esCorrecto = false;
    String respuestaCorrecta = '';
    String respuestaUsr = '';

    if (ejercicioActual.tipo == TipoEjercicio.emparejar) {
      // Ya se maneja internamente. Si llega aquí y no es correcto, avanzamos revisado.
      esCorrecto = paresEncontrados >= problemaEmparejar!.expresiones.length;
    } else if (ejercicioActual.tipo == TipoEjercicio.completar) {
      respuestaUsr = respuestasUsuario.join().trim();
      respuestaCorrecta = problemaHueco!.respuestaCorrecta.trim();
      esCorrecto = respuestaUsr == respuestaCorrecta;
    } else if (ejercicioActual.tipo == TipoEjercicio.opcionMultiple) {
      // Se maneja al tocar las opciones, pero por si acaso.
      respuestaUsr = respuestasUsuario.join().trim();
      respuestaCorrecta = ejercicioActual.resultado.toString();
      esCorrecto = respuestaUsr == respuestaCorrecta;
    }

    if (!esCorrecto && ejercicioActual.tipo != TipoEjercicio.emparejar) {
      setState(() => analizandoIA = true);
      String op = GeneradorMatematico.simboloOperacion(_getOpEnum());

      ServicioIA.analizarError(
              a: ejercicioActual.a,
              b: ejercicioActual.b,
              resultadoEsperado: int.tryParse(respuestaCorrecta) ?? ejercicioActual.resultado,
              respuestaUsuario: respuestaUsr,
              operacion: op,
              edad: _edadEstudiante)
          .then((analisis) {
        if (mounted) {
          setState(() {
            analizandoIA = false;
            if (analisis != null) {
              String tipoEmoji = "💡";
              if (analisis.tipoError.contains("ATENCION")) {
                tipoEmoji = "👀";
              } else if (analisis.tipoError.contains("PROCEDIMIENTO")) {
                tipoEmoji = "🔄";
              } else if (analisis.tipoError.contains("CALCULO")) {
                tipoEmoji = "🔢";
              } else if (analisis.tipoError.contains("CONFIGURACION")) {
                tipoEmoji = "⚠️";
              }
              feedbackIA = "$tipoEmoji ${analisis.pista}";
              
              // Persistir el error en el historial
              controladorPerfil.registrarError(ErrorMatematico(
                a: ejercicioActual.a,
                b: ejercicioActual.b,
                operacion: op,
                respuestaUsuario: respuestaUsr,
                resultadoEsperado: int.tryParse(respuestaCorrecta) ?? ejercicioActual.resultado,
                tipoError: analisis.tipoError,
                fecha: DateTime.now(),
              ));

              if (_studentState != null) {
                  ErrorType tipoE = ErrorType.calculo;
                  if (analisis.tipoError.contains("PROCEDIMIENTO")) {
                    tipoE = ErrorType.procedimiento;
                  } else if (analisis.tipoError.contains("ATENCION")) tipoE = ErrorType.atencion;
                  
                  _recentErrors.add(tipoE);
                  if (_recentErrors.length > 5) _recentErrors.removeAt(0);
                  
                  _studentState = _studentState!.copyWith(
                      streak: 0,
                      lastError: tipoE,
                      recentErrors: List.from(_recentErrors),
                      accuracy: cantidadAciertos / max(1, indiceActual + 1)
                  );
              }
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
        if (_studentState != null) {
            final double currentTiempo = _cronometro.elapsed.inSeconds.toDouble();
            final double avgT = currentTiempo / max(1, indiceActual + 1);
            _studentState = _studentState!.copyWith(
                streak: _studentState!.streak + 1,
                lastError: null,
                avgTime: avgT,
                accuracy: cantidadAciertos / max(1, indiceActual + 1)
            );
        }
        if (ejercicioActual.tipo != TipoEjercicio.emparejar) reproducirSonido(true);
      } else {
        if (ejercicioActual.tipo != TipoEjercicio.emparejar) reproducirSonido(false);
      }
    });

    // Si es opción múltiple y es correcto, pasamos automáticamente.
    if (ejercicioActual.tipo == TipoEjercicio.opcionMultiple && esCorrecto) {
        Future.delayed(const Duration(milliseconds: 500), siguienteEjercicio);
    }
  }

  void siguienteEjercicio() {
    int maxEjercicios = widget.esModoExamen ? 15 : 10;
    if (indiceActual < maxEjercicios - 1) {
      setState(() {
        indiceActual++;
        if (_esModeloPRO && ejercicios.length <= indiceActual) {
           ejercicios.add(GeneradorAdaptativo.generateExercise(_studentState!, widget.cursoActual));
        }
        configurarEjercicioActual();
      });
    } else {
      finalizarLeccion();
    }
  }

  void finalizarLeccion() {
    _cronometro.stop();
    final tiempoUsado = _cronometro.elapsed.inSeconds.toDouble();
    int maxEjercicios = widget.esModoExamen ? 15 : 10;
    final tiempoEsperado = maxEjercicios * 5.0;

    int calificacion = MotorCognitivo.calificarSesion(
        aciertos: cantidadAciertos,
        total: maxEjercicios,
        tiempoUsado: tiempoUsado,
        tiempoEsperado: tiempoEsperado);

    final sesion = SesionEstudio(
      fecha: DateTime.now(),
      calificacion: calificacion,
      comentariosIA: "Excelente trabajo",
    );

    final habilidad = Habilidad(
      id: widget.cursoActual.toLowerCase(),
      fuerza: MotorCognitivo.actualizarFuerza(
          0.5, cantidadAciertos > maxEjercicios * 0.7),
      ultimaPractica: DateTime.now(),
    );

    controladorPerfil.actualizarEstadisticas(
      nuevasHabilidades: [habilidad],
      nuevaSesion: sesion,
    );

    if (!mounted) return;

    _mostrarDialogoResultado(
        cantidadAciertos >= maxEjercicios * 0.7,
        calificacion.toDouble(),
        cantidadAciertos / maxEjercicios,
        1.0, 1.0, 1.0, _edadEstudiante, _cursoEstudiante, tiempoUsado, tiempoEsperado);
  }

  void _mostrarDialogoResultado(
      bool aprobado, double puntajeFinal, double precision, double velocidad,
      double ajusteEdad, double ajusteCurso, int edad, int curso,
      double tiempoUsado, double tiempoMaximo) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: widget.modoOscuro ? const Color(0xFF333333) : Colors.white,
        title: Text(
          aprobado ? "¡APROBADO!" : "NO APROBADO",
          style: TextStyle(
            fontFamily: TipografiaApp.fuentePrincipal,
            color: widget.modoOscuro ? Colors.white : const Color(0xFF4B4B4B),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(puntajeFinal.toStringAsFixed(1),
                  style: TextStyle(
                      fontFamily: TipografiaApp.fuentePrincipal,
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: aprobado ? ColoresApp.verdeExito : ColoresApp.rojoSuave)),
            ),
            const Center(
                child: Text("PUNTAJE FINAL", style: TextStyle(fontSize: 12, color: Colors.grey))),
            const Divider(),
            _construirFilaEstadistica("Precisión (P)", "${(precision * 100).toStringAsFixed(0)}%"),
            _construirFilaEstadistica("Velocidad (V)", "${(velocidad * 100).toStringAsFixed(0)}%"),
            const SizedBox(height: 10),
            Text(
                "Tiempo: ${tiempoUsado.toStringAsFixed(0)}s / Max: ${tiempoMaximo.toStringAsFixed(0)}s",
                style: TextStyle(fontSize: 12, color: widget.modoOscuro ? Colors.white54 : Colors.grey[700])),
            if (!aprobado)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text("Necesitas 70.0 para aprobar.",
                    style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
              ),
          ],
        ),
        actions: [
          Boton3D(
            texto: "CONTINUAR",
            alPresionar: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context, aprobado);
            },
          )
        ],
      ),
    );
  }

  Widget _construirFilaEstadistica(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(etiqueta, style: TextStyle(color: widget.modoOscuro ? Colors.white70 : Colors.black87)),
          Text(valor, style: TextStyle(fontWeight: FontWeight.bold, color: widget.modoOscuro ? Colors.white : Colors.black)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (ejercicios.isEmpty) return const Scaffold();

    final colorFondo = ColoresApp.fondo(context);
    final colorTarjeta = ColoresApp.tarjeta(context);
    final colorTexto = ColoresApp.texto(context);
    final colorSubtexto = ColoresApp.textoSecundario(context);

    final ejercicio = ejercicios[indiceActual];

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
              '${indiceActual + 1} / ${widget.esModoExamen ? 15 : 10}',
              style: TextStyle(
                fontFamily: TipografiaApp.fuentePrincipal,
                color: colorSubtexto,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.timer_outlined, size: 16, color: colorSubtexto),
                const SizedBox(width: 4),
                StreamBuilder<int>(
                    stream: Stream.periodic(const Duration(seconds: 1), (i) => i),
                    builder: (context, snapshot) {
                      final elapsed = _cronometro.elapsed;
                      final formatted = '${elapsed.inMinutes}:${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}';
                      return Text(formatted,
                          style: TextStyle(
                              fontFamily: TipografiaApp.fuentePrincipal,
                              color: colorSubtexto,
                              fontWeight: FontWeight.bold));
                    }),
              ],
            ),
          ),
        ),
      ),
      body: Container(
        color: colorFondo,
        child: Stack(
          children: [
            // 1. CONTENIDO PRINCIPAL
            GestureDetector(
              onTap: ocultarTeclado,
              child: Column(
                children: [
                  const SizedBox(height: 100), // App bar height
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(bottom: tecladoVisible ? 300 : 120),
                      child: Center(
                        child: AnimatedScale(
                          scale: tecladoVisible ? 0.7 : 1.0,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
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
                                    ejercicio.tipo == TipoEjercicio.emparejar
                                        ? "Empareja las columnas"
                                        : "Resuelve",
                                    style: TextStyle(
                                      color: colorSubtexto,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                
                                // RENDERIZADO SEGÚN TIPO
                                if (ejercicio.tipo == TipoEjercicio.emparejar)
                                  _construirPantallaEmparejar(colorTexto)
                                else
                                  _construirColumnaMatematica(colorTexto),

                                const SizedBox(height: 20),

                                // FEEDBACK IA (solo si no es emparejar)
                                if (ejercicio.tipo != TipoEjercicio.emparejar)
                                  if (analizandoIA)
                                    Container(
                                      margin: const EdgeInsets.only(top: 10),
                                      padding: const EdgeInsets.all(12),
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
                                          Text("Analizando tu respuesta...", style: TextStyle(color: colorTexto, fontStyle: FontStyle.italic, fontSize: 14)),
                                        ],
                                      ),
                                    )
                                  else if (feedbackIA != null)
                                    Container(
                                      margin: const EdgeInsets.only(top: 10),
                                      padding: const EdgeInsets.all(12),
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
                                            child: Text(feedbackIA!, style: TextStyle(color: colorTexto, fontWeight: FontWeight.bold, fontSize: 14)),
                                          ),
                                        ],
                                      ),
                                    ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. BARRA DE BOTONES INFERIOR
            AnimatedPositioned(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
              left: 0,
              right: 0,
              bottom: tecladoVisible ? 300 : 0,
              height: 100,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                decoration: BoxDecoration(
                  color: widget.modoOscuro ? const Color(0xFF202020) : const Color(0xFFFBF7F2),
                ),
                child: Row(
                  children: [
                    if (!revisado && ejercicio.tipo != TipoEjercicio.emparejar && ejercicio.tipo != TipoEjercicio.opcionMultiple)
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                revisado = true;
                                correcto = false;
                                respuestasUsuario.clear();
                                final target = problemaHueco!.respuestaCorrecta;
                                for (int i = 0; i < target.length; i++) {
                                  respuestasUsuario.add(target[i]);
                                }
                                tecladoVisible = false;
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: widget.modoOscuro ? Colors.grey : Colors.grey.shade400, width: 2),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              padding: const EdgeInsets.symmetric(vertical: 15),
                            ),
                            child: Text(
                              "NO SÉ",
                              style: TextStyle(color: widget.modoOscuro ? Colors.grey : Colors.grey.shade600, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                        ),
                      ),

                    if (revisado || (ejercicio.tipo != TipoEjercicio.opcionMultiple && ejercicio.tipo != TipoEjercicio.emparejar))
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: (ejercicio.tipo == TipoEjercicio.emparejar && !revisado) ? null : verificarRespuesta,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: revisado
                              ? (correcto ? const Color(0xFF58CC02) : const Color(0xFFFF4B4B))
                              : const Color(0xFF58CC02),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        child: Text(
                          revisado ? "SIGUIENTE" : "COMPROBAR",
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 3. TECLADO DESLIZANTE
            AnimatedPositioned(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
              left: 0,
              right: 0,
              bottom: tecladoVisible ? 0 : -350,
              height: 300,
              child: Container(
                decoration: BoxDecoration(
                  color: widget.modoOscuro ? const Color(0xFF2C2C2C) : const Color(0xFFE5E5E5),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Expanded(
                      child: construirTecladoNumerico(colorTexto, colorTarjeta),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── RENDER COMPONENTE: EMPAREJAR ───────────────────────────
  Widget _construirPantallaEmparejar(Color colorTexto) {
    if (problemaEmparejar == null) return const SizedBox();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: columnaIzq.map((e) => _itemParejaWidget(e, true)).toList(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            children: columnaDer.map((e) => _itemParejaWidget(e, false)).toList(),
          ),
        ),
      ],
    );
  }

  Widget _itemParejaWidget(ItemPareja item, bool esIzq) {
    bool seleccionado = esIzq ? (seleccionadoIzq == item) : (seleccionadoDer == item);
    Color colorFondo = widget.modoOscuro ? const Color(0xFF444444) : Colors.white;
    Color colorBorde = Colors.transparent;

    if (item.encontrado) {
      colorFondo = ColoresApp.verdeExito.withAlpha(51);
      colorBorde = ColoresApp.verdeExito;
    } else if (item.errorVisual) {
      colorFondo = ColoresApp.rojoSuave.withAlpha(51);
      colorBorde = ColoresApp.rojoSuave;
    } else if (seleccionado) {
      colorBorde = ColoresApp.azulPrimario;
      colorFondo = ColoresApp.azulPrimario.withAlpha(25);
    }

    return GestureDetector(
      onTap: () => _seleccionarPar(item),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: colorFondo,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colorBorde, width: 2),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
        ),
        child: Center(
          child: Text(
            item.texto,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: widget.modoOscuro ? Colors.white : Colors.black87,
              fontFamily: TipografiaApp.fuentePrincipal,
            ),
          ),
        ),
      ),
    );
  }

  // ── RENDER COMPONENTE: COMPLETAR / OPCION MULTIPLE ─────────
  Widget _construirColumnaMatematica(Color colorTexto) {
    if (problemaHueco == null && problemaOpcionMultiple == null) return const SizedBox();

    final pbH = problemaHueco;
    final pbOM = problemaOpcionMultiple;

    final operacion = pbH?.operacion ?? pbOM!.operacion;
    final ejercicio = pbH?.ejercicio ?? pbOM!.ejercicio;
    final simboloOperacion = GeneradorMatematico.simboloOperacion(operacion);

    bool esHuecoA = false;
    bool esHuecoB = false;
    bool esHuecoRes = false;

    if (pbH != null) {
      esHuecoA = pbH.incognita == TipoIncognita.a;
      esHuecoB = pbH.incognita == TipoIncognita.b;
      esHuecoRes = pbH.incognita == TipoIncognita.resultado;
    } else if (pbOM != null) {
       // Para Opción Múltiple siempre escondemos el resultado
       esHuecoRes = true;
    }

    bool esDivision = widget.cursoActual == 'División';
    bool esCompleja = esDivision && (ejercicio.a % ejercicio.b != 0) && pbH != null;

    return Column(
      children: [
        if (esCompleja)
          _construirGalera(
            ejercicio, 
            esHuecoA: esHuecoA, 
            esHuecoB: esHuecoB, 
            esHuecoRes: esHuecoRes, 
            colorTexto: colorTexto
          )
        else Row(
           mainAxisAlignment: MainAxisAlignment.center,
           crossAxisAlignment: CrossAxisAlignment.start,
           children: [
             // Columna Operador (Izquierda)
             Column(
               mainAxisAlignment: MainAxisAlignment.start,
               crossAxisAlignment: CrossAxisAlignment.end,
               children: [
                 const SizedBox(height: 55),
                 Text(
                   simboloOperacion,
                   style: TextStyle(fontFamily: TipografiaApp.fuentePrincipal, fontSize: 40, fontWeight: FontWeight.bold, color: colorTexto),
                 ),
                 const SizedBox(height: 12),
                 Text(
                   "=",
                   style: TextStyle(fontFamily: TipografiaApp.fuentePrincipal, fontSize: 40, fontWeight: FontWeight.bold, color: colorTexto),
                 ),
               ],
             ),
             
             const SizedBox(width: 16),
             
             // Columna Números (Derecha)
             Column(
               crossAxisAlignment: CrossAxisAlignment.end,
               children: [
                 _parteTextoOHueco(esHuecoA, ejercicio.a.toString(), colorTexto),
                 _parteTextoOHueco(esHuecoB, ejercicio.b.toString(), colorTexto),
                 Container(
                   margin: const EdgeInsets.symmetric(vertical: 4),
                   height: 4,
                   width: 140,
                   color: widget.modoOscuro ? Colors.grey : const Color(0xFFE5E5E5),
                 ),
                 _parteTextoOHueco(esHuecoRes, ejercicio.resultado.toString(), colorTexto),
               ],
             ),
           ],
        ),
        
        const SizedBox(height: 30),

        if (pbOM != null)
           Column(
             children: pbOM.opciones.map((opc) {
               bool esCorrecta = opc.toString() == pbOM.ejercicio.resultado.toString();
               bool seleccionada = respuestasUsuario.join().trim() == opc.toString();
               
               Color bgNormal = widget.modoOscuro ? const Color(0xFF444444) : Colors.white;
               Color bgActivo = bgNormal;
               Color colorBorde = widget.modoOscuro ? Colors.grey : Colors.grey.shade300;
               Color textoColor = colorTexto;

               if (revisado) {
                 if (esCorrecta) {
                    bgActivo = ColoresApp.verdeExito;
                    colorBorde = ColoresApp.verdeExito;
                    textoColor = Colors.white;
                 } else if (seleccionada) {
                    bgActivo = ColoresApp.rojoSuave;
                    colorBorde = ColoresApp.rojoSuave;
                    textoColor = Colors.white;
                 }
               } else if (seleccionada) {
                  colorBorde = ColoresApp.azulPrimario;
               }

               return Padding(
                 padding: const EdgeInsets.only(bottom: 12),
                 child: ElevatedButton(
                   onPressed: revisado ? null : () {
                     setState(() {
                       respuestasUsuario.clear();
                       respuestasUsuario.addAll(opc.toString().split(''));
                       verificarRespuesta();
                     });
                   },
                   style: ElevatedButton.styleFrom(
                     minimumSize: const Size(double.infinity, 60),
                     backgroundColor: bgActivo,
                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                     side: BorderSide(color: colorBorde, width: 2),
                     elevation: 0
                   ),
                   child: Text(opc.toString(), style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textoColor)),
                 ),
               );
             }).toList()
           )
      ],
    );
  }

  Widget _parteTextoOHueco(bool esHueco, String valorReal, Color colorTexto) {
    const double alturaFila = 55.0;

    if (!esHueco) {
      return SizedBox(
        height: alturaFila,
        child: Text(valorReal, style: TextStyle(fontFamily: TipografiaApp.fuentePrincipal, fontSize: 48, fontWeight: FontWeight.bold, color: colorTexto, height: 1.0)),
      );
    }

    return SizedBox(
      height: alturaFila + 10,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(respuestasUsuario.length, (indice) {
          final activo = indice == indiceCajaActiva;
          final val = respuestasUsuario[indice];
          return Padding(
            padding: const EdgeInsets.only(left: 6),
            child: GestureDetector(
              onTap: () => setState(() { indiceCajaActiva = indice; tecladoVisible = true; }),
              child: Container(
                width: 45, height: 55,
                decoration: BoxDecoration(
                  color: widget.modoOscuro ? const Color(0xFF444444) : const Color(0xFFF9F6F0),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: activo ? ColoresApp.verdeExito : Colors.transparent, width: 2),
                ),
                child: Center(
                  child: Text(val.isEmpty ? "?" : val, style: TextStyle(fontFamily: TipografiaApp.fuentePrincipal, fontSize: 28, fontWeight: FontWeight.bold, color: val.isEmpty ? Colors.grey : colorTexto)),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _construirGalera(EjercicioModelo ejercicio, {required bool esHuecoA, required bool esHuecoB, required bool esHuecoRes, required Color colorTexto}) {
      const colorDividendo = Color(0xFF2D81B8);
      const colorDivisor = Color(0xFFF0AB3D);
      const colorResiduo = Color(0xFFEF5350);
      const colorCociente = Color(0xFF2E7D32);

      int residuo = ejercicio.a % ejercicio.b;

      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // COLUMNA IZQUIERDA (Dividendo y Residuo)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
               _parteTextoOHueco(esHuecoA, ejercicio.a.toString(), colorDividendo),
               const SizedBox(height: 10),
               Text(
                 residuo.toString(),
                 style: const TextStyle(fontFamily: TipografiaApp.fuentePrincipal, fontSize: 48, fontWeight: FontWeight.bold, color: colorResiduo),
               ),
            ],
          ),
          
          // SEPARADOR VERTICAL
          Container(
             margin: const EdgeInsets.symmetric(horizontal: 10),
             width: 3,
             height: 120,
             color: widget.modoOscuro ? Colors.white70 : Colors.black87,
          ),
          
          // COLUMNA DERECHA (Divisor y Cociente)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               _parteTextoOHueco(esHuecoB, ejercicio.b.toString(), colorDivisor),
               Container(
                 width: 100,
                 height: 3,
                 color: widget.modoOscuro ? Colors.white70 : Colors.black87,
                 margin: const EdgeInsets.symmetric(vertical: 5),
               ),
               _parteTextoOHueco(esHuecoRes, ejercicio.resultado.toString(), colorCociente),
            ],
          ),
        ],
      );
  }

  Widget construirTecladoNumerico(Color colorTexto, Color colorFondo) {
    final fondoTecla = widget.modoOscuro ? const Color(0xFF444444) : Colors.white;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 20),
      child: Column(
        children: [
          Expanded(child: Row(children: [construirTecla("1", colorTexto, fondoTecla), construirTecla("2", colorTexto, fondoTecla), construirTecla("3", colorTexto, fondoTecla)])),
          Expanded(child: Row(children: [construirTecla("4", colorTexto, fondoTecla), construirTecla("5", colorTexto, fondoTecla), construirTecla("6", colorTexto, fondoTecla)])),
          Expanded(child: Row(children: [construirTecla("7", colorTexto, fondoTecla), construirTecla("8", colorTexto, fondoTecla), construirTecla("9", colorTexto, fondoTecla)])),
          Expanded(child: Row(children: [
            const Expanded(child: SizedBox()),
            construirTecla("0", colorTexto, fondoTecla),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: alPresionarBorrar,
                    borderRadius: BorderRadius.circular(8),
                    child: Center(child: Icon(Icons.backspace_outlined, color: colorTexto, size: 28)),
                  ),
                ),
              ),
            ),
          ])),
        ],
      ),
    );
  }

  Widget construirTecla(String etiqueta, Color colorTexto, Color colorFondo) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Container(
          decoration: BoxDecoration(
            color: colorFondo,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [BoxShadow(color: Colors.black12, offset: Offset(0, 2), blurRadius: 0)],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => alPresionarNumero(etiqueta),
              borderRadius: BorderRadius.circular(12),
              child: Center(child: Text(etiqueta, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: colorTexto))),
            ),
          ),
        ),
      ),
    );
  }
}

class ItemPareja {
  final int id;
  final String texto;
  final bool esPregunta;
  bool encontrado;
  bool errorVisual;

  ItemPareja({
    required this.id,
    required this.texto,
    required this.esPregunta,
    this.encontrado = false,
    this.errorVisual = false,
  });
}



