import 'package:flutter/material.dart';

class ThemeManager {
  // Estado Global Simple para Flame
  static bool isDarkMode = false;

  // ── Paletas de Cielo/Fondo ──
  static const Color bgLightTop = Color(0xFF4FC3F7); // Light Blue 300
  static const Color bgLightBot = Color(0xFFE1F5FE); // Light Blue 50

  static const Color bgDarkTop = Color(0xFF01063B);
  static const Color bgDarkBot = Color(0xFF0D1B6E);

  // ── Colores de UI ──
  static Color get principalTexto =>
      isDarkMode ? Colors.white : const Color(0xFF1E293B); // Slate 800
  static Color get tarjetaFondo =>
      isDarkMode ? const Color(0xFF131A33) : Colors.white;
}
