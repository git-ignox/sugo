import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';
// MODELO DE RESULTADO DE ANÁLISIS IA
class ResultadoAnalisis {
  final String tipoError; // ATENCION, PROCEDIMIENTO, CALCULO, DESCONOCIDO
  final String pista;

  ResultadoAnalisis({required this.tipoError, required this.pista});
}

// SERVICIO DE INTELIGENCIA ARTIFICIAL
class ServicioIA {
// GESTIÓN DE API KEY
  static const String _claveApiKey = 'gemini_api_key';

  // POOL DE API KEYS AUXILIARES — se rotan para usar siempre los mejores modelos
  static const List<String> _apiKeysAuxiliares = [
    'AIzaSyDs12JRVOswg5FuhSe_8KWVaKNvMNeUUxQ',
    'AIzaSyDCj8F76vBhdd7u1XpJgkovroz6F9JGd_o',
    'AIzaSyB4pLW-Cy4iTR5_NI1WL_gIrBTbpvObAPA',
    'AIzaSyBLSRflr50oGTZU6i7G4lNgD48ySUgd9Dw',
  ];

  static Future<void> guardarApiKey(String apiKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_claveApiKey, apiKey);
  }

  static Future<String?> obtenerApiKey() async {
    const String miApiKey = 'AIzaSyBfq4YgwW8tMKzrOejvCSyExdWuFVCWDWg';
    if (miApiKey == 'API_KEY_AQUI') return null;
    return miApiKey;
  }

  static Future<bool> tieneApiKey() async {
    final key = await obtenerApiKey();
    return key != null && key != 'API_KEY_AQUI';
  }

// LÓGICA DE ANÁLISIS DE ERRORES
  static Future<ResultadoAnalisis?> analizarError({
    required int a,
    required int b,
    required int resultadoEsperado,
    required String respuestaUsuario,
    required String operacion,
    required int edad,
  }) async {
    final apiKey = await obtenerApiKey();
    if (apiKey == null || apiKey.isEmpty) return null;

    final prompt = '''
Eres un tutor de matemáticas.
Estudiante: $a $operacion $b
Respuesta correcta: $resultadoEsperado
Respuesta estudiante: "$respuestaUsuario"

Clasifica el error:
- ATENCION
- PROCEDIMIENTO
- CALCULO
- OTRO

Da 1 pista corta (máx 10 palabras) y amigable, pero no boba. que le sirva al estudiante de $edad años para resolver el problema

Responde SOLO JSON:
{"tipo": "TIPO", "pista": "pista"}
''';

    // TIER 1: Mejores modelos con la API KEY AUXILIAR (gratuita)
    final modelosPremium = ['gemini-2.5-flash', 'gemini-2.0-flash'];

    // TIER 2: Modelos de respaldo con la API KEY original
    final modelosFallback = ['gemini-2.0-flash', 'gemini-1.5-flash'];

    print('Iniciando análisis IA...');

    // Intentar primero con el pool de keys auxiliares y los mejores modelos
    for (final modelName in modelosPremium) {
      for (final auxKey in _apiKeysAuxiliares) {
        try {
          print('Probando $modelName con key auxiliar...');
          final model = GenerativeModel(model: modelName, apiKey: auxKey);
          final content = [Content.text(prompt)];

          final response = await model.generateContent(content);
          final text = response.text;

          if (text != null) {
            String jsonString =
                text.replaceAll('```json', '').replaceAll('```', '').trim();
            final Map<String, dynamic> resultado = jsonDecode(jsonString);

            print('Éxito con $modelName (API auxiliar)');
            return ResultadoAnalisis(
              tipoError: resultado['tipo'] ?? 'OTRO',
              pista: resultado['pista'] ?? 'Inténtalo de nuevo.',
            );
          }
        } catch (e) {
          print('Falló $modelName con key auxiliar: $e');
        }
      }
    }

    // Si la auxiliar falló, intentar con la API original y modelos de respaldo
    for (final modelName in modelosFallback) {
      try {
        print('Probando modelo (API original): $modelName');
        final model = GenerativeModel(model: modelName, apiKey: apiKey);
        final content = [Content.text(prompt)];

        final response = await model.generateContent(content);
        final text = response.text;

        if (text != null) {
          String jsonString =
              text.replaceAll('```json', '').replaceAll('```', '').trim();
          final Map<String, dynamic> resultado = jsonDecode(jsonString);

          print('Éxito con $modelName (API original)');
          return ResultadoAnalisis(
            tipoError: resultado['tipo'] ?? 'OTRO',
            pista: resultado['pista'] ?? 'Inténtalo de nuevo.',
          );
        }
      } catch (e) {
        print('Falló $modelName (API original): $e');
      }
    }

    // Si llega es que falló
    print('Todos los modelos fallaron.');
    return ResultadoAnalisis(
      tipoError: 'CONFIGURACION',
      pista: 'Error de conexión con IA.',
    );
  }
}
  
