import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';

// MODELO DE RESULTADO DE ANÁLISIS IA
class ResultadoAnalisis {
  final String tipoError; // ATENCION, PROCEDIMIENTO, CALCULO, DESCONOCIDO
  final String pista;

  ResultadoAnalisis({required this.tipoError, required this.pista});
}

// SERVICIO DE INTELIGENCIA ARTIFICIAL (GEMINI)
class ServicioIA {
// GESTIÓN DE API KEY
  static const String _claveApiKey = 'gemini_api_key';
  
  static Future<void> guardarApiKey(String apiKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_claveApiKey, apiKey);
  }

  static Future<String?> obtenerApiKey() async {
    const String miApiKey = 'AIzaSyCiJYq4dnke-QfQnfJl7_TjzQPF8E48wvc'; 
    if (miApiKey == 'API_KEY_AQUI') return null;
    return miApiKey;
  }

  static Future<bool> tieneApiKey() async {
    final key = await obtenerApiKey();
    return key != null && key != 'API_KEY_AQUI'; 
  }

// LÓGICA DE ANÁLISIS DE ERRORES (IA)
  static Future<ResultadoAnalisis?> analizarError({
    required int a,
    required int b,
    required int resultadoEsperado,
    required String respuestaUsuario,
    required String operacion, 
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

Da 1 pista muy corta (máx 10 palabras) y amigable.

Responde SOLO JSON:
{"tipo": "TIPO", "pista": "pista corta"}
''';

    final modelsToTry = [
      'gemini-1.5-flash',
      'gemini-1.5-pro',
    ];

    print('🤖 Iniciando análisis IA...');

    for (final modelName in modelsToTry) {
      try {
        print('📞 Probando modelo: $modelName');
        final model = GenerativeModel(model: modelName, apiKey: apiKey);
        final content = [Content.text(prompt)];
        
        final response = await model.generateContent(content);
        final text = response.text;
        
        if (text != null) {
          String jsonString = text.replaceAll('```json', '').replaceAll('```', '').trim();
          final Map<String, dynamic> resultado = jsonDecode(jsonString);
          
          print('✅ Éxito con $modelName');
          return ResultadoAnalisis(
            tipoError: resultado['tipo'] ?? 'OTRO',
            pista: resultado['pista'] ?? 'Inténtalo de nuevo.',
          );
        }
      } catch (e) {
        print('⚠️ Falló $modelName: $e');
        // Continuar con el siguiente modelo
      }
    }

    // Si llegamos aquí, todos fallaron
    print('❌ Todos los modelos fallaron.');
    return ResultadoAnalisis(
      tipoError: 'CONFIGURACION',
      pista: 'Error de conexión con IA.',
    );
  }
}

