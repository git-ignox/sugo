import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/tema_app.dart';

class PantallaJuegoPares extends StatefulWidget {
  final int nivelDificultad; // 1 a 10 aprox
  final VoidCallback alCompletar;

  const PantallaJuegoPares({
    super.key,
    required this.nivelDificultad,
    required this.alCompletar,
  });

  @override
  State<PantallaJuegoPares> createState() => _EstadoPantallaJuegoPares();
}

class _EstadoPantallaJuegoPares extends State<PantallaJuegoPares> {
  // Estado del Juego
  List<ItemPareja> columnaIzquierda = []; // Preguntas
  List<ItemPareja> columnaDerecha = []; // Respuestas

  ItemPareja? seleccionadoIzquierda;
  ItemPareja? seleccionadoDerecha;

  int paresEncontrados = 0;
  static const int totalPares = 5;

  // Temporizador
  Timer? _temporizador;
  int _segundosRestantes = 45;
  bool _juegoTerminado = false;
  bool _gano = false;

  @override
  void initState() {
    super.initState();
    _iniciarJuego();
  }

  void _iniciarJuego() {
    final aleatorio = Random();
    final pares = <_DatosPar>[];

    // Generar 5 pares
    for (int i = 0; i < totalPares; i++) {
      int a = aleatorio.nextInt(5 + widget.nivelDificultad) + 1;
      int b = aleatorio.nextInt(5 + widget.nivelDificultad) + 1;
      pares.add(_DatosPar("$a + $b", "${a + b}"));
    }

    columnaIzquierda = pares
        .map((p) =>
            ItemPareja(id: p.hashCode, texto: p.pregunta, esPregunta: true))
        .toList();
    columnaDerecha = pares
        .map((p) =>
            ItemPareja(id: p.hashCode, texto: p.respuesta, esPregunta: false))
        .toList();

    // Barajar
    columnaIzquierda.shuffle();
    columnaDerecha.shuffle();

    _iniciarTemporizador();
  }

  void _iniciarTemporizador() {
    _temporizador = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_segundosRestantes > 0) {
          _segundosRestantes--;
        } else {
          _finalizar(false);
        }
      });
    });
  }

  void _finalizar(bool gano) {
    _temporizador?.cancel();
    _juegoTerminado = true;
    _gano = gano;

    if (gano) {
      // Mostrar Diálogo de Éxito
      showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
                title: const Text("¡Increíble!"),
                content:
                    const Text("Has conectado todas las respuestas a tiempo."),
                actions: [
                  TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.pop(context);
                        widget.alCompletar();
                      },
                      child: const Text("CONTINUAR"))
                ],
              ));
    } else {
      // Mostrar Diálogo de Fallo
      showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
                title: const Text("Tiempo Agotado"),
                content:
                    const Text("Inténtalo de nuevo para ganar recompensas."),
                actions: [
                  TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.pop(context);
                      },
                      child: const Text("SALIR"))
                ],
              ));
    }
  }

  void _alTocarItem(ItemPareja item) {
    if (_juegoTerminado) return;

    setState(() {
      if (item.esPregunta) {
        if (seleccionadoIzquierda == item) {
          seleccionadoIzquierda = null; // Deseleccionar
        } else {
          seleccionadoIzquierda = item;
        }
      } else {
        if (seleccionadoDerecha == item) {
          seleccionadoDerecha = null; // Deseleccionar
        } else {
          seleccionadoDerecha = item;
        }
      }

      _verificarPareja();
    });
  }

  void _verificarPareja() async {
    if (seleccionadoIzquierda != null && seleccionadoDerecha != null) {
      // Verificar coincidencia de ID

      bool coinciden = seleccionadoIzquierda!.id == seleccionadoDerecha!.id;

      if (coinciden) {
        // Correcto
        seleccionadoIzquierda!.encontrado = true;
        seleccionadoDerecha!.encontrado = true;
        seleccionadoIzquierda = null;
        seleccionadoDerecha = null;
        paresEncontrados++;

        if (paresEncontrados >= totalPares) {
          _finalizar(true);
        }
      } else {
        // Incorrecto - Esperar y limpiar
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          setState(() {
            seleccionadoIzquierda = null;
            seleccionadoDerecha = null;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _temporizador?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
            "Conecta los Pares (0:${_segundosRestantes.toString().padLeft(2, '0')})"),
        backgroundColor: ColoresApp.azulPrimario,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            // Columna Izquierda (Preguntas)
            Expanded(
              child: ListView.separated(
                itemCount: columnaIzquierda.length,
                separatorBuilder: (c, i) => const SizedBox(height: 16),
                itemBuilder: (ctx, i) => _construirTarjeta(columnaIzquierda[i]),
              ),
            ),

            const SizedBox(width: 32),

            // Columna Derecha (Respuestas)
            Expanded(
              child: ListView.separated(
                itemCount: columnaDerecha.length,
                separatorBuilder: (c, i) => const SizedBox(height: 16),
                itemBuilder: (ctx, i) => _construirTarjeta(columnaDerecha[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirTarjeta(ItemPareja item) {
    if (item.encontrado) {
      return Visibility(
        visible: false,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: Container(height: 80),
      );
    }

    bool estaSeleccionado =
        (item.esPregunta ? seleccionadoIzquierda : seleccionadoDerecha) == item;

    return GestureDetector(
      onTap: () => _alTocarItem(item),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 80,
        decoration: BoxDecoration(
            color: estaSeleccionado ? ColoresApp.azulPrimario : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: estaSeleccionado
                    ? ColoresApp.azulPrimario
                    : Colors.grey.shade300,
                width: 3),
            boxShadow: [
              if (!estaSeleccionado)
                const BoxShadow(
                    color: Colors.black12, offset: Offset(0, 4), blurRadius: 4)
            ]),
        alignment: Alignment.center,
        child: Text(
          item.texto,
          style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: estaSeleccionado ? Colors.white : Colors.black87,
              fontFamily: TipografiaApp.fuentePrincipal),
        ),
      ),
    );
  }
}

class _DatosPar {
  final String pregunta;
  final String respuesta;
  _DatosPar(this.pregunta, this.respuesta);
}

class ItemPareja {
  final int id;
  final String texto;
  final bool esPregunta;
  bool encontrado = false;

  ItemPareja({required this.id, required this.texto, required this.esPregunta});
}

