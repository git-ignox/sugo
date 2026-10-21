import 'package:flutter/material.dart';

// ============================================================================
// 🎨 PESTAÑA DE ASSETS (CONFIGURACIÓN ESTÉTICA GLOBAL)
// ============================================================================
// Aquí puedes alterar el frontend y la estética al instante.
// Modifica los valores a continuación para cambiar la apariencia de toda la app.

class AssetsVisuales {
  // ---------------------------------------------------------
  // 🅰️ TIPOGRAFÍA
  // ---------------------------------------------------------
  static const String fuentePrincipal = 'Comic Sans MS'; 

  // ---------------------------------------------------------
  // ⏱️ VELOCIDAD DE ANIMACIÓN
  // ---------------------------------------------------------
  static const int animacionRapidaMs = 150;
  static const int animacionNormalMs = 300;
  static const int animacionLentaMs = 500;

  // ---------------------------------------------------------
  // 🖼️ FONDO Y TARJETAS
  // ---------------------------------------------------------
  static const Color fondoClaro = Color(0xFFF5F7FA); // Gris claro frío
  static const Color fondoOscuro = Color(0xFF1A1D23); // Pizarra oscuro
  static const Color tarjetaClara = Colors.white;
  static const Color tarjetaOscura = Color(0xFF202F36);

  // ---------------------------------------------------------
  // 🔘 BOTONES DE LECCIÓN Y ESTADOS
  // ---------------------------------------------------------
  static const Color botonCompletado = Color(0xFF58CC02); // Verde estilo Duolingo
  static const Color botonActual = Color(0xFF2BB0F7);     // Azul suave
  static const Color botonBloqueado = Color(0xFFAFAFAF);  // Gris neutro

  // ---------------------------------------------------------
  // 💥 COLORES DE ACCIÓN Y ALERTAS
  // ---------------------------------------------------------
  static const Color advertencia = Color(0xFFFFC800); // Amarillo brillante
  static const Color error = Color(0xFFFF4B4B);       // Rojo gentil
  static const Color acento = Color(0xFFB38BFA);      // Morado celebración
  
  // ---------------------------------------------------------
  // 📏 TAMAÑOS Y BORDES REDONDEADOS
  // ---------------------------------------------------------
  static const double bordePequeno = 8.0;
  static const double bordeNormal = 16.0;
  static const double bordeGrande = 24.0;
  static const double bordePildora = 999.0;

  // ---------------------------------------------------------
  // 📝 COLORES DE TEXTO
  // ---------------------------------------------------------
  static const Color textoOscuro = Color(0xFF2C3036);
  static const Color textoMedio = Color(0xFF6B7280);
  static const Color textoClaro = Color(0xFF9CA3AF);
  static const Color textoBlanco = Color(0xFFFFFFFF);

  // ---------------------------------------------------------
  // 📏 ESPACIADOS (MÁRGENES Y PADDINGS)
  // ---------------------------------------------------------
  static const double espacioMuyPequeno = 4.0;
  static const double espacioPequeno = 8.0;
  static const double espacioNormal = 16.0;
  static const double espacioGrande = 24.0;
  static const double espacioMuyGrande = 32.0;
  static const double espacioExtraGrande = 48.0;

  // ---------------------------------------------------------
  // 🔠 TAMAÑOS DE TEXTO
  // ---------------------------------------------------------
  static const double tamanoDisplayGrande = 32.0;
  static const double tamanoDisplayMediano = 24.0;
  static const double tamanoTitulo = 20.0;
  static const double tamanoCuerpo = 16.0;
  static const double tamanoCuerpoPequeno = 14.0;
  static const double tamanoEtiqueta = 12.0;

  // ---------------------------------------------------------
  // ☁️ SOMBRAS
  // ---------------------------------------------------------
  static const double opacidadSombraSuave = 0.06; // 6%
  static const double opacidadSombraMedia = 0.10; // 10%
  static const Color colorBaseSombra = Colors.black;
}

// ============================================================================
// ⚙️ IMPLEMENTACIÓN INTERNA (NO ES NECESARIO MODIFICAR AQUÍ)
// ============================================================================
// Estas clases conectan tus "AssetsVisuales" con el resto de la aplicación
// para que no haya errores de código en otros archivos.

// TOKENS DE DISEÑO
class TokensDiseno {
  // Bordes Redondeados (Consistencia Visual)
  static const double radioXS = AssetsVisuales.bordePequeno;
  static const double radioS = 12.0;
  static const double radioM = AssetsVisuales.bordeNormal;
  static const double radioL = AssetsVisuales.bordeGrande;
  static const double radioXL = 36.0;
  static const double radioPildora = AssetsVisuales.bordePildora;

  // Espaciado
  static const double espacioXS = AssetsVisuales.espacioMuyPequeno;
  static const double espacioS = AssetsVisuales.espacioPequeno;
  static const double espacioM = AssetsVisuales.espacioNormal;
  static const double espacioL = AssetsVisuales.espacioGrande;
  static const double espacioXL = AssetsVisuales.espacioMuyGrande;
  static const double espacioXXL = AssetsVisuales.espacioExtraGrande;

  // Duración de Animaciones
  static const Duration animRapida = Duration(milliseconds: AssetsVisuales.animacionRapidaMs);
  static const Duration animNormal = Duration(milliseconds: AssetsVisuales.animacionNormalMs);
  static const Duration animSuave = Duration(milliseconds: AssetsVisuales.animacionLentaMs);
}

// PALETA DE COLORES
class ColoresApp {
  // Fondos
  static const Color fondoClaro = AssetsVisuales.fondoClaro; 
  static const Color fondoCrema = Color(0xFFECEFF4); 
  static const Color fondoOscuro = AssetsVisuales.fondoOscuro; 
  static const Color azulOscuro = Color(0xFF1899D6); 

  // Acciones
  static const Color verdeExito = AssetsVisuales.botonCompletado; 
  static const Color azulPrimario = AssetsVisuales.botonActual; 
  static const Color amarilloAtencion = AssetsVisuales.advertencia; 
  static const Color rojoSuave = AssetsVisuales.error; 

  // Acento
  static const Color moradoAcento = AssetsVisuales.acento; 

  // Estados
  static const Color bloqueado = AssetsVisuales.botonBloqueado;
  static const Color completado = AssetsVisuales.botonCompletado;
  static const Color actual = AssetsVisuales.botonActual;

  // Texto
  static const Color textoOscuro = AssetsVisuales.textoOscuro;
  static const Color textoMedio = AssetsVisuales.textoMedio;
  static const Color textoClaro = AssetsVisuales.textoClaro;
  static const Color textoBlanco = AssetsVisuales.textoBlanco;

  // Bordes y Sombras
  static const Color bordeClaro = Color(0xFFD1D5DB);
  static const Color bordeOscuro = Color(0xFF374151);
  static Color sombraClara = AssetsVisuales.colorBaseSombra.withOpacity(AssetsVisuales.opacidadSombraSuave);
  static Color sombraMedia = AssetsVisuales.colorBaseSombra.withOpacity(AssetsVisuales.opacidadSombraMedia);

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
      esModoOscuro(context) ? AssetsVisuales.tarjetaOscura : AssetsVisuales.tarjetaClara;

  static Color texto(BuildContext context) =>
      esModoOscuro(context) ? const Color(0xFFE5E5E5) : textoOscuro;

  static Color textoSecundario(BuildContext context) =>
      esModoOscuro(context) ? const Color(0xFFAFAFAF) : textoMedio;

  static Color borde(BuildContext context) =>
      esModoOscuro(context) ? bordeOscuro : bordeClaro;

  // PROPIEDADES DE COMPATIBILIDAD
  static const String fuentePrincipal = TipografiaApp.fuente;
  static const Color accionPrincipal = azulPrimario;
  static const Color accionSombra = azulOscuro;
  static const Color exito = verdeExito;
  static const Color exitoSombra = Color(0xFF46A302);
  static const Color error = rojoSuave;
  static const Color atencion = amarilloAtencion;

  static const Color tarjetaColor = AssetsVisuales.tarjetaClara;
  static const Color tarjetaColorOscuro = AssetsVisuales.tarjetaOscura;
  static const Color colorFondoClaro = fondoClaro;
  static const Color colorFondoOscuro = fondoOscuro;

  static const Color textoPrincipalClaro = textoOscuro;
  static const Color textoPrincipalOscuro = Color(0xFFE5E5E5);
  static const Color textoSecundarioClaro = textoMedio;
  static const Color textoSecundarioOscuro = textoClaro;

  // Paletas de Temas
  static const Map<String, Map<String, Color>> paletas = {
    'Clásico': {'fondoClaro': AssetsVisuales.fondoClaro, 'fondoOscuro': AssetsVisuales.fondoOscuro},
    'Océano': {
      'fondoClaro': Color(0xFFE3F2FD),
      'fondoOscuro': Color(0xFF0D1B2A)
    },
    'Pizarra': {
      'fondoClaro': Color(0xFFE8EAF6),
      'fondoOscuro': Color(0xFF1E2024)
    },
    'Grafito': {
      'fondoClaro': Color(0xFFECEFF1),
      'fondoOscuro': Color(0xFF212529)
    },
  };
}

// TIPOGRAFÍA
class TipografiaApp {
  static const String fuente = AssetsVisuales.fuentePrincipal; 

  // Pesos de Fuente
  static const FontWeight pesoTitulo = FontWeight.w700;
  static const FontWeight pesoMedio = FontWeight.w500;
  static const FontWeight pesoNormal = FontWeight.w400;

  // Altura de Línea
  static const double alturaLinea = 1.5;
  static const double alturaLineaTitulo = 1.4;

  // Estilos de Texto (Responsivos)
  static TextStyle displayGrande(BuildContext context) => TextStyle(
        fontFamily: fuente,
        fontSize: AssetsVisuales.tamanoDisplayGrande,
        fontWeight: pesoTitulo,
        height: alturaLineaTitulo,
        color: ColoresApp.texto(context),
      );

  static const String fuentePrincipal = fuente;

  static TextStyle displayMediano(BuildContext context) => TextStyle(
        fontFamily: fuente,
        fontSize: AssetsVisuales.tamanoDisplayMediano,
        fontWeight: pesoTitulo,
        height: alturaLineaTitulo,
        color: ColoresApp.texto(context),
      );

  static TextStyle tituloGrande(BuildContext context) => TextStyle(
        fontFamily: fuente,
        fontSize: AssetsVisuales.tamanoTitulo,
        fontWeight: pesoMedio,
        height: alturaLinea,
        color: ColoresApp.texto(context),
      );

  static TextStyle cuerpoGrande(BuildContext context) => TextStyle(
        fontFamily: fuente,
        fontSize: AssetsVisuales.tamanoCuerpo,
        fontWeight: pesoNormal,
        height: alturaLinea,
        color: ColoresApp.texto(context),
      );

  static TextStyle cuerpoMedio(BuildContext context) => TextStyle(
        fontFamily: fuente,
        fontSize: AssetsVisuales.tamanoCuerpoPequeno,
        fontWeight: pesoNormal,
        height: alturaLinea,
        color: ColoresApp.textoSecundario(context),
      );

  static TextStyle etiquetaGrande(BuildContext context) => TextStyle(
        fontFamily: fuente,
        fontSize: AssetsVisuales.tamanoCuerpoPequeno,
        fontWeight: pesoMedio,
        height: 1.2,
        letterSpacing: 0.5,
        color: ColoresApp.texto(context),
      );

  static TextStyle etiquetaPequena(BuildContext context) => TextStyle(
        fontFamily: fuente,
        fontSize: AssetsVisuales.tamanoEtiqueta,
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
    BoxShadow(
      color: ColoresApp.sombraClara,
      offset: const Offset(0, 2),
      blurRadius: 8,
      spreadRadius: 0,
    ),
  ];

  // Sombra media para elementos elevados
  static List<BoxShadow> medio = [
    BoxShadow(
      color: ColoresApp.sombraMedia,
      offset: const Offset(0, 4),
      blurRadius: 16,
      spreadRadius: 0,
    ),
  ];

  // Sombra fuerte para modales
  static List<BoxShadow> fuerte = [
    BoxShadow(
      color: ColoresApp.sombraMedia,
      offset: const Offset(0, 8),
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
