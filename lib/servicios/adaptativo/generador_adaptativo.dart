import 'dart:math';
import '../../modelo/datos/datos_ejercicios.dart';
import '../../servicios/generador_matematico.dart';
import '../../modelo/entidades/estado_estudiante.dart';
import '../../modelo/entidades/dificultad.dart';
import 'difficulty_manager.dart';

class GeneradorAdaptativo {
  static final _random = Random();

  /// Creador del ejercicio final
  static EjercicioModelo generateExercise(StudentState state, String course) {
    // 1. Decidir meta de aprendizaje
    final goal = DifficultyManager.decideLearningGoal(state);
    
    // 2. Ajustar dificultad
    final difficulty = DifficultyManager.adjustDifficulty(state, goal, course);
    
    // 3. Seleccionar Template (Operación Principal) y Construir
    return _buildExercise(difficulty, course);
  }

  static EjercicioModelo _buildExercise(Difficulty diff, String course) {
    int a = 0;
    int b = 0;
    int resultado = 0;
    OperacionMath opKey = OperacionMath.suma;

    if (course == 'Suma') {
      opKey = OperacionMath.suma;
      int comp = diff.numericComplexity;
      if (comp > 3) comp = 3;

      if (!diff.hasCarryOver) {
        a = _generarSingular(comp);
        b = _generarSinLlevar(a); // Genera B tal que a + b no sobrepase 9 en cada columna
      } else {
        a = _generarRangoValido(comp);
        b = _generarRangoValido(comp);
      }
      
      // Introducir variación controlada
      if (_random.nextDouble() < 0.3) {
        // En un 30% de los casos, hacemos que B sea más bajito (ej: 234 + 5)
        int maxB = max(1, comp - 1);
        b = _generarRangoValido(maxB);
      }

      // Safety cap for limits so RESULT doesn't exceed 3 digits (e.g., max 999)
      int maxResult = 999;
      while (a + b > maxResult) {
          a = max(1, a ~/ 2);
          b = max(1, b ~/ 2);
      }

      resultado = a + b;
    } 
    else if (course == 'Resta') {
      opKey = OperacionMath.resta;
      a = _generarRangoValido(diff.numericComplexity);
      b = _generarRangoValido(diff.numericComplexity);
      if (b > a) {
        final temp = a; a = b; b = temp;
      }
      resultado = a - b;
    }
    else if (course == 'Multiplicación') {
      opKey = OperacionMath.multiplicacion;
      a = _generarRangoValido(diff.numericComplexity);
      int maxB = diff.numericComplexity;
      // Tratar de evitar multiplicaciones gigantes si la meta es reforzar
      if (diff.numericComplexity == 2 && _random.nextBool()) {
        maxB = 1; // 2 dígitos x 1 dígito
      }
      b = _generarRangoValido(maxB);
      resultado = a * b;
    }
    else if (course == 'División') {
      opKey = OperacionMath.division;
      int divisor = _generarRangoValido(min(diff.numericComplexity, 2));
      int cociente = _generarRangoValido(diff.numericComplexity);
      // Evitar división por cero
      if (divisor == 0) divisor = 1;
      
      resultado = cociente;
      b = divisor;
      a = divisor * cociente;
    }

    return EjercicioModelo(
      id: -1, 
      a: a, 
      b: b, 
      resultado: resultado,
      operacion: GeneradorMatematico.simboloOperacion(opKey),
    );
  }

  /// Generador normal de dígitos según rango
  static int _generarRangoValido(int cifras) {
    if (cifras <= 1) return _random.nextInt(9) + 1; // 1-9
    int minVal = pow(10, cifras - 1).toInt();
    int maxVal = pow(10, cifras).toInt() - 1;
    return minVal + _random.nextInt(maxVal - minVal + 1);
  }

  /// Auxiliar para Forzar Sumas SIN LLEVAR
  static int _generarSinLlevar(int a) {
    String aStr = a.toString();
    String bStr = '';
    for (int i = 0; i < aStr.length; i++) {
        int dA = int.parse(aStr[i]);
        int maxDB = 9 - dA; // Si dA = 4, dB puede ser de 0 a 5.
        // Asegúrate de que el primer dígito no sea cero si no quieres bajar de cifras, pero aquí lo relajamos
        int dB = _random.nextInt(maxDB + 1);
        bStr += dB.toString();
    }
    int val = int.parse(bStr);
    return val == 0 ? 1 : val; // Evitar sumar 0
  }

  static int _generarSingular(int cifras) {
    int val = _generarRangoValido(cifras);
    // Para simplificar "Sin llevar", intentamos que los dígitos sean bajitos
    String s = val.toString().replaceAll(RegExp(r'[5-9]'), '4');
    return int.parse(s);
  }
}

