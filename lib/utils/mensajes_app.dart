import 'dart:math';

// ==========================================================================
// MENSAJES POSITIVOS Y AMIGABLES
// "La app nunca castiga, siempre acompaña"
// ==========================================================================

class MensajesApp {
  static final _aleatorio = Random();

  // Mensajes de Éxito (Variados para frescura)
  static const List<String> exitos = [
    "¡Perfecto! 🎉",
    "¡Increíble! ⭐",
    "¡Genial! 🌟",
    "¡Lo lograste! 💪",
    "¡Excelente! 🚀",
    "¡Muy bien! ✨",
    "¡Fantástico! 💫",
  ];

  // Mensajes de Error (Siempre gentiles y alentadores)
  static const List<String> errores = [
    "Casi 😊 Intenta otra vez",
    "No pasa nada, sigamos 💪",
    "¡Buen intento! Prueba de nuevo",
    "Cada intento suma 💚",
    "Ya casi lo tienes 🌟",
    "Vamos otra vez 🚀",
  ];

  // Ánimo
  static const List<String> animo = [
    "¡Vas muy bien!",
    "Sigue así 🔥",
    "¡Excelente progreso!",
    "¡Cada día mejor!",
    "Lo estás haciendo genial",
    "Un paso más 🚀",
  ];

  // Mensajes de Bienvenida
  static const List<String> bienvenida = [
    "¡Qué bueno verte! 😊",
    "¡Hola de nuevo! 👋",
    "¡Listo para aprender! 🌟",
    "Sigamos donde lo dejaste",
  ];

  // Mensajes de Completado
  static const List<String> completado = [
    "¡Lección completada! 🎉",
    "¡Lo conseguiste! ⭐",
    "¡Excelente trabajo! 💪",
    "¡Sigue brillando! ✨",
  ];

  // Métodos Helper
  static String exitoAleatorio() => exitos[_aleatorio.nextInt(exitos.length)];
  static String errorAleatorio() => errores[_aleatorio.nextInt(errores.length)];
  static String animoAleatorio() => animo[_aleatorio.nextInt(animo.length)];
  static String bienvenidaAleatoria() =>
      bienvenida[_aleatorio.nextInt(bienvenida.length)];
  static String completadoAleatorio() =>
      completado[_aleatorio.nextInt(completado.length)];
}
