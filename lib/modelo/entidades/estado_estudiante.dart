enum ErrorType {
  calculo,
  procedimiento,
  atencion,
  configuracion
}

class StudentState {
  final int level;
  final int streak;
  final double avgTime;
  final ErrorType? lastError;
  final List<ErrorType> recentErrors;
  final double accuracy;

  const StudentState({
    required this.level,
    required this.streak,
    required this.avgTime,
    this.lastError,
    this.recentErrors = const [],
    required this.accuracy,
  });

  StudentState copyWith({
    int? level,
    int? streak,
    double? avgTime,
    ErrorType? lastError,
    List<ErrorType>? recentErrors,
    double? accuracy,
  }) {
    return StudentState(
      level: level ?? this.level,
      streak: streak ?? this.streak,
      avgTime: avgTime ?? this.avgTime,
      lastError: lastError ?? this.lastError,
      recentErrors: recentErrors ?? this.recentErrors,
      accuracy: accuracy ?? this.accuracy,
    );
  }
}
