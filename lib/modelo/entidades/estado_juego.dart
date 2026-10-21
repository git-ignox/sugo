import 'package:flutter/foundation.dart';

enum GameMode { progress, speed }

enum GameDifficulty { easy, normal, hard, extreme }

// MODELO DE ESTADO DE SESIÓN DE JUEGO
class EstadoJuego extends ChangeNotifier {
// PROPIEDADES Y CONFIGURACIÓN
  GameMode modo;
  GameDifficulty dificultad;
  int vidas = 3;
  int puntaje = 0;
  double distanciaRecorrida = 0.0;
  bool estaJugando = false;
  bool juegoTerminado = false;
  double nivelAmenaza = 0.0;

  EstadoJuego({
    this.modo = GameMode.speed,
    this.dificultad = GameDifficulty.normal,
  });
// MÉTODOS DE CONTROL DE JUEGO

  void iniciarJuego() {
    vidas = 3;
    puntaje = 0;
    distanciaRecorrida = 0.0;
    nivelAmenaza = 0.0;
    estaJugando = true;
    juegoTerminado = false;
    notifyListeners();
  }

  void perderVida() {
    if (vidas > 0) {
      vidas--;
      nivelAmenaza += 0.3; // Threat gets closer
      if (nivelAmenaza > 1.0) nivelAmenaza = 1.0;

      if (vidas <= 0) {
        finalizarJuego();
      }
      notifyListeners();
    }
  }

  void responderCorrectamente() {
    puntaje += 10;
    nivelAmenaza -= 0.2; // Push threat back
    if (nivelAmenaza < 0.0) nivelAmenaza = 0.0;
    notifyListeners();
  }

  void finalizarJuego() {
    estaJugando = false;
    juegoTerminado = true;
    notifyListeners();
  }

  void actualizarDistancia(double delta) {
    if (estaJugando) {
      distanciaRecorrida += delta;
    }
  }
}
