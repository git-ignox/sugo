import '../modelo/entidades/habilidad.dart';

// MOTOR COGNITIVO: DECAIMIENTO Y PROGRESO
class MotorCognitivo {
  // Constantes de Decaimiento
  static const int _diasParaDecaimiento = 3;
  static const double _tasaDecaimientoDiario = 0.1; // 10% por día extra

  // Calcular nueva fuerza de habilidad basada en el tiempo
  static double calcularDecaimiento(Habilidad habilidad) {
    final ahora = DateTime.now();
    final diferencia = ahora.difference(habilidad.ultimaPractica).inDays;

    if (diferencia > _diasParaDecaimiento) {
      final diasExceso = diferencia - _diasParaDecaimiento;
      final factorDecaimiento = diasExceso * _tasaDecaimientoDiario;
      final nuevaFuerza =
          (habilidad.fuerza - factorDecaimiento).clamp(0.0, 1.0);
      return nuevaFuerza;
    }

    return habilidad.fuerza;
  }

  // Actualizar fuerza tras una práctica exitosa
  static double actualizarFuerza(double fuerzaActual, bool exito) {
    if (exito) {
      // Incremento logarítmico: más difícil subir cuanto más alto estás
      return (fuerzaActual + (1.0 - fuerzaActual) * 0.2).clamp(0.0, 1.0);
    } else {
      // penalización
      return (fuerzaActual - 0.1).clamp(0.0, 1.0);
    }
  }

// CALIFICACIÓN Y TIEMPOS
  static int calificarSesion({
    required int aciertos,
    required int total,
    required double tiempoUsado,
    required double tiempoEsperado,
  }) {
    if (total == 0) return 0;

    double porcentajeAciertos = aciertos / total;
    double factorVelocidad = 1.0;

    if (tiempoUsado > tiempoEsperado) {
      // Si tardó más de lo esperado, penalizar levemente hasta un 20%
      double exceso = (tiempoUsado - tiempoEsperado) / tiempoEsperado;
      factorVelocidad = (1.0 - (exceso * 0.5)).clamp(0.8, 1.0);
    } else {
      // Bonificación por velocidad? No, usuario pidió no estresar.
      // Simplemente mantenemos 1.0
      factorVelocidad = 1.0;
    }

    double puntajeNormalizado = (porcentajeAciertos * 10) * factorVelocidad;

    return puntajeNormalizado.round().clamp(1, 10);
  }
}

