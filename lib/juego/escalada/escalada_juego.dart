import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'juego_flame.dart';

// VISTA DE JUEGO: ESCALADA
class EscaladaJuego extends StatelessWidget {
  const EscaladaJuego({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget(
        game: JuegoEscalada(),
        overlayBuilderMap: {
          'Pausa': (BuildContext context, JuegoEscalada game) {
             return Center(
               child: Container(
                 padding: const EdgeInsets.all(20),
                 color: Colors.black54,
                 child: const Text("Pausa", style: TextStyle(color: Colors.white, fontSize: 30)),
               ),
             );
          },
        },
      ),
    );
  }
}
