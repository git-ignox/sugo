enum LearningGoal {
  speed,
  accuracy,
  newConcept,
  reinforceConcept,
}

class Difficulty {
  int numericComplexity; // Número de dígitos / magnitud de los números
  int operationCount;    // Cantidad de operaciones en el ejercicio
  bool hasParentheses;
  bool hasDivision;
  bool hasCarryOver;     // Llevar en suma o pedir prestado en resta

  Difficulty({
    required this.numericComplexity,
    this.operationCount = 1,
    this.hasParentheses = false,
    this.hasDivision = false,
    this.hasCarryOver = false,
  });

  Difficulty copyWith({
    int? numericComplexity,
    int? operationCount,
    bool? hasParentheses,
    bool? hasDivision,
    bool? hasCarryOver,
  }) {
    return Difficulty(
      numericComplexity: numericComplexity ?? this.numericComplexity,
      operationCount: operationCount ?? this.operationCount,
      hasParentheses: hasParentheses ?? this.hasParentheses,
      hasDivision: hasDivision ?? this.hasDivision,
      hasCarryOver: hasCarryOver ?? this.hasCarryOver,
    );
  }
}
