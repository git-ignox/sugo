import 'package:flutter/material.dart';

// TOKENS DE DISEÑO
class TokensDiseno {
  // Bordes Redondeados (Consistencia Visual)
  static const double radioXS   = 8.0;
  static const double radioS    = 12.0;
  static const double radioM    = 20.0;
  static const double radioL    = 28.0;
  static const double radioXL   = 36.0;
  static const double radioPildora = 999.0;

  // Espaciado
  static const double espacioXS  = 4.0;
  static const double espacioS   = 8.0;
  static const double espacioM   = 16.0;
  static const double espacioL   = 24.0;
  static const double espacioXL  = 32.0;
  static const double espacioXXL = 48.0;

  // Duración de Animaciones
  static const Duration animRapida  = Duration(milliseconds: 150);
  static const Duration animNormal  = Duration(milliseconds: 300);
  static const Duration animSuave   = Duration(milliseconds: 500);
}

// PALETA DE COLORES
class ColoresApp {
  
  // Fondos (Grises Fríos)
  static const Color fondoClaro   = Color(0xFFF5F7FA);  // Gris claro frío
  static const Color fondoCrema   = Color(0xFFECEFF4);  // Gris azulado
  static const Color fondoOscuro  = Color(0xFF1A1D23);  // Pizarra oscuro
  static const Color azulOscuro   = Color(0xFF1899D6);  // Azul oscuro (Sombra)
  
  // Acciones (Suave, Amigable)
  static const Color verdeExito     = Color(0xFF58CC02);  // Verde Duolingo
  static const Color azulPrimario   = Color(0xFF2BB0F7);  // Azul suave
  static const Color amarilloAtencion = Color(0xFFFFC800); // Amarillo brillante
  static const Color rojoSuave      = Color(0xFFFF4B4B);  // Rojo gentil
  
  // Acento (Solo momentos de alegría)
  static const Color moradoAcento   = Color(0xFFB38BFA);  // Morado celebración
  
  // Estados
  static const Color bloqueado    = Color(0xFFAFAFAF);
  static const Color completado   = Color(0xFF58CC02);
  static const Color actual       = Color(0xFF2BB0F7);
  
  // Texto (Grises Neutros)
  static const Color textoOscuro      = Color(0xFF2C3036);
  static const Color textoMedio       = Color(0xFF6B7280);
  static const Color textoClaro       = Color(0xFF9CA3AF);
  static const Color textoBlanco      = Color(0xFFFFFFFF);
  
  // Bordes y Sombras
  static const Color bordeClaro   = Color(0xFFD1D5DB);
  static const Color bordeOscuro  = Color(0xFF374151);
  static const Color sombraClara  = Color(0x10000000);  // 6% negro
  static const Color sombraMedia  = Color(0x1A000000);  // 10% negro

  // COLORES SEMÁNTICOS
  static Color colorExito(BuildContext context) => verdeExito;
  static Color colorPeligro(BuildContext context) => rojoSuave;
  static Color colorAdvertencia(BuildContext context) => amarilloAtencion;
  static Color colorInfo(BuildContext context) => azulPrimario;

  // HELPERS DE TEMA
  static bool esModoOscuro(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color fondo(BuildContext context) =>
      esModoOscuro(context) ? fondoOscuro : fondoClaro;

  static Color tarjeta(BuildContext context) =>
      esModoOscuro(context) ? const Color(0xFF202F36) : Colors.white;

  static Color texto(BuildContext context) =>
      esModoOscuro(context) ? const Color(0xFFE5E5E5) : textoOscuro;

  static Color textoSecundario(BuildContext context) =>
      esModoOscuro(context) ? const Color(0xFFAFAFAF) : textoMedio;

  static Color borde(BuildContext context) =>
      esModoOscuro(context) ? bordeOscuro : bordeClaro;

  // PROPIEDADES DE COMPATIBILIDAD
  static const String fuentePrincipal = TipografiaApp.fuente;
  static const Color accionPrincipal = azulPrimario;
  static const Color accionSombra = Color(0xFF1899D6);
  static const Color exito = verdeExito;
  static const Color exitoSombra = Color(0xFF46A302);
  static const Color error = rojoSuave;
  static const Color atencion = amarilloAtencion;
  
  static const Color tarjetaColor = Colors.white;
  static const Color tarjetaColorOscuro = Color(0xFF202F36);
  static const Color colorFondoClaro = fondoClaro;
  static const Color colorFondoOscuro = fondoOscuro;
  
  static const Color textoPrincipalClaro = textoOscuro;
  static const Color textoPrincipalOscuro = Color(0xFFE5E5E5);
  static const Color textoSecundarioClaro = textoMedio;
  static const Color textoSecundarioOscuro = textoClaro;
  
  // Paletas de Temas
  static const Map<String, Map<String, Color>> paletas = {
    'Clásico': {'fondoClaro': Color(0xFFF5F7FA), 'fondoOscuro': fondoOscuro},
    'Océano': {'fondoClaro': Color(0xFFE3F2FD), 'fondoOscuro': Color(0xFF0D1B2A)},
    'Pizarra': {'fondoClaro': Color(0xFFE8EAF6), 'fondoOscuro': Color(0xFF1E2024)},
    'Grafito': {'fondoClaro': Color(0xFFECEFF1), 'fondoOscuro': Color(0xFF212529)},
  };
}

// TIPOGRAFÍA
class TipografiaApp {
  static const String fuente = 'Comic Sans MS'; // Se actualizará a DIN Round
  
  // Pesos de Fuente
  static const FontWeight pesoTitulo  = FontWeight.w700;
  static const FontWeight pesoMedio   = FontWeight.w500;
  static const FontWeight pesoNormal  = FontWeight.w400;
  
  // Altura de Línea
  static const double alturaLinea       = 1.5;
  static const double alturaLineaTitulo = 1.4;

  // Estilos de Texto (Responsivos)
  static TextStyle displayGrande(BuildContext context) => TextStyle(
    fontFamily: fuente,
    fontSize: 32,
    fontWeight: pesoTitulo,
    height: alturaLineaTitulo,
    color: ColoresApp.texto(context),
  );

  static const String fuentePrincipal = fuente;
  
  static TextStyle displayMediano(BuildContext context) => TextStyle(
    fontFamily: fuente,
    fontSize: 24,
    fontWeight: pesoTitulo,
    height: alturaLineaTitulo,
    color: ColoresApp.texto(context),
  );

  static TextStyle tituloGrande(BuildContext context) => TextStyle(
    fontFamily: fuente,
    fontSize: 20,
    fontWeight: pesoMedio,
    height: alturaLinea,
    color: ColoresApp.texto(context),
  );

  static TextStyle cuerpoGrande(BuildContext context) => TextStyle(
    fontFamily: fuente,
    fontSize: 16,
    fontWeight: pesoNormal,
    height: alturaLinea,
    color: ColoresApp.texto(context),
  );

  static TextStyle cuerpoMedio(BuildContext context) => TextStyle(
    fontFamily: fuente,
    fontSize: 14,
    fontWeight: pesoNormal,
    height: alturaLinea,
    color: ColoresApp.textoSecundario(context),
  );

  static TextStyle etiquetaGrande(BuildContext context) => TextStyle(
    fontFamily: fuente,
    fontSize: 14,
    fontWeight: pesoMedio,
    height: 1.2,
    letterSpacing: 0.5,
    color: ColoresApp.texto(context),
  );

  static TextStyle etiquetaPequena(BuildContext context) => TextStyle(
    fontFamily: fuente,
    fontSize: 12,
    fontWeight: pesoMedio,
    height: 1.2,
    letterSpacing: 0.5,
    color: ColoresApp.textoSecundario(context),
  );
}

// SOMBRAS
class SombrasApp {
  // Sombra suave para tarjetas
  static List<BoxShadow> suave = [
    const BoxShadow(
      color: ColoresApp.sombraClara,
      offset: Offset(0, 2),
      blurRadius: 8,
      spreadRadius: 0,
    ),
  ];

  // Sombra media para elementos elevados
  static List<BoxShadow> medio = [
    const BoxShadow(
      color: ColoresApp.sombraMedia,
      offset: Offset(0, 4),
      blurRadius: 16,
      spreadRadius: 0,
    ),
  ];

  // Sombra fuerte para modales
  static List<BoxShadow> fuerte = [
    const BoxShadow(
      color: ColoresApp.sombraMedia,
      offset: Offset(0, 8),
      blurRadius: 24,
      spreadRadius: 0,
    ),
  ];
}

// CONFIGURACIÓN DE TEMA (THEME DATA)
class TemaApp { 
  static ThemeData get temaClaro => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: ColoresApp.fondoClaro,
    fontFamily: TipografiaApp.fuente,
    colorScheme: const ColorScheme.light(
      primary: ColoresApp.azulPrimario,
      secondary: ColoresApp.verdeExito,
      error: ColoresApp.rojoSuave,
      surface: Colors.white,
      onPrimary: Colors.white,
      onSurface: ColoresApp.textoOscuro,
    ),
  );

  static ThemeData get temaOscuro => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: ColoresApp.fondoOscuro,
    fontFamily: TipografiaApp.fuente,
    colorScheme: const ColorScheme.dark(
      primary: ColoresApp.azulPrimario,
      secondary: ColoresApp.verdeExito,
      error: ColoresApp.rojoSuave,
      surface: Color(0xFF202F36),
      onPrimary: Colors.white,
      onSurface: Color(0xFFE5E5E5),
    ),
  );
}
