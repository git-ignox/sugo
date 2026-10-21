import 'datos_ejercicios.dart'; // Import for EjercicioModelo

// División: Ejercicios organizados por dígitos del dividendo
// Todas las divisiones son exactas (sin residuo)
// a = dividendo, b = divisor, resultado = cociente
// a ÷ b = resultado (donde a = b × resultado)
final Map<int, List<EjercicioModelo>> repositorioDivision = {
  // Lección 1: Divisiones simples (1 dígito ÷ 1 dígito)
  1: [
    const EjercicioModelo(
        id: 1, a: 2, b: 1, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 2, a: 4, b: 2, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 3, a: 6, b: 2, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 4, a: 6, b: 3, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 5, a: 8, b: 2, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 6, a: 8, b: 4, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 7, a: 9, b: 3, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 8, a: 4, b: 1, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 9, a: 5, b: 1, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 10, a: 6, b: 1, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 11, a: 3, b: 1, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 12, a: 4, b: 4, resultado: 1, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 13, a: 5, b: 5, resultado: 1, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 14, a: 6, b: 6, resultado: 1, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 15, a: 7, b: 7, resultado: 1, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 16, a: 8, b: 8, resultado: 1, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 17, a: 9, b: 9, resultado: 1, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 18, a: 7, b: 1, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 19, a: 8, b: 1, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 20, a: 9, b: 1, resultado: 9, esOpcionMultiple: false),
  ],

  // Lección 2: Divisiones con tabla del 2
  2: [
    const EjercicioModelo(
        id: 21, a: 2, b: 2, resultado: 1, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 22, a: 4, b: 2, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 23, a: 6, b: 2, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 24, a: 8, b: 2, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 25, a: 10, b: 2, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 26, a: 12, b: 2, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 27, a: 14, b: 2, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 28, a: 16, b: 2, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 29, a: 18, b: 2, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 30, a: 20, b: 2, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 31, a: 10, b: 5, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 32, a: 12, b: 6, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 33, a: 14, b: 7, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 34, a: 16, b: 8, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 35, a: 18, b: 9, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 36, a: 20, b: 10, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 37, a: 4, b: 1, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 38, a: 6, b: 1, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 39, a: 8, b: 1, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 40, a: 10, b: 1, resultado: 10, esOpcionMultiple: false),
  ],

  // Lección 3: Divisiones con tabla del 3
  3: [
    const EjercicioModelo(
        id: 41, a: 3, b: 3, resultado: 1, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 42, a: 6, b: 3, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 43, a: 9, b: 3, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 44, a: 12, b: 3, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 45, a: 15, b: 3, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 46, a: 18, b: 3, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 47, a: 21, b: 3, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 48, a: 24, b: 3, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 49, a: 27, b: 3, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 50, a: 30, b: 3, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 51, a: 12, b: 4, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 52, a: 15, b: 5, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 53, a: 18, b: 6, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 54, a: 21, b: 7, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 55, a: 24, b: 8, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 56, a: 27, b: 9, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 57, a: 30, b: 10, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 58, a: 9, b: 1, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 59, a: 12, b: 1, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 60, a: 15, b: 1, resultado: 15, esOpcionMultiple: false),
  ],

  // Lección 4: Divisiones con tabla del 4
  4: [
    const EjercicioModelo(
        id: 61, a: 4, b: 4, resultado: 1, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 62, a: 8, b: 4, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 63, a: 12, b: 4, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 64, a: 16, b: 4, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 65, a: 20, b: 4, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 66, a: 24, b: 4, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 67, a: 28, b: 4, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 68, a: 32, b: 4, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 69, a: 36, b: 4, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 70, a: 40, b: 4, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 71, a: 16, b: 2, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 72, a: 20, b: 5, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 73, a: 24, b: 6, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 74, a: 28, b: 7, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 75, a: 32, b: 8, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 76, a: 36, b: 9, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 77, a: 40, b: 10, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 78, a: 8, b: 1, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 79, a: 16, b: 1, resultado: 16, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 80, a: 24, b: 1, resultado: 24, esOpcionMultiple: false),
  ],

  // Lección 5: Divisiones con tabla del 5
  5: [
    const EjercicioModelo(
        id: 81, a: 5, b: 5, resultado: 1, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 82, a: 10, b: 5, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 83, a: 15, b: 5, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 84, a: 20, b: 5, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 85, a: 25, b: 5, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 86, a: 30, b: 5, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 87, a: 35, b: 5, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 88, a: 40, b: 5, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 89, a: 45, b: 5, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 90, a: 50, b: 5, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 91, a: 25, b: 1, resultado: 25, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 92, a: 30, b: 6, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 93, a: 35, b: 7, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 94, a: 40, b: 8, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 95, a: 45, b: 9, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 96, a: 50, b: 10, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 97, a: 10, b: 2, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 98, a: 15, b: 3, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 99, a: 20, b: 4, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 100, a: 50, b: 1, resultado: 50, esOpcionMultiple: false),
  ],

  // Lección 6: Divisiones con tabla del 6
  6: [
    const EjercicioModelo(
        id: 101, a: 6, b: 6, resultado: 1, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 102, a: 12, b: 6, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 103, a: 18, b: 6, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 104, a: 24, b: 6, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 105, a: 30, b: 6, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 106, a: 36, b: 6, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 107, a: 42, b: 6, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 108, a: 48, b: 6, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 109, a: 54, b: 6, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 110, a: 60, b: 6, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 111, a: 36, b: 4, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 112, a: 42, b: 7, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 113, a: 48, b: 8, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 114, a: 54, b: 9, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 115, a: 60, b: 10, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 116, a: 12, b: 2, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 117, a: 18, b: 3, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 118, a: 24, b: 4, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 119, a: 30, b: 5, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 120, a: 60, b: 1, resultado: 60, esOpcionMultiple: false),
  ],

  // Lección 7: Divisiones con tabla del 7
  7: [
    const EjercicioModelo(
        id: 121, a: 7, b: 7, resultado: 1, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 122, a: 14, b: 7, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 123, a: 21, b: 7, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 124, a: 28, b: 7, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 125, a: 35, b: 7, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 126, a: 42, b: 7, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 127, a: 49, b: 7, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 128, a: 56, b: 7, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 129, a: 63, b: 7, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 130, a: 70, b: 7, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 131, a: 49, b: 1, resultado: 49, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 132, a: 56, b: 8, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 133, a: 63, b: 9, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 134, a: 70, b: 10, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 135, a: 14, b: 2, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 136, a: 21, b: 3, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 137, a: 28, b: 4, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 138, a: 35, b: 5, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 139, a: 42, b: 6, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 140, a: 70, b: 1, resultado: 70, esOpcionMultiple: false),
  ],

  // Lección 8: Divisiones con tabla del 8
  8: [
    const EjercicioModelo(
        id: 141, a: 8, b: 8, resultado: 1, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 142, a: 16, b: 8, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 143, a: 24, b: 8, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 144, a: 32, b: 8, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 145, a: 40, b: 8, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 146, a: 48, b: 8, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 147, a: 56, b: 8, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 148, a: 64, b: 8, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 149, a: 72, b: 8, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 150, a: 80, b: 8, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 151, a: 64, b: 1, resultado: 64, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 152, a: 72, b: 9, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 153, a: 80, b: 10, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 154, a: 16, b: 2, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 155, a: 24, b: 3, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 156, a: 32, b: 4, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 157, a: 40, b: 5, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 158, a: 48, b: 6, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 159, a: 56, b: 7, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 160, a: 80, b: 1, resultado: 80, esOpcionMultiple: false),
  ],

  // Lección 9: Divisiones con tabla del 9
  9: [
    const EjercicioModelo(
        id: 161, a: 9, b: 9, resultado: 1, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 162, a: 18, b: 9, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 163, a: 27, b: 9, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 164, a: 36, b: 9, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 165, a: 45, b: 9, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 166, a: 54, b: 9, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 167, a: 63, b: 9, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 168, a: 72, b: 9, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 169, a: 81, b: 9, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 170, a: 90, b: 9, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 171, a: 81, b: 1, resultado: 81, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 172, a: 90, b: 10, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 173, a: 18, b: 2, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 174, a: 27, b: 3, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 175, a: 36, b: 4, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 176, a: 45, b: 5, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 177, a: 54, b: 6, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 178, a: 63, b: 7, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 179, a: 72, b: 8, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 180, a: 90, b: 1, resultado: 90, esOpcionMultiple: false),
  ],

  // Lección 10: Divisiones con tabla del 10
  10: [
    const EjercicioModelo(
        id: 181, a: 10, b: 10, resultado: 1, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 182, a: 20, b: 10, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 183, a: 30, b: 10, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 184, a: 40, b: 10, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 185, a: 50, b: 10, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 186, a: 60, b: 10, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 187, a: 70, b: 10, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 188, a: 80, b: 10, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 189, a: 90, b: 10, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 190, a: 100, b: 10, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 191, a: 100, b: 1, resultado: 100, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 192, a: 100, b: 2, resultado: 50, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 193, a: 100, b: 4, resultado: 25, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 194, a: 100, b: 5, resultado: 20, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 195, a: 100, b: 20, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 196, a: 100, b: 25, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 197, a: 100, b: 50, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 198, a: 100, b: 100, resultado: 1, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 199, a: 20, b: 2, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 200, a: 50, b: 5, resultado: 10, esOpcionMultiple: false),
  ],

  // Lección 11: Divisiones 2 dígitos ÷ 1 dígito (exactas)
  11: [
    const EjercicioModelo(
        id: 201, a: 12, b: 2, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 202, a: 15, b: 3, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 203, a: 16, b: 4, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 204, a: 20, b: 5, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 205, a: 24, b: 6, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 206, a: 28, b: 7, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 207, a: 32, b: 8, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 208, a: 36, b: 9, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 209, a: 18, b: 2, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 210, a: 21, b: 3, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 211, a: 25, b: 5, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 212, a: 30, b: 6, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 213, a: 35, b: 7, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 214, a: 40, b: 8, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 215, a: 45, b: 9, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 216, a: 42, b: 6, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 217, a: 48, b: 8, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 218, a: 54, b: 9, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 219, a: 56, b: 7, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 220, a: 63, b: 9, resultado: 7, esOpcionMultiple: false),
  ],

  // Lección 12: Divisiones 2 dígitos ÷ 1 dígito (avanzado)
  12: [
    const EjercicioModelo(
        id: 221, a: 64, b: 8, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 222, a: 72, b: 8, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 223, a: 81, b: 9, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 224, a: 49, b: 7, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 225, a: 66, b: 6, resultado: 11, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 226, a: 77, b: 7, resultado: 11, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 227, a: 88, b: 8, resultado: 11, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 228, a: 99, b: 9, resultado: 11, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 229, a: 84, b: 7, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 230, a: 96, b: 8, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 231, a: 72, b: 6, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 232, a: 60, b: 5, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 233, a: 78, b: 6, resultado: 13, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 234, a: 91, b: 7, resultado: 13, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 235, a: 84, b: 6, resultado: 14, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 236, a: 98, b: 7, resultado: 14, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 237, a: 90, b: 6, resultado: 15, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 238, a: 96, b: 6, resultado: 16, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 239, a: 85, b: 5, resultado: 17, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 240, a: 90, b: 5, resultado: 18, esOpcionMultiple: false),
  ],

  // Lección 13: Divisiones 3 dígitos ÷ 1 dígito (exactas)
  13: [
    const EjercicioModelo(
        id: 241, a: 100, b: 2, resultado: 50, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 242, a: 120, b: 3, resultado: 40, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 243, a: 144, b: 4, resultado: 36, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 244, a: 150, b: 5, resultado: 30, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 245, a: 180, b: 6, resultado: 30, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 246, a: 210, b: 7, resultado: 30, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 247, a: 240, b: 8, resultado: 30, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 248, a: 270, b: 9, resultado: 30, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 249, a: 200, b: 4, resultado: 50, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 250, a: 250, b: 5, resultado: 50, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 251, a: 300, b: 6, resultado: 50, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 252, a: 350, b: 7, resultado: 50, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 253, a: 400, b: 8, resultado: 50, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 254, a: 450, b: 9, resultado: 50, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 255, a: 126, b: 2, resultado: 63, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 256, a: 135, b: 3, resultado: 45, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 257, a: 156, b: 4, resultado: 39, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 258, a: 175, b: 5, resultado: 35, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 259, a: 192, b: 6, resultado: 32, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 260, a: 224, b: 7, resultado: 32, esOpcionMultiple: true),
  ],

  // Lección 14: Divisiones 3 dígitos ÷ 1 dígito (más avanzado)
  14: [
    const EjercicioModelo(
        id: 261, a: 256, b: 8, resultado: 32, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 262, a: 288, b: 9, resultado: 32, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 263, a: 324, b: 4, resultado: 81, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 264, a: 375, b: 5, resultado: 75, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 265, a: 432, b: 6, resultado: 72, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 266, a: 490, b: 7, resultado: 70, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 267, a: 512, b: 8, resultado: 64, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 268, a: 567, b: 9, resultado: 63, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 269, a: 468, b: 4, resultado: 117, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 270, a: 495, b: 5, resultado: 99, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 271, a: 504, b: 6, resultado: 84, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 272, a: 539, b: 7, resultado: 77, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 273, a: 576, b: 8, resultado: 72, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 274, a: 612, b: 9, resultado: 68, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 275, a: 728, b: 8, resultado: 91, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 276, a: 756, b: 9, resultado: 84, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 277, a: 812, b: 4, resultado: 203, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 278, a: 855, b: 5, resultado: 171, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 279, a: 882, b: 6, resultado: 147, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 280, a: 924, b: 7, resultado: 132, esOpcionMultiple: true),
  ],

  // Lección 15: Divisiones 3 dígitos ÷ 2 dígitos (exactas)
  15: [
    const EjercicioModelo(
        id: 281, a: 100, b: 10, resultado: 10, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 282, a: 120, b: 12, resultado: 10, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 283, a: 132, b: 11, resultado: 12, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 284, a: 144, b: 12, resultado: 12, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 285, a: 150, b: 15, resultado: 10, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 286, a: 180, b: 18, resultado: 10, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 287, a: 200, b: 20, resultado: 10, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 288, a: 225, b: 15, resultado: 15, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 289, a: 252, b: 12, resultado: 21, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 290, a: 275, b: 11, resultado: 25, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 291, a: 300, b: 15, resultado: 20, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 292, a: 325, b: 13, resultado: 25, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 293, a: 360, b: 18, resultado: 20, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 294, a: 400, b: 16, resultado: 25, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 295, a: 420, b: 14, resultado: 30, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 296, a: 450, b: 15, resultado: 30, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 297, a: 480, b: 16, resultado: 30, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 298, a: 500, b: 20, resultado: 25, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 299, a: 528, b: 22, resultado: 24, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 300, a: 576, b: 24, resultado: 24, esOpcionMultiple: true),
  ],

  // Lección 16: Divisiones 4 dígitos ÷ 1 dígito (exactas)
  16: [
    const EjercicioModelo(
        id: 301, a: 1000, b: 2, resultado: 500, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 302, a: 1200, b: 3, resultado: 400, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 303, a: 1600, b: 4, resultado: 400, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 304, a: 2000, b: 5, resultado: 400, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 305, a: 2400, b: 6, resultado: 400, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 306, a: 2800, b: 7, resultado: 400, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 307, a: 3200, b: 8, resultado: 400, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 308, a: 3600, b: 9, resultado: 400, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 309, a: 1248, b: 4, resultado: 312, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 310, a: 1575, b: 5, resultado: 315, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 311, a: 1836, b: 6, resultado: 306, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 312, a: 2142, b: 7, resultado: 306, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 313, a: 2448, b: 8, resultado: 306, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 314, a: 2754, b: 9, resultado: 306, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 315, a: 4284, b: 4, resultado: 1071, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 316, a: 5355, b: 5, resultado: 1071, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 317, a: 6426, b: 6, resultado: 1071, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 318, a: 7497, b: 7, resultado: 1071, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 319, a: 8568, b: 8, resultado: 1071, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 320, a: 9639, b: 9, resultado: 1071, esOpcionMultiple: true),
  ],

  // Lección 17: Divisiones con Residuo (COMPLEJAS)
  // Se mostrarán con el formato de galera vertical
  17: [
    const EjercicioModelo(
        id: 321, a: 27, b: 5, resultado: 5, esOpcionMultiple: false), // R: 2
    const EjercicioModelo(
        id: 322, a: 13, b: 4, resultado: 3, esOpcionMultiple: false), // R: 1
    const EjercicioModelo(
        id: 323, a: 22, b: 3, resultado: 7, esOpcionMultiple: false), // R: 1
    const EjercicioModelo(
        id: 324, a: 38, b: 6, resultado: 6, esOpcionMultiple: false), // R: 2
    const EjercicioModelo(
        id: 325, a: 45, b: 7, resultado: 6, esOpcionMultiple: false), // R: 3
    const EjercicioModelo(
        id: 326, a: 50, b: 8, resultado: 6, esOpcionMultiple: false), // R: 2
    const EjercicioModelo(
        id: 327, a: 65, b: 9, resultado: 7, esOpcionMultiple: false), // R: 2
    const EjercicioModelo(
        id: 328, a: 83, b: 9, resultado: 9, esOpcionMultiple: false), // R: 2
    const EjercicioModelo(
        id: 329, a: 29, b: 4, resultado: 7, esOpcionMultiple: false), // R: 1
    const EjercicioModelo(
        id: 330, a: 17, b: 2, resultado: 8, esOpcionMultiple: false), // R: 1
    const EjercicioModelo(
        id: 331, a: 11, b: 3, resultado: 3, esOpcionMultiple: false), // R: 2
    const EjercicioModelo(
        id: 332, a: 26, b: 5, resultado: 5, esOpcionMultiple: false), // R: 1
    const EjercicioModelo(
        id: 333, a: 34, b: 4, resultado: 8, esOpcionMultiple: false), // R: 2
    const EjercicioModelo(
        id: 334, a: 58, b: 6, resultado: 9, esOpcionMultiple: false), // R: 4
    const EjercicioModelo(
        id: 335, a: 75, b: 8, resultado: 9, esOpcionMultiple: false), // R: 3
    const EjercicioModelo(
        id: 336, a: 95, b: 10, resultado: 9, esOpcionMultiple: false), // R: 5
    const EjercicioModelo(
        id: 337, a: 31, b: 3, resultado: 10, esOpcionMultiple: false), // R: 1
    const EjercicioModelo(
        id: 338, a: 44, b: 5, resultado: 8, esOpcionMultiple: false), // R: 4
    const EjercicioModelo(
        id: 339, a: 53, b: 7, resultado: 7, esOpcionMultiple: false), // R: 4
    const EjercicioModelo(
        id: 340, a: 88, b: 9, resultado: 9, esOpcionMultiple: false), // R: 7
  ],
};
