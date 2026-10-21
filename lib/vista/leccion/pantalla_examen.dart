import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter/services.dart';

import '../../modelo/datos/datos_ejercicios.dart';
import '../../modelo/entidades/perfil_usuario.dart';
import '../../controlador/controlador_perfil.dart';
import '../../core/tema_app.dart';
import '../../widgets/componentes_ui.dart';

import '../../servicios/generador_ejercicios.dart';
import '../../modelo/repositorios/impl_firebase/debilidades_firestore.dart';
import '../../servicios/leaderboard_service.dart';

enum ParteFaltante { A, B, RESULTADO }

class PantallaExamenNivel extends StatefulWidget {
  final bool modoOscuro;
  final String curso;
  /// Si no es null, los aciertos sumarán puntos al leaderboard del aula.
  final String? aulaId;

  const PantallaExamenNivel({
    super.key,
    required this.curso,
    this.modoOscuro = false,
    this.aulaId,
  });

  @override
  State<PantallaExamenNivel> createState() => _PantallaExamenNivelState();
}

class _PantallaExamenNivelState extends State<PantallaExamenNivel>
    with TickerProviderStateMixin {
  late List<EjercicioModelo> ejercicios = [];
  int indiceActual = 0;

  ParteFaltante parteFaltante = ParteFaltante.RESULTADO;
  final List<String> respuestasUsuario = [];
  int indiceCajaActiva = -1;
  bool tecladoVisible = false;

  bool revisado = false;
  bool correcto = false;

  // Puntuación y Tiempo
  DateTime? tiempoInicio;
  final Stopwatch _cronometro = Stopwatch();
  int cantidadAciertos = 0;
  int cantidadErrores = 0;

  PerfilUsuario? perfil;

  List<int> opcionesMultiples = [];
  bool get esOpcionMultipleActiva => opcionesMultiples.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _cargarEjercicios();
  }

  Future<void> _cargarEjercicios() async {
    final perfilCargado = await controladorPerfil.cargarPerfil();
    if (mounted) {
      setState(() {
        perfil = perfilCargado;
      });
    }
    
    final ejerciciosCargados = await GeneradorEjercicios.obtenerEjerciciosExamen(widget.curso, cantidad: 15);
    
    if (mounted) {
      setState(() {
        ejercicios = ejerciciosCargados;
        tiempoInicio = DateTime.now();
        _cronometro.start();
        configurarEjercicioActual();
      });
    }
  }

  void configurarEjercicioActual() {
    final ejercicio = ejercicios[indiceActual];

    // Siempre falta el resultado en el examen de nivel para simplificar
    parteFaltante = ParteFaltante.RESULTADO;

    String textoObjetivo = ejercicio.resultado.toString();

    respuestasUsuario.clear();
    for (int i = 0; i < textoObjetivo.length; i++) {
      respuestasUsuario.add('');
    }
    revisado = false;
    correcto = false;
    indiceCajaActiva = -1;
    tecladoVisible = false;

    // Multiple Choice
    if (ejercicio.esOpcionMultiple) {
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
        respuestaIncorrecta =
            respuestaCorrecta + (aleatorio.nextBool() ? 1 : -1);
      } else if (variacion == 1) {
        respuestaIncorrecta =
            respuestaCorrecta + (aleatorio.nextBool() ? 10 : -10);
      } else {
        respuestaIncorrecta = respuestaCorrecta + aleatorio.nextInt(10) - 5;
      }

      if (respuestaIncorrecta > 0 && !opciones.contains(respuestaIncorrecta)) {
        opciones.add(respuestaIncorrecta);
      }
    }
    opciones.shuffle(aleatorio);
    return opciones;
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
      if (indiceCajaActiva >= 0 &&
          indiceCajaActiva < respuestasUsuario.length) {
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
      });
      return;
    }

    String respuesta = respuestasUsuario.join();
    final ejercicio = ejercicios[indiceActual];
    String respuestaCorrecta = ejercicio.resultado.toString();

    bool esCorrecto = transcribirRespuesta(respuesta) ==
        transcribirRespuesta(respuestaCorrecta);

    setState(() {
      revisado = true;
      correcto = esCorrecto;

      if (correcto) {
        cantidadAciertos++;
        HapticFeedback.heavyImpact();
        // Registrar +10 puntos en leaderboard si el alumno está en un aula
        if (widget.aulaId != null) {
          leaderboardService.registrarPuntos(widget.aulaId!, 10);
        }
      } else {
        cantidadErrores++;
        HapticFeedback.mediumImpact();
        // Registrar debilidad en Firestore: id = "<operacion>_<curso>"
        final idDebilidad = '${ejercicio.operacion}_${widget.curso}';
        debilidadesFirestore.registrarError(idDebilidad);
      }
    });
  }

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
      finalizarExamen();
    }
  }

  void finalizarExamen() async {
    _cronometro.stop();
    final tiempoUsado = _cronometro.elapsed.inSeconds.toDouble();

    // 1. Cálculo de Puntuación Directa (R)
    // R = (C x P) - (I x n) (Penalización de 0.25 por error)
    double r = (cantidadAciertos * 1.0) - (cantidadErrores * 0.25);
    if (r < 0) r = 0;

    // 2. Ajuste por Edad (A)
    double edad = (perfil?.edad ?? 10).toDouble();
    if (edad < 5) edad = 5; // Limitar mínimos
    if (edad > 18) edad = 18; // Limitar máximos
    
    // M(A) = 1.5A - 0.05A^2 + 0.0001A^4
    double meanA = (1.5 * edad) - (0.05 * pow(edad, 2)) + (0.0001 * pow(edad, 4));
    
    // SD(A) = 1 + 0.3A - 0.01A^2 + 0.00002A^4
    double sdA = 1 + (0.3 * edad) - (0.01 * pow(edad, 2)) + (0.00002 * pow(edad, 4));

    // 3. Fórmula Integradora (Escala 0-100)
    // Asumimos un S de 15 y un K de 50.
    double s = 15.0;
    double k = 50.0;
    
    double notaFinalDouble = (((r - meanA) / sdA) * s) + k;
    int notaFinal = notaFinalDouble.round().clamp(0, 100);

    // Si el usuario es muy certero, recompensar el techo para asegurar un 100% si lo merece
    if (cantidadErrores == 0 && cantidadAciertos == ejercicios.length) {
      notaFinal = max(notaFinal, 100);
    } else if (notaFinal > 100) {
      notaFinal = 100;
    }

    // 4. Rellenar progreso por porcentaje
    // Asumimos 500 lecciones totales en el mapa de Sugo
    int totalLecciones = 500;
    int nuevoNivelMaximo = (totalLecciones * (notaFinal / 100)).round().clamp(1, totalLecciones);

    await controladorPerfil.marcarExamenNivelCompletado(nuevoNivelMaximo, curso: widget.curso);

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor:
            widget.modoOscuro ? const Color(0xFF333333) : Colors.white,
        title: Text(
          "¡EXAMEN FINALIZADO!",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: TipografiaApp.fuentePrincipal,
            color: widget.modoOscuro ? Colors.white : const Color(0xFF4B4B4B),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text("Tu nota final (0-100):"),
            const SizedBox(height: 10),
            Text(
              "$notaFinal",
              style: const TextStyle(
                  fontFamily: TipografiaApp.fuentePrincipal,
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: ColoresApp.moradoAcento),
            ),
            const SizedBox(height: 10),
            Text(
              "Aciertos: $cantidadAciertos  |  Errores: $cantidadErrores",
              style: TextStyle(
                  color: widget.modoOscuro ? Colors.white70 : Colors.black87),
            ),
            Text(
              "Nivel Desbloqueado: $nuevoNivelMaximo",
              style: TextStyle(
                  color: widget.modoOscuro ? Colors.white70 : Colors.black87),
            ),
          ],
        ),
        actions: [
          Boton3D(
            texto: "CONTINUAR",
            alPresionar: () {
              Navigator.pop(dialogContext); // Cierra dialog
              Navigator.pop(context, true); // Retorna a pantalla inicio indicando fin
            },
          )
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
              "Examen de Nivel - ${widget.curso}",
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
                    stream:
                        Stream.periodic(const Duration(seconds: 1), (i) => i),
                    builder: (context, snapshot) {
                      final elapsed = _cronometro.elapsed;
                      final String formatted =
                          '${elapsed.inMinutes}:${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}';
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
            GestureDetector(
              onTap: ocultarTeclado,
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Expanded(
                    child: SingleChildScrollView(
                      padding:
                          EdgeInsets.only(bottom: tecladoVisible ? 300 : 120),
                      child: Center(
                        child: AnimatedScale(
                          scale: tecladoVisible ? 0.7 : 1.0,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          child: Container(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 20),
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: colorTarjeta,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withAlpha(widget.modoOscuro ? 50 : 10),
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
                                    "Resuelve:",
                                    style: TextStyle(
                                      color: colorSubtexto,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                construirColumnaMatematica(
                                    ejercicios[indiceActual], colorTexto),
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
            AnimatedPositioned(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
              left: 0,
              right: 0,
              bottom: tecladoVisible ? 300 : 0,
              height: 100,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                decoration: BoxDecoration(
                  color: widget.modoOscuro
                      ? const Color(0xFF202020)
                      : const Color(0xFFFBF7F2),
                ),
                child: Row(
                  children: [
                    if (!revisado)
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                revisado = true;
                                correcto = false;
                                String target =
                                    ejercicios[indiceActual].resultado.toString();

                                respuestasUsuario.clear();
                                for (int i = 0; i < target.length; i++) {
                                  respuestasUsuario.add(target[i]);
                                }
                                tecladoVisible = false;
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                  color: widget.modoOscuro
                                      ? Colors.grey
                                      : Colors.grey.shade400,
                                  width: 2),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                              padding: const EdgeInsets.symmetric(vertical: 15),
                            ),
                            child: Text(
                              "NO SÉ",
                              style: TextStyle(
                                color: widget.modoOscuro
                                    ? Colors.grey
                                    : Colors.grey.shade600,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: verificarRespuesta,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: revisado
                              ? (correcto
                                  ? const Color(0xFF58CC02)
                                  : const Color(0xFFFF4B4B))
                              : const Color(0xFF58CC02),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        child: Text(
                          revisado ? "SIGUIENTE" : "COMPROBAR",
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
            AnimatedPositioned(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
              left: 0,
              right: 0,
              bottom: tecladoVisible ? 0 : -350,
              height: 300,
              child: Container(
                decoration: BoxDecoration(
                  color: widget.modoOscuro
                      ? const Color(0xFF2C2C2C)
                      : const Color(0xFFE5E5E5),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Expanded(
                        child: esOpcionMultipleActiva
                            ? construirBotonesOpcionMultiple(
                                colorTexto, colorTarjeta)
                            : construirTecladoNumerico(
                                colorTexto, colorTarjeta)),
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
                  backgroundColor: (() {
                    if (!revisado) {
                      return respuestasUsuario.join().trim() == opcion.toString()
                          ? ColoresApp.azulPrimario.withAlpha(25)
                          : (widget.modoOscuro ? const Color(0xFF444444) : Colors.white);
                    }
                    if (opcion.toString() == ejercicios[indiceActual].resultado.toString()) {
                      return ColoresApp.verdeExito;
                    }
                    if (respuestasUsuario.join().trim() == opcion.toString()) {
                      return ColoresApp.rojoSuave;
                    }
                    return widget.modoOscuro ? const Color(0xFF444444) : Colors.white;
                  })(),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: (() {
                        if (!revisado) {
                           return respuestasUsuario.join().trim() == opcion.toString()
                               ? ColoresApp.azulPrimario
                               : (widget.modoOscuro ? const Color(0xFF666666) : const Color(0xFFE5E5E5));
                        }
                        if (opcion.toString() == ejercicios[indiceActual].resultado.toString()) {
                           return ColoresApp.verdeExito;
                        }
                        if (respuestasUsuario.join().trim() == opcion.toString()) {
                           return ColoresApp.rojoSuave;
                        }
                        return widget.modoOscuro ? const Color(0xFF666666) : const Color(0xFFE5E5E5);
                      })(),
                      width: 2,
                    ),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  '${String.fromCharCode(65 + indice)}.  $opcion',
                  style: TextStyle(
                    fontFamily: TipografiaApp.fuentePrincipal,
                    color: (revisado && (opcion.toString() == ejercicios[indiceActual].resultado.toString() || respuestasUsuario.join().trim() == opcion.toString())) ? Colors.white : colorTexto,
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
    final fondoTecla =
        widget.modoOscuro ? const Color(0xFF444444) : Colors.white;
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
                Expanded(child: Container()),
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
                          child: Icon(Icons.backspace_outlined,
                              color: colorTexto, size: 28),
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

  Widget construirColumnaMatematica(
      EjercicioModelo ejercicio, Color colorTexto) {
    bool esDivision = ejercicio.operacion == '/';
    bool esCompleja = esDivision && (ejercicio.a % ejercicio.b != 0);

    if (esCompleja) {
      return _construirGalera(ejercicio, colorTexto);
    }

    String op = ejercicio.operacion;
    if (op == '-') op = "−";
    if (op == 'x') op = "×";
    if (op == '/') op = "÷";

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const SizedBox(height: 55),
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
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            construirContenidoParte(
              valor: ejercicio.a.toString(),
              esFaltante: false,
              colorTexto: colorTexto,
            ),
            construirContenidoParte(
              valor: ejercicio.b.toString(),
              esFaltante: false,
              colorTexto: colorTexto,
            ),
            Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              height: 4,
              width: 140,
              color: widget.modoOscuro ? Colors.grey : const Color(0xFFE5E5E5),
            ),
            construirContenidoParte(
              valor: ejercicio.resultado.toString(),
              esFaltante: true,
              colorTexto: colorTexto,
            ),
          ],
        ),
      ],
    );
  }

  Widget _construirGalera(EjercicioModelo ejercicio, Color colorTexto) {
    const estiloNumeros = TextStyle(
      fontFamily: TipografiaApp.fuentePrincipal,
      fontSize: 48,
      fontWeight: FontWeight.bold,
    );

    const colorDividendo = Color(0xFF2D81B8);
    const colorDivisor = Color(0xFFF0AB3D);
    const colorResiduo = Color(0xFFEF5350);
    const colorCociente = Color(0xFF2E7D32);

    int residuo = ejercicio.a % ejercicio.b;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            construirContenidoParte(
              valor: ejercicio.a.toString(),
              esFaltante: false,
              colorTexto: colorDividendo,
              fontSize: 48,
            ),
            const SizedBox(height: 10),
            Text(
              residuo.toString(),
              style: estiloNumeros.copyWith(color: colorResiduo),
            ),
          ],
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          width: 3,
          height: 120,
          color: widget.modoOscuro ? Colors.white70 : Colors.black87,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            construirContenidoParte(
              valor: ejercicio.b.toString(),
              esFaltante: false,
              colorTexto: colorDivisor,
              fontSize: 48,
            ),
            Container(
              width: 100,
              height: 3,
              color: widget.modoOscuro ? Colors.white70 : Colors.black87,
              margin: const EdgeInsets.symmetric(vertical: 5),
            ),
            construirContenidoParte(
              valor: ejercicio.resultado.toString(),
              esFaltante: true,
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
      return SizedBox(
        height: alturaFila + 10,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(respuestasUsuario.length, (indice) {
            final bool activo = indice == indiceCajaActiva;
            final String val = respuestasUsuario[indice];
            return Padding(
              padding: const EdgeInsets.only(left: 6),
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
                    color: widget.modoOscuro
                        ? const Color(0xFF444444)
                        : const Color(0xFFF9F6F0),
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



