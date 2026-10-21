import 'datos_ejercicios.dart'; // Import for EjercicioModelo

// Multiplicación: Ejercicios organizados por tablas de multiplicar
// Tabla 1 = Lección 1, Tabla 2 = Lección 2, etc.
// Cada lección tiene 20 ejercicios (10 para modo normal, 20 para examen)
final Map<int, List<EjercicioModelo>> repositorioMultiplicacion = {
  // Lección 1: Tabla del 1
  1: [
    const EjercicioModelo(
        id: 1, a: 1, b: 1, resultado: 1, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 2, a: 1, b: 2, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 3, a: 1, b: 3, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 4, a: 1, b: 4, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 5, a: 1, b: 5, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 6, a: 1, b: 6, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 7, a: 1, b: 7, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 8, a: 1, b: 8, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 9, a: 1, b: 9, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 10, a: 1, b: 10, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 11, a: 2, b: 1, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 12, a: 3, b: 1, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 13, a: 4, b: 1, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 14, a: 5, b: 1, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 15, a: 6, b: 1, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 16, a: 7, b: 1, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 17, a: 8, b: 1, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 18, a: 9, b: 1, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 19, a: 10, b: 1, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 20, a: 1, b: 1, resultado: 1, esOpcionMultiple: false),
  ],

  // Lección 2: Tabla del 2
  2: [
    const EjercicioModelo(
        id: 21, a: 2, b: 1, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 22, a: 2, b: 2, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 23, a: 2, b: 3, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 24, a: 2, b: 4, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 25, a: 2, b: 5, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 26, a: 2, b: 6, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 27, a: 2, b: 7, resultado: 14, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 28, a: 2, b: 8, resultado: 16, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 29, a: 2, b: 9, resultado: 18, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 30, a: 2, b: 10, resultado: 20, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 31, a: 1, b: 2, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 32, a: 3, b: 2, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 33, a: 4, b: 2, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 34, a: 5, b: 2, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 35, a: 6, b: 2, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 36, a: 7, b: 2, resultado: 14, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 37, a: 8, b: 2, resultado: 16, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 38, a: 9, b: 2, resultado: 18, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 39, a: 10, b: 2, resultado: 20, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 40, a: 2, b: 2, resultado: 4, esOpcionMultiple: false),
  ],

  // Lección 3: Tabla del 3
  3: [
    const EjercicioModelo(
        id: 41, a: 3, b: 1, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 42, a: 3, b: 2, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 43, a: 3, b: 3, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 44, a: 3, b: 4, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 45, a: 3, b: 5, resultado: 15, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 46, a: 3, b: 6, resultado: 18, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 47, a: 3, b: 7, resultado: 21, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 48, a: 3, b: 8, resultado: 24, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 49, a: 3, b: 9, resultado: 27, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 50, a: 3, b: 10, resultado: 30, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 51, a: 1, b: 3, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 52, a: 2, b: 3, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 53, a: 4, b: 3, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 54, a: 5, b: 3, resultado: 15, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 55, a: 6, b: 3, resultado: 18, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 56, a: 7, b: 3, resultado: 21, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 57, a: 8, b: 3, resultado: 24, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 58, a: 9, b: 3, resultado: 27, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 59, a: 10, b: 3, resultado: 30, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 60, a: 3, b: 3, resultado: 9, esOpcionMultiple: false),
  ],

  // Lección 4: Tabla del 4
  4: [
    const EjercicioModelo(
        id: 61, a: 4, b: 1, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 62, a: 4, b: 2, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 63, a: 4, b: 3, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 64, a: 4, b: 4, resultado: 16, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 65, a: 4, b: 5, resultado: 20, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 66, a: 4, b: 6, resultado: 24, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 67, a: 4, b: 7, resultado: 28, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 68, a: 4, b: 8, resultado: 32, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 69, a: 4, b: 9, resultado: 36, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 70, a: 4, b: 10, resultado: 40, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 71, a: 1, b: 4, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 72, a: 2, b: 4, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 73, a: 3, b: 4, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 74, a: 5, b: 4, resultado: 20, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 75, a: 6, b: 4, resultado: 24, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 76, a: 7, b: 4, resultado: 28, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 77, a: 8, b: 4, resultado: 32, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 78, a: 9, b: 4, resultado: 36, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 79, a: 10, b: 4, resultado: 40, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 80, a: 4, b: 4, resultado: 16, esOpcionMultiple: false),
  ],

  // Lección 5: Tabla del 5
  5: [
    const EjercicioModelo(
        id: 81, a: 5, b: 1, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 82, a: 5, b: 2, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 83, a: 5, b: 3, resultado: 15, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 84, a: 5, b: 4, resultado: 20, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 85, a: 5, b: 5, resultado: 25, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 86, a: 5, b: 6, resultado: 30, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 87, a: 5, b: 7, resultado: 35, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 88, a: 5, b: 8, resultado: 40, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 89, a: 5, b: 9, resultado: 45, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 90, a: 5, b: 10, resultado: 50, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 91, a: 1, b: 5, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 92, a: 2, b: 5, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 93, a: 3, b: 5, resultado: 15, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 94, a: 4, b: 5, resultado: 20, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 95, a: 6, b: 5, resultado: 30, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 96, a: 7, b: 5, resultado: 35, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 97, a: 8, b: 5, resultado: 40, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 98, a: 9, b: 5, resultado: 45, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 99, a: 10, b: 5, resultado: 50, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 100, a: 5, b: 5, resultado: 25, esOpcionMultiple: false),
  ],

  // Lección 6: Tabla del 6
  6: [
    const EjercicioModelo(
        id: 101, a: 6, b: 1, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 102, a: 6, b: 2, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 103, a: 6, b: 3, resultado: 18, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 104, a: 6, b: 4, resultado: 24, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 105, a: 6, b: 5, resultado: 30, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 106, a: 6, b: 6, resultado: 36, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 107, a: 6, b: 7, resultado: 42, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 108, a: 6, b: 8, resultado: 48, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 109, a: 6, b: 9, resultado: 54, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 110, a: 6, b: 10, resultado: 60, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 111, a: 1, b: 6, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 112, a: 2, b: 6, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 113, a: 3, b: 6, resultado: 18, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 114, a: 4, b: 6, resultado: 24, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 115, a: 5, b: 6, resultado: 30, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 116, a: 7, b: 6, resultado: 42, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 117, a: 8, b: 6, resultado: 48, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 118, a: 9, b: 6, resultado: 54, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 119, a: 10, b: 6, resultado: 60, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 120, a: 6, b: 6, resultado: 36, esOpcionMultiple: false),
  ],

  // Lección 7: Tabla del 7
  7: [
    const EjercicioModelo(
        id: 121, a: 7, b: 1, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 122, a: 7, b: 2, resultado: 14, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 123, a: 7, b: 3, resultado: 21, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 124, a: 7, b: 4, resultado: 28, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 125, a: 7, b: 5, resultado: 35, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 126, a: 7, b: 6, resultado: 42, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 127, a: 7, b: 7, resultado: 49, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 128, a: 7, b: 8, resultado: 56, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 129, a: 7, b: 9, resultado: 63, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 130, a: 7, b: 10, resultado: 70, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 131, a: 1, b: 7, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 132, a: 2, b: 7, resultado: 14, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 133, a: 3, b: 7, resultado: 21, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 134, a: 4, b: 7, resultado: 28, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 135, a: 5, b: 7, resultado: 35, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 136, a: 6, b: 7, resultado: 42, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 137, a: 8, b: 7, resultado: 56, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 138, a: 9, b: 7, resultado: 63, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 139, a: 10, b: 7, resultado: 70, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 140, a: 7, b: 7, resultado: 49, esOpcionMultiple: false),
  ],

  // Lección 8: Tabla del 8
  8: [
    const EjercicioModelo(
        id: 141, a: 8, b: 1, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 142, a: 8, b: 2, resultado: 16, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 143, a: 8, b: 3, resultado: 24, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 144, a: 8, b: 4, resultado: 32, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 145, a: 8, b: 5, resultado: 40, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 146, a: 8, b: 6, resultado: 48, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 147, a: 8, b: 7, resultado: 56, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 148, a: 8, b: 8, resultado: 64, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 149, a: 8, b: 9, resultado: 72, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 150, a: 8, b: 10, resultado: 80, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 151, a: 1, b: 8, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 152, a: 2, b: 8, resultado: 16, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 153, a: 3, b: 8, resultado: 24, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 154, a: 4, b: 8, resultado: 32, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 155, a: 5, b: 8, resultado: 40, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 156, a: 6, b: 8, resultado: 48, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 157, a: 7, b: 8, resultado: 56, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 158, a: 9, b: 8, resultado: 72, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 159, a: 10, b: 8, resultado: 80, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 160, a: 8, b: 8, resultado: 64, esOpcionMultiple: false),
  ],

  // Lección 9: Tabla del 9
  9: [
    const EjercicioModelo(
        id: 161, a: 9, b: 1, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 162, a: 9, b: 2, resultado: 18, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 163, a: 9, b: 3, resultado: 27, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 164, a: 9, b: 4, resultado: 36, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 165, a: 9, b: 5, resultado: 45, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 166, a: 9, b: 6, resultado: 54, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 167, a: 9, b: 7, resultado: 63, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 168, a: 9, b: 8, resultado: 72, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 169, a: 9, b: 9, resultado: 81, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 170, a: 9, b: 10, resultado: 90, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 171, a: 1, b: 9, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 172, a: 2, b: 9, resultado: 18, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 173, a: 3, b: 9, resultado: 27, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 174, a: 4, b: 9, resultado: 36, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 175, a: 5, b: 9, resultado: 45, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 176, a: 6, b: 9, resultado: 54, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 177, a: 7, b: 9, resultado: 63, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 178, a: 8, b: 9, resultado: 72, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 179, a: 10, b: 9, resultado: 90, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 180, a: 9, b: 9, resultado: 81, esOpcionMultiple: false),
  ],

  // Lección 10: Tabla del 10
  10: [
    const EjercicioModelo(
        id: 181, a: 10, b: 1, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 182, a: 10, b: 2, resultado: 20, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 183, a: 10, b: 3, resultado: 30, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 184, a: 10, b: 4, resultado: 40, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 185, a: 10, b: 5, resultado: 50, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 186, a: 10, b: 6, resultado: 60, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 187, a: 10, b: 7, resultado: 70, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 188, a: 10, b: 8, resultado: 80, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 189, a: 10, b: 9, resultado: 90, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 190, a: 10, b: 10, resultado: 100, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 191, a: 1, b: 10, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 192, a: 2, b: 10, resultado: 20, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 193, a: 3, b: 10, resultado: 30, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 194, a: 4, b: 10, resultado: 40, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 195, a: 5, b: 10, resultado: 50, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 196, a: 6, b: 10, resultado: 60, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 197, a: 7, b: 10, resultado: 70, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 198, a: 8, b: 10, resultado: 80, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 199, a: 9, b: 10, resultado: 90, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 200, a: 10, b: 10, resultado: 100, esOpcionMultiple: false),
  ],

  // Lección 11: Tabla del 11
  11: [
    const EjercicioModelo(
        id: 201, a: 11, b: 1, resultado: 11, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 202, a: 11, b: 2, resultado: 22, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 203, a: 11, b: 3, resultado: 33, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 204, a: 11, b: 4, resultado: 44, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 205, a: 11, b: 5, resultado: 55, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 206, a: 11, b: 6, resultado: 66, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 207, a: 11, b: 7, resultado: 77, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 208, a: 11, b: 8, resultado: 88, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 209, a: 11, b: 9, resultado: 99, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 210, a: 11, b: 10, resultado: 110, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 211, a: 1, b: 11, resultado: 11, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 212, a: 2, b: 11, resultado: 22, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 213, a: 3, b: 11, resultado: 33, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 214, a: 4, b: 11, resultado: 44, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 215, a: 5, b: 11, resultado: 55, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 216, a: 6, b: 11, resultado: 66, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 217, a: 7, b: 11, resultado: 77, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 218, a: 8, b: 11, resultado: 88, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 219, a: 9, b: 11, resultado: 99, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 220, a: 11, b: 11, resultado: 121, esOpcionMultiple: false),
  ],

  // Lección 12: Tabla del 12
  12: [
    const EjercicioModelo(
        id: 221, a: 12, b: 1, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 222, a: 12, b: 2, resultado: 24, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 223, a: 12, b: 3, resultado: 36, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 224, a: 12, b: 4, resultado: 48, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 225, a: 12, b: 5, resultado: 60, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 226, a: 12, b: 6, resultado: 72, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 227, a: 12, b: 7, resultado: 84, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 228, a: 12, b: 8, resultado: 96, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 229, a: 12, b: 9, resultado: 108, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 230, a: 12, b: 10, resultado: 120, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 231, a: 1, b: 12, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 232, a: 2, b: 12, resultado: 24, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 233, a: 3, b: 12, resultado: 36, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 234, a: 4, b: 12, resultado: 48, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 235, a: 5, b: 12, resultado: 60, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 236, a: 6, b: 12, resultado: 72, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 237, a: 7, b: 12, resultado: 84, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 238, a: 8, b: 12, resultado: 96, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 239, a: 9, b: 12, resultado: 108, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 240, a: 12, b: 12, resultado: 144, esOpcionMultiple: false),
  ],

  // Lección 13: Repaso tablas 1-6 (mixto)
  13: [
    const EjercicioModelo(
        id: 241, a: 3, b: 4, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 242, a: 5, b: 6, resultado: 30, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 243, a: 2, b: 7, resultado: 14, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 244, a: 4, b: 5, resultado: 20, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 245, a: 6, b: 3, resultado: 18, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 246, a: 1, b: 8, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 247, a: 3, b: 6, resultado: 18, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 248, a: 5, b: 5, resultado: 25, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 249, a: 2, b: 9, resultado: 18, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 250, a: 4, b: 4, resultado: 16, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 251, a: 6, b: 2, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 252, a: 3, b: 8, resultado: 24, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 253, a: 5, b: 7, resultado: 35, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 254, a: 2, b: 6, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 255, a: 4, b: 9, resultado: 36, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 256, a: 6, b: 6, resultado: 36, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 257, a: 1, b: 5, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 258, a: 3, b: 3, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 259, a: 5, b: 4, resultado: 20, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 260, a: 2, b: 8, resultado: 16, esOpcionMultiple: false),
  ],

  // Lección 14: Repaso tablas 7-12 (mixto)
  14: [
    const EjercicioModelo(
        id: 261, a: 7, b: 8, resultado: 56, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 262, a: 9, b: 6, resultado: 54, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 263, a: 8, b: 7, resultado: 56, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 264, a: 10, b: 9, resultado: 90, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 265, a: 11, b: 5, resultado: 55, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 266, a: 12, b: 4, resultado: 48, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 267, a: 7, b: 9, resultado: 63, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 268, a: 8, b: 8, resultado: 64, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 269, a: 9, b: 9, resultado: 81, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 270, a: 10, b: 7, resultado: 70, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 271, a: 11, b: 8, resultado: 88, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 272, a: 12, b: 6, resultado: 72, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 273, a: 7, b: 7, resultado: 49, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 274, a: 8, b: 9, resultado: 72, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 275, a: 9, b: 7, resultado: 63, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 276, a: 10, b: 8, resultado: 80, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 277, a: 11, b: 9, resultado: 99, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 278, a: 12, b: 12, resultado: 144, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 279, a: 7, b: 6, resultado: 42, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 280, a: 8, b: 5, resultado: 40, esOpcionMultiple: false),
  ],

  // Lección 15: Multiplicación 2 dígitos x 1 dígito
  15: [
    const EjercicioModelo(
        id: 281, a: 12, b: 3, resultado: 36, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 282, a: 15, b: 4, resultado: 60, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 283, a: 21, b: 5, resultado: 105, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 284, a: 13, b: 6, resultado: 78, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 285, a: 24, b: 2, resultado: 48, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 286, a: 18, b: 5, resultado: 90, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 287, a: 32, b: 3, resultado: 96, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 288, a: 25, b: 4, resultado: 100, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 289, a: 16, b: 6, resultado: 96, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 290, a: 11, b: 7, resultado: 77, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 291, a: 14, b: 8, resultado: 112, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 292, a: 22, b: 9, resultado: 198, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 293, a: 33, b: 2, resultado: 66, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 294, a: 41, b: 3, resultado: 123, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 295, a: 17, b: 4, resultado: 68, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 296, a: 19, b: 5, resultado: 95, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 297, a: 23, b: 6, resultado: 138, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 298, a: 26, b: 7, resultado: 182, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 299, a: 31, b: 8, resultado: 248, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 300, a: 42, b: 9, resultado: 378, esOpcionMultiple: false),
  ],

  // Lección 16: Multiplicación 2 dígitos x 2 dígitos (fácil)
  16: [
    const EjercicioModelo(
        id: 301, a: 11, b: 11, resultado: 121, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 302, a: 12, b: 12, resultado: 144, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 303, a: 10, b: 15, resultado: 150, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 304, a: 13, b: 11, resultado: 143, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 305, a: 14, b: 12, resultado: 168, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 306, a: 15, b: 10, resultado: 150, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 307, a: 20, b: 11, resultado: 220, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 308, a: 21, b: 12, resultado: 252, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 309, a: 22, b: 10, resultado: 220, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 310, a: 15, b: 15, resultado: 225, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 311, a: 11, b: 13, resultado: 143, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 312, a: 12, b: 14, resultado: 168, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 313, a: 10, b: 20, resultado: 200, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 314, a: 13, b: 13, resultado: 169, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 315, a: 14, b: 14, resultado: 196, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 316, a: 16, b: 11, resultado: 176, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 317, a: 17, b: 12, resultado: 204, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 318, a: 18, b: 10, resultado: 180, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 319, a: 19, b: 11, resultado: 209, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 320, a: 25, b: 12, resultado: 300, esOpcionMultiple: true),
  ],

  // ─────────────────────────────────────────────────────────────
  // LECCIONES 51-55: REPASO MIXTO TABLAS 1-10
  // Solo se desbloquean al completar los 10 módulos (kMaxLeccionesMultBase)
  // ─────────────────────────────────────────────────────────────
  51: [
    const EjercicioModelo(id: 5001, a: 3, b: 7, resultado: 21),
    const EjercicioModelo(id: 5002, a: 6, b: 8, resultado: 48),
    const EjercicioModelo(id: 5003, a: 4, b: 9, resultado: 36),
    const EjercicioModelo(id: 5004, a: 7, b: 6, resultado: 42),
    const EjercicioModelo(id: 5005, a: 5, b: 8, resultado: 40),
    const EjercicioModelo(id: 5006, a: 9, b: 4, resultado: 36),
    const EjercicioModelo(id: 5007, a: 2, b: 7, resultado: 14),
    const EjercicioModelo(id: 5008, a: 8, b: 3, resultado: 24),
    const EjercicioModelo(id: 5009, a: 6, b: 5, resultado: 30),
    const EjercicioModelo(id: 5010, a: 10, b: 9, resultado: 90),
    const EjercicioModelo(id: 5011, a: 3, b: 8, resultado: 24),
    const EjercicioModelo(id: 5012, a: 7, b: 7, resultado: 49),
    const EjercicioModelo(id: 5013, a: 4, b: 6, resultado: 24),
    const EjercicioModelo(id: 5014, a: 5, b: 9, resultado: 45),
    const EjercicioModelo(id: 5015, a: 8, b: 6, resultado: 48),
    const EjercicioModelo(id: 5016, a: 9, b: 7, resultado: 63),
    const EjercicioModelo(id: 5017, a: 2, b: 9, resultado: 18),
    const EjercicioModelo(id: 5018, a: 4, b: 7, resultado: 28),
    const EjercicioModelo(id: 5019, a: 6, b: 9, resultado: 54),
    const EjercicioModelo(id: 5020, a: 10, b: 8, resultado: 80),
  ],
  52: [
    const EjercicioModelo(id: 5021, a: 5, b: 7, resultado: 35),
    const EjercicioModelo(id: 5022, a: 3, b: 9, resultado: 27),
    const EjercicioModelo(id: 5023, a: 8, b: 8, resultado: 64),
    const EjercicioModelo(id: 5024, a: 6, b: 4, resultado: 24),
    const EjercicioModelo(id: 5025, a: 7, b: 3, resultado: 21),
    const EjercicioModelo(id: 5026, a: 9, b: 6, resultado: 54),
    const EjercicioModelo(id: 5027, a: 4, b: 4, resultado: 16),
    const EjercicioModelo(id: 5028, a: 10, b: 7, resultado: 70),
    const EjercicioModelo(id: 5029, a: 2, b: 8, resultado: 16),
    const EjercicioModelo(id: 5030, a: 5, b: 6, resultado: 30),
    const EjercicioModelo(id: 5031, a: 8, b: 9, resultado: 72),
    const EjercicioModelo(id: 5032, a: 3, b: 5, resultado: 15),
    const EjercicioModelo(id: 5033, a: 7, b: 8, resultado: 56),
    const EjercicioModelo(id: 5034, a: 6, b: 7, resultado: 42),
    const EjercicioModelo(id: 5035, a: 9, b: 9, resultado: 81),
    const EjercicioModelo(id: 5036, a: 4, b: 8, resultado: 32),
    const EjercicioModelo(id: 5037, a: 5, b: 4, resultado: 20),
    const EjercicioModelo(id: 5038, a: 10, b: 6, resultado: 60),
    const EjercicioModelo(id: 5039, a: 2, b: 6, resultado: 12),
    const EjercicioModelo(id: 5040, a: 3, b: 3, resultado: 9),
  ],
  53: [
    const EjercicioModelo(id: 5041, a: 7, b: 4, resultado: 28),
    const EjercicioModelo(id: 5042, a: 9, b: 5, resultado: 45),
    const EjercicioModelo(id: 5043, a: 6, b: 6, resultado: 36),
    const EjercicioModelo(id: 5044, a: 8, b: 7, resultado: 56),
    const EjercicioModelo(id: 5045, a: 5, b: 5, resultado: 25),
    const EjercicioModelo(id: 5046, a: 4, b: 10, resultado: 40),
    const EjercicioModelo(id: 5047, a: 3, b: 6, resultado: 18),
    const EjercicioModelo(id: 5048, a: 10, b: 5, resultado: 50),
    const EjercicioModelo(id: 5049, a: 7, b: 9, resultado: 63),
    const EjercicioModelo(id: 5050, a: 2, b: 4, resultado: 8),
    const EjercicioModelo(id: 5051, a: 6, b: 3, resultado: 18),
    const EjercicioModelo(id: 5052, a: 9, b: 8, resultado: 72),
    const EjercicioModelo(id: 5053, a: 4, b: 5, resultado: 20),
    const EjercicioModelo(id: 5054, a: 8, b: 4, resultado: 32),
    const EjercicioModelo(id: 5055, a: 5, b: 3, resultado: 15),
    const EjercicioModelo(id: 5056, a: 7, b: 5, resultado: 35),
    const EjercicioModelo(id: 5057, a: 10, b: 4, resultado: 40),
    const EjercicioModelo(id: 5058, a: 3, b: 4, resultado: 12),
    const EjercicioModelo(id: 5059, a: 8, b: 5, resultado: 40),
    const EjercicioModelo(id: 5060, a: 9, b: 3, resultado: 27),
  ],
  54: [
    const EjercicioModelo(id: 5061, a: 6, b: 2, resultado: 12),
    const EjercicioModelo(id: 5062, a: 7, b: 2, resultado: 14),
    const EjercicioModelo(id: 5063, a: 8, b: 2, resultado: 16),
    const EjercicioModelo(id: 5064, a: 9, b: 2, resultado: 18),
    const EjercicioModelo(id: 5065, a: 10, b: 2, resultado: 20),
    const EjercicioModelo(id: 5066, a: 4, b: 3, resultado: 12),
    const EjercicioModelo(id: 5067, a: 5, b: 3, resultado: 15),
    const EjercicioModelo(id: 5068, a: 6, b: 3, resultado: 18),
    const EjercicioModelo(id: 5069, a: 3, b: 10, resultado: 30),
    const EjercicioModelo(id: 5070, a: 4, b: 9, resultado: 36),
    const EjercicioModelo(id: 5071, a: 5, b: 8, resultado: 40),
    const EjercicioModelo(id: 5072, a: 6, b: 7, resultado: 42),
    const EjercicioModelo(id: 5073, a: 7, b: 6, resultado: 42),
    const EjercicioModelo(id: 5074, a: 8, b: 5, resultado: 40),
    const EjercicioModelo(id: 5075, a: 9, b: 4, resultado: 36),
    const EjercicioModelo(id: 5076, a: 10, b: 3, resultado: 30),
    const EjercicioModelo(id: 5077, a: 7, b: 10, resultado: 70),
    const EjercicioModelo(id: 5078, a: 8, b: 10, resultado: 80),
    const EjercicioModelo(id: 5079, a: 9, b: 10, resultado: 90),
    const EjercicioModelo(id: 5080, a: 10, b: 10, resultado: 100),
  ],
  55: [
    const EjercicioModelo(id: 5081, a: 3, b: 7, resultado: 21),
    const EjercicioModelo(id: 5082, a: 9, b: 8, resultado: 72),
    const EjercicioModelo(id: 5083, a: 7, b: 4, resultado: 28),
    const EjercicioModelo(id: 5084, a: 6, b: 9, resultado: 54),
    const EjercicioModelo(id: 5085, a: 5, b: 7, resultado: 35),
    const EjercicioModelo(id: 5086, a: 8, b: 3, resultado: 24),
    const EjercicioModelo(id: 5087, a: 4, b: 8, resultado: 32),
    const EjercicioModelo(id: 5088, a: 10, b: 9, resultado: 90),
    const EjercicioModelo(id: 5089, a: 6, b: 6, resultado: 36),
    const EjercicioModelo(id: 5090, a: 7, b: 7, resultado: 49),
    const EjercicioModelo(id: 5091, a: 9, b: 5, resultado: 45),
    const EjercicioModelo(id: 5092, a: 3, b: 8, resultado: 24),
    const EjercicioModelo(id: 5093, a: 5, b: 6, resultado: 30),
    const EjercicioModelo(id: 5094, a: 8, b: 9, resultado: 72),
    const EjercicioModelo(id: 5095, a: 6, b: 4, resultado: 24),
    const EjercicioModelo(id: 5096, a: 7, b: 3, resultado: 21),
    const EjercicioModelo(id: 5097, a: 4, b: 7, resultado: 28),
    const EjercicioModelo(id: 5098, a: 10, b: 6, resultado: 60),
    const EjercicioModelo(id: 5099, a: 5, b: 9, resultado: 45),
    const EjercicioModelo(id: 5100, a: 8, b: 8, resultado: 64),
  ],
};

// ─────────────────────────────────────────────────────────────────────────────
// MAPA DE ALIAS: 5 lecciones por módulo (tabla)
//
// Tabla 1 → lecciones 1, 2, 3, 4, 5
// Tabla 2 → lecciones 6, 7, 8, 9, 10
// ...
// Tabla 10 → lecciones 46, 47, 48, 49, 50
//
// Las lecciones 2-5 de cada módulo usan los mismos ejercicios que la lección
// base (1, 6, 11...) pero mezclados (el generador los baraja aleatoriamente).
// La lección 1 de cada módulo los entrega en orden.
// ─────────────────────────────────────────────────────────────────────────────
Map<int, List<EjercicioModelo>> get repositorioMultiplicacionCompleto {
  final mapa = Map<int, List<EjercicioModelo>>.from(repositorioMultiplicacion);

  // Alias: tabla K → lecciones (K-1)*5+1 a K*5
  // Las lecciones base 1-10 ya tienen los datos de las tablas 1-10.
  // Solo necesitamos crear alias de las lecciones 2-5, 6-10... etc.
  for (int tabla = 1; tabla <= 10; tabla++) {
    final leccionBase = tabla; // en los datos, tabla K = lección K
    final datosBase = mapa[leccionBase] ?? [];
    final leccionInicio = (tabla - 1) * 5 + 1;

    for (int offset = 0; offset < 5; offset++) {
      final leccionId = leccionInicio + offset;
      if (!mapa.containsKey(leccionId)) {
        mapa[leccionId] = datosBase;
      }
    }
  }
  return mapa;
}
