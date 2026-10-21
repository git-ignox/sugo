import 'dart:math';
import '../../modelo/entidades/estado_estudiante.dart';
import '../../modelo/entidades/dificultad.dart';

class DifficultyManager {
  static final _random = Random();

  /// Decide el objetivo de aprendizaje para este ciclo basado en el estado
  static LearningGoal decideLearningGoal(StudentState state) {
    if (state.lastError != null) {
      if (state.lastError == ErrorType.calculo) {
        return LearningGoal.reinforceConcept;
      }
      if (state.lastError == ErrorType.procedimiento) {
        return LearningGoal.reinforceConcept;
      }
    }

    if (state.streak >= 5) {
      if (state.avgTime < 5.0) {
        // Rápido y preciso -> Aumentar velocidad como reto
        return _random.nextDouble() > 0.5 ? LearningGoal.speed : LearningGoal.newConcept;
      } else {
        // Lento pero preciso -> Nuevo concepto
        return LearningGoal.newConcept;
      }
    }

    if (state.accuracy < 0.6) {
      // Necesita reforzar fundamentos
      return LearningGoal.accuracy;
    }

    // Default 70% consolidar, 30% nuevo reto
    return _random.nextDouble() < 0.7 ? LearningGoal.reinforceConcept : LearningGoal.newConcept;
  }

  /// Ajusta o escupe un perfil de dificultad en base al estado y la meta
  static Difficulty adjustDifficulty(StudentState state, LearningGoal goal, String course) {
    // Calculamos el nivel base del que partimos
    int baseDigits = _calculateBaseDigits(state.level, course);
    bool hasCarryOver = state.level > 5; // A partir de la lección 6 ya llevamos en sumas
    
    // Configuramos los límites de la operación
    int maxDigits = (course == 'Multiplicación' || course == 'División') ? 2 : 3;

    Difficulty diff = Difficulty(
      numericComplexity: baseDigits,
      operationCount: 1,
      hasParentheses: false,
      hasDivision: course == 'División',
      hasCarryOver: hasCarryOver,
    );

    // Ajustes reactivos
    if (state.recentErrors.length >= 2) {
      // Sistema Anti-Frustración: bajar severamente la dificultad
      diff.numericComplexity = max(1, diff.numericComplexity - 1);
      diff.hasCarryOver = false;
      return diff; // Retorno inmediato, le damos algo lograble
    }

    if (state.lastError == ErrorType.procedimiento) {
      // Bajar complejidad, mantener el patrón pero más simple numéricamente
      diff.numericComplexity = max(1, diff.numericComplexity - 1);
    }

    // Ajustes por metas
    if (goal == LearningGoal.newConcept) {
      // Micro-incremento: introducimos un dígito más si el nivel lo permite
      diff.numericComplexity = min(diff.numericComplexity + 1, maxDigits);
      if (course == 'Suma' || course == 'Resta') {
        diff.hasCarryOver = true; // Forzamos carry
      }
    } else if (goal == LearningGoal.speed) {
      // Mantener numéricamente fácil para priorizar velocidad
      diff.numericComplexity = baseDigits;
    }

    // Límite final de dígitos según la operación
    diff.numericComplexity = diff.numericComplexity.clamp(1, maxDigits);

    return diff;
  }

  /// Calcula cuántos dígitos tocarían "linealmente" como base
  static int _calculateBaseDigits(int level, String course) {
    if (course == 'Multiplicación' || course == 'División') {
      if (level <= 7) return 1;
      return 2; // Cap a 2 dígitos por regla PRO
    } else {
      // Suma y Resta
      if (level <= 5) return 1;
      if (level <= 10) return 2;
      return 3; // Generará hasta 3 cifras en los niveles 11-500
    }
  }
}

