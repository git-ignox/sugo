import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';

import '../datos_ejercicios.dart';
import '../perfil_usuario.dart';
import '../tema_app.dart';
import '../widgets/componentes_ui.dart'; // Asegura Boton3D

import '../servicios/servicio_ia.dart';

import '../servicios/motor_cognitivo.dart';
import '../servicios/generador_ejercicios.dart';
import '../modelos/habilidad.dart';
import '../modelos/sesion_estudio.dart';

enum ParteFaltante { A, B, RESULTADO }

class PantallaLeccion extends StatefulWidget {
  final int numeroLeccion;
  final bool modoOscuro;
  final bool esModoExamen;
  final String cursoActual; 

  const PantallaLeccion({
    super.key,
    required this.numeroLeccion,
    this.modoOscuro = false,
    this.esModoExamen = false,
    this.cursoActual = 'Suma', // Default
  });

  @override
  State<PantallaLeccion> createState() => _PantallaLeccionState();
}

class _PantallaLeccionState extends State<PantallaLeccion> with TickerProviderStateMixin {
  late List<EjercicioModelo> ejercicios = [];
  int indiceActual = 0;
  
  ParteFaltante parteFaltante = ParteFaltante.RESULTADO;
  final List<String> respuestasUsuario = []; 
  int indiceCajaActiva = -1;
  bool tecladoVisible = false;
  
  bool revisado = false;
  bool correcto = false;
  String? feedbackIA; // Pista de la IA
  bool analizandoIA = false; // Indicador de análisis en curso

  // Puntuación y Tiempo
  DateTime? tiempoInicio;
  final Stopwatch _cronometro = Stopwatch(); // Nuevo Cronómetro (UX 5)
  int cantidadAciertos = 0;

  List<int> opcionesMultiples = []; 
  bool get esOpcionMultipleActiva => opcionesMultiples.isNotEmpty;
  
  final AudioPlayer reproductorAudio = AudioPlayer();
  
  @override
  void initState() {
    super.initState();
    _cargarEjercicios();
  }

  Future<void> _cargarEjercicios() async {
    final perfil = await ServicioPerfilUsuario.cargarPerfil();
    if (perfil == null) return;

    if (mounted) {
      setState(() {
        ejercicios = GeneradorEjercicios.obtenerEjerciciosParaLeccion(
          numeroLeccion: widget.numeroLeccion,
          curso: widget.cursoActual,
          perfil: perfil,
          cantidad: widget.esModoExamen ? 15 : 10,
        );
        
        tiempoInicio = DateTime.now();
        _cronometro.start();
        configurarEjercicioActual();
      });
    }
  }

  void configurarEjercicioActual() {
    final ejercicio = ejercicios[indiceActual];
    
    // Randomize Missing Part
    final r = Random().nextInt(3); 
    if (r == 0) parteFaltante = ParteFaltante.A;
    else if (r == 1) parteFaltante = ParteFaltante.B;
    else parteFaltante = ParteFaltante.RESULTADO;

    // Determine target string for inputs
    String textoObjetivo;
    if (parteFaltante == ParteFaltante.A) {
      textoObjetivo = ejercicio.a.toString();
    } else if (parteFaltante == ParteFaltante.B) {
      textoObjetivo = ejercicio.b.toString();
    } else {
      textoObjetivo = ejercicio.resultado.toString();
    }
    
    respuestasUsuario.clear();
    for (int i = 0; i < textoObjetivo.length; i++) {
      respuestasUsuario.add('');
    }
    revisado = false;
    correcto = false;
    feedbackIA = null; // Limpiar feedback previo
    indiceCajaActiva = -1;
    tecladoVisible = false;

    // Multiple Choice
    if (ejercicio.esOpcionMultiple && parteFaltante == ParteFaltante.RESULTADO) {
      opcionesMultiples = generarOpcionesMultiples(ejercicio.resultado);
    } else {
      opcionesMultiples = [];
    }
  }

  List<int> generarOpcionesMultiples(int respuestaCorrecta) {
    final aleatorio = Random();
    final opciones = <int>[respuestaCorrecta];
    
    while (opciones.length < 3) {
      int respuestaIncorrecta;
      final variacion = aleatorio.nextInt(3);
      
      if (variacion == 0) {
        respuestaIncorrecta = respuestaCorrecta + (aleatorio.nextBool() ? 1 : -1);
      } else if (variacion == 1) {
        respuestaIncorrecta = respuestaCorrecta + (aleatorio.nextBool() ? 10 : -10);
      } else {
        final digitos = respuestaCorrecta.toString();
        if (digitos.length > 1 && aleatorio.nextBool()) {
          final cars = digitos.split('');
          final temp = cars[0];
          cars[0] = cars[cars.length - 1];
          cars[cars.length - 1] = temp;
          respuestaIncorrecta = int.tryParse(cars.join()) ?? respuestaCorrecta + 5;
        } else {
          respuestaIncorrecta = respuestaCorrecta + aleatorio.nextInt(10) - 5;
        }
      }
      
      if (respuestaIncorrecta > 0 && !opciones.contains(respuestaIncorrecta)) {
        opciones.add(respuestaIncorrecta);
      }
    }
    opciones.shuffle(aleatorio);
    return opciones;
  }  
  
  @override
  void dispose() {
    reproductorAudio.dispose();
    super.dispose();
  }

  Future<void> reproducirSonido(bool exito) async {
    try {
      if (exito) {
        HapticFeedback.heavyImpact(); 
        // await reproductorAudio.play(AssetSource('sonidos/correcto.mp3'));
        debugPrint("Sonido correcto desactivado por falta de asset");
      } else {
        HapticFeedback.mediumImpact();
        // await reproductorAudio.play(AssetSource('sonidos/incorrecto.mp3'));
        debugPrint("Sonido incorrecto desactivado por falta de asset");
      }
    } catch (e) {
      debugPrint("Error al reproducir sonido: $e");
    }
  }

  void alPresionarNumero(String numero) {
    if (revisado && correcto) return; 

    if (revisado) {
      setState(() => revisado = false);
    } 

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
    
    if (revisado) {
      setState(() => revisado = false);
    }
    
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
         feedbackIA = null; // Limpiar feedback
      });
      return;
    }

    String respuesta = respuestasUsuario.join();
    final ejercicio = ejercicios[indiceActual];
    
    String respuestaCorrecta;
    if (parteFaltante == ParteFaltante.A) {
      respuestaCorrecta = ejercicio.a.toString();
    } else if (parteFaltante == ParteFaltante.B) {
      respuestaCorrecta = ejercicio.b.toString();
    } else {
      respuestaCorrecta = ejercicio.resultado.toString();
    }

    bool esCorrecto = transcribirRespuesta(respuesta) == transcribirRespuesta(respuestaCorrecta);

    // ACTIALIZACION DE HABILIDAD (Cognitive Engine)
    // Asumimos ID de habilidad basado en operación.
    String idHabilidad = widget.cursoActual.toLowerCase(); 
    // En una app real, el ejercicio tendría ID específico.

    if (!esCorrecto) {
       // LLAMADA A SERVICIO IA (Calidad)
       // Solo llamamos si el usuario tiene API Key configurada (silent check inside service)
       // Mostramos indicador de "Analizando..." si se desea, o asíncrono.
       
       // Determinamos operación string
       String op = "+";
       if (widget.cursoActual == 'Resta') op = "-";
       else if (widget.cursoActual == 'Multiplicación') op = "x";
       else if (widget.cursoActual == 'División') op = "/";

       // Mostrar indicador de carga
       setState(() {
         analizandoIA = true;
       });

       print('📞 Llamando a IA: a=${ejercicio.a} b=${ejercicio.b} op=$op respuesta=$respuesta'); // DEBUG

       ServicioIA.analizarError(
         a: ejercicio.a,
         b: ejercicio.b,
         resultadoEsperado: ejercicio.resultado,
         respuestaUsuario: respuesta,
         operacion: op
       ).then((analisis) {
          print('📥 RESPUESTA IA RECIBIDA: $analisis'); // DEBUG
          if (mounted) {
            setState(() {
              analizandoIA = false;
              if (analisis != null) {
                print('✅ Mostrando feedback'); // DEBUG
                // Formatear el feedback de forma más amigable
                String tipoEmoji = "💡";
                if (analisis.tipoError.contains("ATENCION")) {
                  tipoEmoji = "👀";
                } else if (analisis.tipoError.contains("PROCEDIMIENTO")) {
                  tipoEmoji = "🔄";
                } else if (analisis.tipoError.contains("CALCULO")) {
                  tipoEmoji = "🔢";
                } else if (analisis.tipoError.contains("CONFIGURACION")) {
                  tipoEmoji = "⚠️"; // Alerta visual de error de API
                }
                feedbackIA = "$tipoEmoji ${analisis.pista}";
                print('💬 feedbackIA = $feedbackIA'); // DEBUG
              } else {
                print('⚠️ analisis es null, no hay feedback'); // DEBUG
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
  }

  // Normaliza respuesta (trim)
  String transcribirRespuesta(String raw) {
    return raw.trim();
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
    
    // GUARDAR SESION (Personalización 3)
    // Calculamos calificación 1-10
    // Tiempo esperado aproximado: 5 seg por ejercicio
    final tiempoEsperado = ejercicios.length * 5.0; 
    
    int calificacion = MotorCognitivo.calificarSesion(
      aciertos: cantidadAciertos,
      total: ejercicios.length,
      tiempoUsado: tiempoUsado,
      tiempoEsperado: tiempoEsperado
    );
    
    // Guardar en Perfil
    final sesion = SesionEstudio(
      fecha: DateTime.now(),
      calificacion: calificacion,
      comentariosIA: "Excelente trabajo", // TODO: Generar resumen real
    );
    
    // Actualizar Skill si es necesario
    final habilidad = Habilidad(
      id: widget.cursoActual.toLowerCase(),
      fuerza: MotorCognitivo.actualizarFuerza(0.5, cantidadAciertos > ejercicios.length * 0.7), // Simplificado
      ultimaPractica: DateTime.now(),
    );
    
    ServicioPerfilUsuario.actualizarEstadisticas(
      nuevasHabilidades: [habilidad],
      nuevaSesion: sesion,
    );

    int edad = 12; 
    int curso = 1; 
    
    ServicioPerfilUsuario.cargarPerfil().then((perfil) {
      if (perfil != null) {
        edad = perfil.edad;
        curso = perfil.gradoEscolar;
      }
      
      // Mostrar Dialogo Simplificado con nueva info
      if (!mounted) return;
      
      _mostrarDialogoResultado(
        cantidadAciertos >= ejercicios.length * 0.7,
        calificacion.toDouble(), // Usamos la calif 1-10 como puntaje mostrado
        cantidadAciertos / ejercicios.length,
        1.0,
        1.0,
        1.0,
        edad,
        curso,
        tiempoUsado,
        tiempoEsperado
      );
    });
  }

  void _mostrarDialogoResultado(bool aprobado, double puntajeFinal, double precision, double velocidad, double ajusteEdad, double ajusteCurso, int edad, int curso, double tiempoUsado, double tiempoMaximo) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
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
                   color: aprobado ? ColoresApp.verdeExito : ColoresApp.rojoSuave
                 )
              ),
            ),
            const Center(child: Text("PUNTAJE FINAL", style: TextStyle(fontSize: 12, color: Colors.grey))),
            const Divider(),
            _construirFilaEstadistica("Precisión (P)", "${(precision * 100).toStringAsFixed(0)}%"),
            _construirFilaEstadistica("Velocidad (V)", "${(velocidad * 100).toStringAsFixed(0)}%"),
            _construirFilaEstadistica("Ajuste Edad (A)", "x${ajusteEdad.toStringAsFixed(2)}"),
            _construirFilaEstadistica("Ajuste Curso (K)", "x${ajusteCurso.toStringAsFixed(2)}"),
            const SizedBox(height: 10),
            Text("Tiempo: ${tiempoUsado.toStringAsFixed(0)}s / Max: ${tiempoMaximo.toStringAsFixed(0)}s", 
              style: TextStyle(fontSize: 12, color: widget.modoOscuro ? Colors.white54 : Colors.grey[700])
            ),
            if (!aprobado)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text("Necesitas 70.0 para aprobar.", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
              ),
          ],
        ),
        actions: [
          Boton3D(
             texto: "CONTINUAR",
             alPresionar: () {
               Navigator.pop(context); 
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

    // Use ColoresApp Colors
    final colorFondo = ColoresApp.fondo(context);
    final colorTarjeta = ColoresApp.tarjeta(context);
    final colorTexto = ColoresApp.texto(context);
    final colorSubtexto = ColoresApp.textoSecundario(context);

    // TODO: Continue implementing the UI from the original main.dart
    // For now, I'm just putting the logic structure.
    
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
            // Progress Text (e.g. 5/10)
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.timer_outlined, size: 16, color: colorSubtexto),
                const SizedBox(width: 4),
                // Simple Timer Display using StreamBuilder to update every second
                StreamBuilder<int>(
                  stream: Stream.periodic(const Duration(seconds: 1), (i) => i),
                  builder: (context, snapshot) {
                    final elapsed = _cronometro.elapsed;
                    final String formatted = '${elapsed.inMinutes}:${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}';
                    return Text(
                       formatted,
                       style: TextStyle(
                         fontFamily: TipografiaApp.fuentePrincipal,
                         color: colorSubtexto, 
                         fontWeight: FontWeight.bold
                       )
                    );
                  }
                ),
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
                const SizedBox(height: 10),
                Expanded(
                  child: SingleChildScrollView( 
                    // Padding dinámico pero más suave
                    padding: EdgeInsets.only(bottom: tecladoVisible ? 300 : 120),
                    child: Center(
                      // ANIMACION DE ESCALA: Se hace pequeño si el teclado sale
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
                                  "Completa el resultado",
                                  style: TextStyle(
                                    color: colorSubtexto,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              construirColumnaMatematica(ejercicios[indiceActual], colorTexto),
                              const SizedBox(height: 20),

                              // FEEDBACK IA
                              if (analizandoIA)
                                Container(
                                  margin: const EdgeInsets.only(top: 10),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: ColoresApp.azulPrimario.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: ColoresApp.azulPrimario),
                                  ),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            ColoresApp.azulPrimario
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        "Analizando tu respuesta...",
                                        style: TextStyle(
                                          color: colorTexto,
                                          fontStyle: FontStyle.italic,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else if (feedbackIA != null)
                                Container(
                                  margin: const EdgeInsets.only(top: 10),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: ColoresApp.amarilloAtencion.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: ColoresApp.amarilloAtencion),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.lightbulb, color: ColoresApp.amarilloAtencion),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          feedbackIA!,
                                          style: TextStyle(
                                            color: colorTexto,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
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
          
          // 2. BARRA DE BOTONES (Se mueve con el teclado)
          AnimatedPositioned(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOutCubic,
            left: 0,
            right: 0,
            bottom: tecladoVisible ? 300 : 0, // 300 es la altura del teclado
            height: 100, // Altura de la barra de botones
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: BoxDecoration(
                color: widget.modoOscuro ? const Color(0xFF202020) : const Color(0xFFFBF7F2), // Fondo igual al scaffold para tapar
              ),
              child: Row(
                children: [
                   // Botón: NO SÉ (Solo visible si no se ha revisado y el teclado está activo, o siempre?)
                   if (!revisado)
                     Expanded(
                       flex: 1,
                       child: Padding(
                         padding: const EdgeInsets.only(right: 10),
                         child: OutlinedButton(
                           onPressed: () {
                             // "No sé" -> Mostrar respuesta correcta y marcar error
                               setState(() {
                                 revisado = true;
                                 correcto = false;
                                 // Rellenar con la respuesta
                                 respuestasUsuario.clear();
                                 String target;
                                 if (parteFaltante == ParteFaltante.A) target = ejercicios[indiceActual].a.toString();
                                 else if (parteFaltante == ParteFaltante.B) target = ejercicios[indiceActual].b.toString();
                                 else target = ejercicios[indiceActual].resultado.toString();
                                 
                                 for(int i=0; i<target.length; i++) {
                                   respuestasUsuario.add(target[i]);
                                 }
                                tecladoVisible = false; // Ocultar teclado
                               });
                           },
                           style: OutlinedButton.styleFrom(
                             side: BorderSide(color: widget.modoOscuro ? Colors.grey : Colors.grey.shade400, width: 2),
                             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                             padding: const EdgeInsets.symmetric(vertical: 15),
                           ),
                           child: Text(
                             "NO SÉ",
                             style: TextStyle(
                               color: widget.modoOscuro ? Colors.grey : Colors.grey.shade600,
                               fontWeight: FontWeight.bold,
                               fontSize: 16,
                             ),
                           ),
                         ),
                       ),
                     ),
                   
                   // Botón: CHECK / CONTINUE
                   Expanded(
                     flex: 2,
                     child: ElevatedButton(
                       onPressed: verificarRespuesta,
                       style: ElevatedButton.styleFrom(
                         backgroundColor: revisado 
                             ? (correcto ? const Color(0xFF58CC02) : const Color(0xFFFF4B4B)) // Verde / Rojo
                             : const Color(0xFF58CC02), // VERDE por defecto (Original palette)
                         shape: RoundedRectangleBorder(
                           borderRadius: BorderRadius.circular(16),
                         ),
                         elevation: 0, // Flat look
                         padding: const EdgeInsets.symmetric(vertical: 15),
                         // Sombra inferior simulada (tipo botón 3D simple)
                         shadowColor: Colors.black.withAlpha(50),
                       ),
                       child: Text(
                         revisado 
                             ? "SIGUIENTE" 
                             : "COMPROBAR",
                         style: const TextStyle(
                           color: Colors.white,
                           fontSize: 18,
                           fontWeight: FontWeight.bold,
                           letterSpacing: 1.0,
                         ),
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
            bottom: tecladoVisible ? 0 : -350, // Oculto abajo
            height: 300, // Altura fija del teclado
            child: Container(
              decoration: BoxDecoration(
                color: widget.modoOscuro ? const Color(0xFF2C2C2C) : const Color(0xFFE5E5E5),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(0)), // Recto porque la barra de botones está encima
                boxShadow: const [
                   // Sombra leve para separar de la barra de botones? 
                   // No es necesaria si la barra de botones tiene fondo.
                   BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, -2)) 
                ],
              ),
              child: Column(
                children: [
                   // Pequeña barra o espacio
                   const SizedBox(height: 10),
                   Expanded(child: esOpcionMultipleActiva 
                     ? construirBotonesOpcionMultiple(colorTexto, colorTarjeta) 
                     : construirTecladoNumerico(colorTexto, colorTarjeta)),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget construirBotonesOpcionMultiple(Color colorTexto, Color colorTarjeta) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: opcionesMultiples.asMap().entries.map((entrada) {
          final indice = entrada.key;
          final opcion = entrada.value;
          
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    final opcionStr = opcion.toString();
                    respuestasUsuario.clear();
                    for (int i = 0; i < opcionStr.length; i++) {
                      respuestasUsuario.add(opcionStr[i]);
                    }
                    verificarRespuesta();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.modoOscuro ? const Color(0xFF444444) : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: widget.modoOscuro ? const Color(0xFF666666) : const Color(0xFFE5E5E5),
                      width: 2,
                    ),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  String.fromCharCode(65 + indice) + '.  ' + opcion.toString(), // A. B. C.
                  style: TextStyle(
                    fontFamily: TipografiaApp.fuentePrincipal,
                    color: colorTexto,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
  
  Widget construirTecladoNumerico(Color colorTexto, Color colorTecla) {
     final fondoTecla = widget.modoOscuro ? const Color(0xFF444444) : Colors.white;
     return Container(
       padding: const EdgeInsets.fromLTRB(10, 0, 10, 20),
       child: Column(
         children: [
           Expanded(
             child: Row(
               children: [
                 construirTecla("1", colorTexto, fondoTecla),
                 construirTecla("2", colorTexto, fondoTecla),
                 construirTecla("3", colorTexto, fondoTecla),
               ],
             ),
           ),
           Expanded(
             child: Row(
               children: [
                 construirTecla("4", colorTexto, fondoTecla),
                 construirTecla("5", colorTexto, fondoTecla),
                 construirTecla("6", colorTexto, fondoTecla),
               ],
             ),
           ),
           Expanded(
             child: Row(
               children: [
                 construirTecla("7", colorTexto, fondoTecla),
                 construirTecla("8", colorTexto, fondoTecla),
                 construirTecla("9", colorTexto, fondoTecla),
               ],
             ),
           ),
           Expanded(
             child: Row(
               children: [
                 Expanded(child: Container()), // Empty
                 construirTecla("0", colorTexto, fondoTecla),
                 Expanded(
                   child: Padding(
                     padding: const EdgeInsets.all(4.0),
                     child: Material(
                       color: Colors.transparent, 
                       child: InkWell(
                         onTap: alPresionarBorrar,
                         borderRadius: BorderRadius.circular(8),
                         child: Center(
                           child: Icon(Icons.backspace_outlined, color: colorTexto, size: 28),
                         ),
                       ),
                     ),
                   ),
                 ),
               ],
             ),
           ),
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
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(05),
                offset: const Offset(0, 2),
                blurRadius: 0,
              )
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => alPresionarNumero(etiqueta),
              borderRadius: BorderRadius.circular(12),
              child: Center(
                child: Text(
                  etiqueta,
                  style: TextStyle(
                    fontFamily: TipografiaApp.fuentePrincipal,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: colorTexto,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget construirColumnaMatematica(EjercicioModelo ejercicio, Color colorTexto) {
    // Detectar si es división compleja (con residuo)
    bool esDivision = widget.cursoActual == 'División';
    bool esCompleja = esDivision && (ejercicio.a % ejercicio.b != 0);

    if (esCompleja) {
      return _construirGalera(ejercicio, colorTexto);
    }

    // Lógica Estándar (Horizontal)
    // Determine Operator
    String op = "+";
    if (widget.cursoActual == 'Resta') {
      op = "−"; 
    } else if (widget.cursoActual == 'Multiplicación') {
      op = "×";
    } else if (esDivision) {
      op = "÷";
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // COlumna de Operador (Izquierda)
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
             // Altura equivalente a la primera fila (part A)
             const SizedBox(height: 55), 
             
             // Operador
             Text(
                op,
                style: TextStyle(
                  fontFamily: TipografiaApp.fuentePrincipal,
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: colorTexto,
                ),
             ),
             
             const SizedBox(height: 12),
             
             // Igual
             Text(
               "=",
                style: TextStyle(
                  fontFamily: TipografiaApp.fuentePrincipal,
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: colorTexto,
                ),
             )
          ],
        ),
        
        const SizedBox(width: 16),
        
        // Columna de Numeros (Derecha - Right Aligned)
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // PART A (Top)
            construirContenidoParte(
              valor: ejercicio.a.toString(), 
              esFaltante: parteFaltante == ParteFaltante.A, 
              colorTexto: colorTexto,
            ),
            
            // PART B (Middle)
            construirContenidoParte(
              valor: ejercicio.b.toString(), 
              esFaltante: parteFaltante == ParteFaltante.B, 
              colorTexto: colorTexto,
            ),
            
            // Divider
            Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              height: 4,
              width: 140, 
              color: widget.modoOscuro ? Colors.grey : const Color(0xFFE5E5E5),
            ),
            
            // RESULT (Bottom)
            construirContenidoParte(
              valor: ejercicio.resultado.toString(), 
              esFaltante: parteFaltante == ParteFaltante.RESULTADO, 
              colorTexto: colorTexto,
            ),
          ],
        ),
      ],
    );
  }

  Widget _construirGalera(EjercicioModelo ejercicio, Color colorTexto) {
      final estiloNumeros = TextStyle(
        fontFamily: TipografiaApp.fuentePrincipal,
        fontSize: 48,
        fontWeight: FontWeight.bold,
      );

      // Colores Específicos (Imagen: Azul, Naranja, Rojo, Verde)
      final colorDividendo = const Color(0xFF2D81B8); // Azul
      final colorDivisor = const Color(0xFFF0AB3D);   // Naranja
      final colorResiduo = const Color(0xFFEF5350);   // Rojo
      final colorCociente = const Color(0xFF2E7D32);  // Verde

      int residuo = ejercicio.a % ejercicio.b;

      // Estructura:
      // Row [ 
      //    Col1 (Right): Dividendo, Residuo
      //    Container (Border Left)
      //    Col2 (Left): Divisor, Divider, Cociente
      // ]

      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // COLUMNA IZQUIERDA (Dividendo y Residuo)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
               // Dividendo (A)
               construirContenidoParte(
                  valor: ejercicio.a.toString(), 
                  esFaltante: parteFaltante == ParteFaltante.A, 
                  colorTexto: colorDividendo,
                  fontSize: 48,
               ),
               const SizedBox(height: 10),
               // Residuo (Estático - calculado)
               Text(
                 residuo.toString(),
                 style: estiloNumeros.copyWith(color: colorResiduo),
               ),
            ],
          ),
          
          // SEPARADOR VERTICAL
          Container(
             margin: const EdgeInsets.symmetric(horizontal: 10),
             width: 3,
             height: 120, // Altura fija aproximada para cubrir las dos filas
             color: widget.modoOscuro ? Colors.white70 : Colors.black87,
          ),
          
          // COLUMNA DERECHA (Divisor y Cociente)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               // Divisor (B)
               construirContenidoParte(
                  valor: ejercicio.b.toString(), 
                  esFaltante: parteFaltante == ParteFaltante.B, 
                  colorTexto: colorDivisor,
                  fontSize: 48,
               ),
               
               // Línea Horizontal
               Container(
                 width: 100, // Ancho suficiente para divisor/cociente
                 height: 3,
                 color: widget.modoOscuro ? Colors.white70 : Colors.black87,
                 margin: const EdgeInsets.symmetric(vertical: 5),
               ),
               
               // Cociente (Resultado)
               construirContenidoParte(
                  valor: ejercicio.resultado.toString(), 
                  esFaltante: parteFaltante == ParteFaltante.RESULTADO, 
                  colorTexto: colorCociente,
                  fontSize: 48,
               ),
            ],
          ),
        ],
      );
  }

  Widget construirContenidoParte({
    required String valor, 
    required bool esFaltante, 
    required Color colorTexto,
    double fontSize = 48.0,
  }) {
    // Height constraint to align with operator column
    const double alturaFila = 55.0; 
    
    if (!esFaltante) {
      return SizedBox(
        height: alturaFila,
        child: Text(
          valor,
          style: TextStyle(
            fontFamily: TipografiaApp.fuentePrincipal,
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: colorTexto,
            height: 1.0, 
          ),
        ),
      );
    } else {
      // Input Boxes
      return SizedBox(
        height: alturaFila + 10, // A bit of extra space for boxes padding
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(respuestasUsuario.length, (indice) {
              final bool activo = indice == indiceCajaActiva;
              final String val = respuestasUsuario[indice];
              return Padding(
                padding: const EdgeInsets.only(left: 6), // Espacio entre cajitas
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      indiceCajaActiva = indice;
                      tecladoVisible = true;
                    });
                  },
                  child: Container(
                    width: 45, 
                    height: 55,
                    decoration: BoxDecoration(
                      color: widget.modoOscuro ? const Color(0xFF444444) : const Color(0xFFF9F6F0),
                      borderRadius: BorderRadius.circular(8),
                      border: activo 
                        ? Border.all(color: ColoresApp.verdeExito, width: 2)
                        : Border.all(color: Colors.transparent, width: 2),
                    ),
                    child: Center(
                      child: Text(
                        val.isEmpty ? "?" : val,
                        style: TextStyle(
                          fontFamily: TipografiaApp.fuentePrincipal,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: val.isEmpty ? Colors.grey : colorTexto,
                        ),
                      ),
                    ),
                  ),
                ),
              );
          }),
        ),
      );
    }
  }
}
