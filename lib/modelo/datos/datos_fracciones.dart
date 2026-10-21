import 'datos_ejercicios.dart';

// FRACCIONES: repositorio separado
// Se desbloquea al completar División (kMaxLeccionesDiv = 50)
// a = numerador, b = denominador
// resultado: 0 = sin simplificar, valor entero si es una fracción impropia entera
// esFraccion: true siempre en este repositorio
final Map<int, List<EjercicioModelo>> repositorioFracciones = {
  // Lección 1: Fracciones unitarias simples (1/n)
  1: [
    const EjercicioModelo(id: 1001, a: 1, b: 2, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1002, a: 1, b: 3, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1003, a: 1, b: 4, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1004, a: 1, b: 5, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1005, a: 1, b: 6, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1006, a: 1, b: 8, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1007, a: 1, b: 10, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1008, a: 2, b: 4, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1009, a: 2, b: 6, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1010, a: 3, b: 6, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1011, a: 2, b: 8, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1012, a: 4, b: 8, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1013, a: 3, b: 9, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1014, a: 2, b: 10, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1015, a: 5, b: 10, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1016, a: 3, b: 4, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1017, a: 2, b: 3, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1018, a: 3, b: 5, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1019, a: 4, b: 5, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1020, a: 7, b: 10, resultado: 0, esFraccion: true),
  ],

  // Lección 2: Fracciones simples variadas
  2: [
    const EjercicioModelo(id: 1021, a: 3, b: 4, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1022, a: 2, b: 5, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1023, a: 4, b: 6, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1024, a: 5, b: 8, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1025, a: 6, b: 9, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1026, a: 7, b: 8, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1027, a: 3, b: 7, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1028, a: 5, b: 6, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1029, a: 4, b: 9, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1030, a: 6, b: 10, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1031, a: 7, b: 9, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1032, a: 5, b: 7, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1033, a: 8, b: 9, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1034, a: 3, b: 8, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1035, a: 9, b: 10, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1036, a: 4, b: 7, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1037, a: 5, b: 9, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1038, a: 6, b: 7, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1039, a: 7, b: 10, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1040, a: 8, b: 10, resultado: 0, esFraccion: true),
  ],

  // Lección 3: Fracciones equivalentes (misma fracción, distintos términos)
  3: [
    const EjercicioModelo(id: 1041, a: 1, b: 2, resultado: 0, esFraccion: true), // ½ = 2/4
    const EjercicioModelo(id: 1042, a: 2, b: 4, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1043, a: 3, b: 6, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1044, a: 4, b: 8, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1045, a: 5, b: 10, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1046, a: 1, b: 3, resultado: 0, esFraccion: true), // ⅓ = 2/6
    const EjercicioModelo(id: 1047, a: 2, b: 6, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1048, a: 3, b: 9, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1049, a: 1, b: 4, resultado: 0, esFraccion: true), // ¼ = 2/8
    const EjercicioModelo(id: 1050, a: 2, b: 8, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1051, a: 1, b: 5, resultado: 0, esFraccion: true), // ⅕ = 2/10
    const EjercicioModelo(id: 1052, a: 2, b: 10, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1053, a: 2, b: 3, resultado: 0, esFraccion: true), // ⅔ = 4/6
    const EjercicioModelo(id: 1054, a: 4, b: 6, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1055, a: 3, b: 4, resultado: 0, esFraccion: true), // ¾ = 6/8
    const EjercicioModelo(id: 1056, a: 6, b: 8, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1057, a: 2, b: 5, resultado: 0, esFraccion: true), // 2/5 = 4/10
    const EjercicioModelo(id: 1058, a: 4, b: 10, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1059, a: 3, b: 5, resultado: 0, esFraccion: true), // 3/5 = 6/10
    const EjercicioModelo(id: 1060, a: 6, b: 10, resultado: 0, esFraccion: true),
  ],

  // Lección 4: Comparar fracciones (¿cuál es mayor?)
  4: [
    const EjercicioModelo(id: 1061, a: 1, b: 2, resultado: 1, esFraccion: true), // 1/2 vs 1/3 → 1/2
    const EjercicioModelo(id: 1062, a: 3, b: 4, resultado: 1, esFraccion: true), // 3/4 vs 1/2 → 3/4
    const EjercicioModelo(id: 1063, a: 2, b: 3, resultado: 1, esFraccion: true), // 2/3 vs 1/2 → 2/3
    const EjercicioModelo(id: 1064, a: 1, b: 3, resultado: 0, esFraccion: true), // 1/3 vs 1/4 → 1/3
    const EjercicioModelo(id: 1065, a: 3, b: 5, resultado: 1, esFraccion: true), // 3/5 vs 2/5 → 3/5
    const EjercicioModelo(id: 1066, a: 4, b: 5, resultado: 1, esFraccion: true), // 4/5 vs 3/4 → 4/5
    const EjercicioModelo(id: 1067, a: 5, b: 8, resultado: 0, esFraccion: true), // 5/8 vs 3/4 → 3/4
    const EjercicioModelo(id: 1068, a: 7, b: 10, resultado: 1, esFraccion: true),
    const EjercicioModelo(id: 1069, a: 2, b: 5, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1070, a: 5, b: 6, resultado: 1, esFraccion: true),
    const EjercicioModelo(id: 1071, a: 1, b: 4, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1072, a: 9, b: 10, resultado: 1, esFraccion: true),
    const EjercicioModelo(id: 1073, a: 3, b: 8, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1074, a: 7, b: 8, resultado: 1, esFraccion: true),
    const EjercicioModelo(id: 1075, a: 4, b: 9, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1076, a: 5, b: 7, resultado: 1, esFraccion: true),
    const EjercicioModelo(id: 1077, a: 1, b: 6, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1078, a: 5, b: 9, resultado: 1, esFraccion: true),
    const EjercicioModelo(id: 1079, a: 2, b: 7, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1080, a: 6, b: 7, resultado: 1, esFraccion: true),
  ],

  // Lección 5: Suma de fracciones con igual denominador
  5: [
    const EjercicioModelo(id: 1081, a: 1, b: 2, resultado: 0, esFraccion: true), // 1/4 + 1/4
    const EjercicioModelo(id: 1082, a: 1, b: 3, resultado: 0, esFraccion: true), // 1/3 + 1/3
    const EjercicioModelo(id: 1083, a: 2, b: 5, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1084, a: 3, b: 8, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1085, a: 1, b: 4, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1086, a: 4, b: 9, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1087, a: 2, b: 7, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1088, a: 3, b: 10, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1089, a: 1, b: 6, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1090, a: 5, b: 12, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1091, a: 2, b: 8, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1092, a: 3, b: 7, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1093, a: 4, b: 10, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1094, a: 1, b: 5, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1095, a: 2, b: 9, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1096, a: 5, b: 8, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1097, a: 3, b: 6, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1098, a: 4, b: 7, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1099, a: 6, b: 10, resultado: 0, esFraccion: true),
    const EjercicioModelo(id: 1100, a: 7, b: 9, resultado: 0, esFraccion: true),
  ],
};
