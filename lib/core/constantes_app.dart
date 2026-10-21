// CONSTANTES GLOBALES DE PROGRESIÓN
// Cambiar aquí afecta toda la lógica sin romper nada.

// ── SUMA / RESTA ──────────────────────────────────────────────
const int kLeccionesPorModulo     = 10;
const int kModulosSumaResta       = 50;
const int kMaxLeccionesSuma       = 500; // kLeccionesPorModulo * kModulosSumaResta
const int kMaxLeccionesResta      = 500;

// ── MULTIPLICACIÓN ────────────────────────────────────────────
const int kLeccionesMultPorModulo = 10;
const int kModulosMult            = 50;
const int kMaxLeccionesMultBase   = 500;  // tablas 1-10 (5 lecciones × 10 tablas)
const int kInicioMultMixto        = 501;  // lecciones 51-55: repaso mixto 1-10
const int kFinMultMixto           = 505;
const int kInicioMultAvanzado     = 506;  // lecciones 56+: varias cifras

// ── DIVISIÓN ─────────────────────────────────────────────────
const int kModulosDiv             = 50;
const int kMaxLeccionesDiv        = 500;
// Módulo 4: exactas primero (lec 31-35), residuo desde lec 36
const int kDivInicioResiduo       = 36;
// Módulo 5: exactas (41-45), residuo progresivo (46-50)
const int kDivMod5InicioResiduo   = 46;

// ── FRACCIONES ───────────────────────────────────────────────
// Archivo separado (datos_fracciones.dart).
// Se desbloquea al completar kMaxLeccionesDiv lecciones de División.
const int kMaxLeccionesFracciones = 15;

// ── OPERANDOS ─────────────────────────────────────────────────
const int kMaxOperando            = 99999; // 5 dígitos
