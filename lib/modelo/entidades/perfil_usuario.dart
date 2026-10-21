import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'habilidad.dart';
import 'sesion_estudio.dart';
import 'error_matematico.dart';

// MODELO DE PERFIL DE USUARIO
class PerfilUsuario {
  final String nombreCompleto;
  final int edad;
  final int gradoEscolar; // 1 a 12
  final int idAvatar; // 0 a N
  final String contrasenhaHash;
  final String rol; // 'estudiante' o 'profesor'

  final Map<int, String> leccionesCompletadas; // Legacy
  
  // Nuevos campos para rastrear el progreso por curso
  final Map<String, int> nivelesMaximosPorCurso;
  final Map<String, List<int>> leccionesCompletadasPorCurso;

  // Preferencia de Tema
  final String tema;

  final int monedas;
  final int gemas;
  final int racha; // Días de racha
  final List<String> skinsDesbloqueadas;
  final Map<String, bool> examenesRealizadosPorCurso;

  final List<Habilidad> habilidades;
  final List<SesionEstudio> historialSesiones;
  final List<ErrorMatematico> erroresHistorial;

  String get cursoActual => '$gradoEscolar° Grado';

  // Assets de Avatar Disponibles
  static const List<String> imagenesAvatar = [
    'lib/imagenes/kris_my_man.png',
    'lib/imagenes/lisa_my_girl.png',
    'lib/imagenes/noah_my_guy.png',
    'lib/imagenes/larry_my_god.png',
    'lib/imagenes/garry_my_dude.png',
    'lib/imagenes/neo_my_bro.png',
  ];

  PerfilUsuario({
    required this.nombreCompleto,
    required this.edad,
    required this.gradoEscolar,
    this.idAvatar = 0,
    required this.contrasenhaHash,
    this.rol = 'estudiante',
    this.tema = 'Clásico',
    this.monedas = 0,
    this.gemas = 0,
    this.racha = 0,
    Map<String, bool>? examenesRealizadosPorCurso,
    List<String>? skinsDesbloqueadas,
    Map<int, String>? leccionesCompletadas,
    Map<String, int>? nivelesMaximosPorCurso,
    Map<String, List<int>>? leccionesCompletadasPorCurso,
    List<Habilidad>? habilidades,
    List<SesionEstudio>? historialSesiones,
    List<ErrorMatematico>? erroresHistorial,
  })  : leccionesCompletadas = leccionesCompletadas ?? {},
        nivelesMaximosPorCurso = nivelesMaximosPorCurso ?? {'Suma': 1, 'Resta': 1, 'Multiplicación': 1, 'División': 1, 'Fracciones': 1},
        leccionesCompletadasPorCurso = leccionesCompletadasPorCurso ?? {},
        examenesRealizadosPorCurso = examenesRealizadosPorCurso ?? {},
        skinsDesbloqueadas = skinsDesbloqueadas ?? ['default'],
        habilidades = habilidades ?? [],
        historialSesiones = historialSesiones ?? [],
        erroresHistorial = erroresHistorial ?? [];

  // Método copiar con para actualizar perfil
  PerfilUsuario copiarCon({
    String? nombreCompleto,
    int? edad,
    int? gradoEscolar,
    int? idAvatar,
    String? contrasenhaHash,
    String? rol,
    String? tema,
    int? monedas,
    int? gemas,
    int? racha,
    Map<String, bool>? examenesRealizadosPorCurso,
    List<String>? skinsDesbloqueadas,
    Map<int, String>? leccionesCompletadas,
    Map<String, int>? nivelesMaximosPorCurso,
    Map<String, List<int>>? leccionesCompletadasPorCurso,
    List<Habilidad>? habilidades,
    List<SesionEstudio>? historialSesiones,
    List<ErrorMatematico>? erroresHistorial,
  }) {
    return PerfilUsuario(
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      edad: edad ?? this.edad,
      gradoEscolar: gradoEscolar ?? this.gradoEscolar,
      idAvatar: idAvatar ?? this.idAvatar,
      contrasenhaHash: contrasenhaHash ?? this.contrasenhaHash,
      rol: rol ?? this.rol,
      tema: tema ?? this.tema,
      monedas: monedas ?? this.monedas,
      gemas: gemas ?? this.gemas,
      racha: racha ?? this.racha,
      examenesRealizadosPorCurso: examenesRealizadosPorCurso ?? this.examenesRealizadosPorCurso,
      skinsDesbloqueadas: skinsDesbloqueadas ?? this.skinsDesbloqueadas,
      leccionesCompletadas: leccionesCompletadas ?? this.leccionesCompletadas,
      nivelesMaximosPorCurso: nivelesMaximosPorCurso ?? this.nivelesMaximosPorCurso,
      leccionesCompletadasPorCurso: leccionesCompletadasPorCurso ?? this.leccionesCompletadasPorCurso,
      habilidades: habilidades ?? this.habilidades,
      historialSesiones: historialSesiones ?? this.historialSesiones,
      erroresHistorial: erroresHistorial ?? this.erroresHistorial,
    );
  }

// CONVERSIÓN Y SERIALIZACIÓN
  Map<String, dynamic> aJson() {
    return {
      'nombreCompleto': nombreCompleto,
      'edad': edad,
      'gradoEscolar': gradoEscolar,
      'idAvatar': idAvatar,
      'contrasenhaHash': contrasenhaHash,
      'rol': rol,
      'racha': racha,
      'tema': tema,
      'monedas': monedas,
      'gemas': gemas,
      'examenesRealizadosPorCurso': examenesRealizadosPorCurso,
      'skinsDesbloqueadas': skinsDesbloqueadas,
      'leccionesCompletadas': leccionesCompletadas
          .map((key, value) => MapEntry(key.toString(), value)),
      'nivelesMaximosPorCurso': nivelesMaximosPorCurso,
      'leccionesCompletadasPorCurso': leccionesCompletadasPorCurso,
      'habilidades': habilidades.map((h) => h.aJson()).toList(),
      'historialSesiones': historialSesiones.map((s) => s.aJson()).toList(),
      'erroresHistorial': erroresHistorial.map((e) => e.aJson()).toList(),
    };
  }

  // Crear desde JSON
  factory PerfilUsuario.desdeJson(Map<String, dynamic> json) {
    // Parseo de Lecciones Completadas
    final leccionesCompletadasMap = <int, String>{};
    // Soporte para clave nueva 'leccionesCompletadas' o vieja 'completedLessons'
    final mapaLecciones =
        json['leccionesCompletadas'] ?? json['completedLessons'];

    if (mapaLecciones != null) {
      if (mapaLecciones is Map) {
        mapaLecciones.forEach((key, value) {
          leccionesCompletadasMap[int.parse(key.toString())] = value.toString();
        });
      }
    }

    // Parseo de los nuevos mapas por curso
    Map<String, int>? nivelesMap;
    if (json['nivelesMaximosPorCurso'] != null) {
      nivelesMap = Map<String, int>.from(json['nivelesMaximosPorCurso']);
    }

    Map<String, List<int>>? leccionesMap;
    if (json['leccionesCompletadasPorCurso'] != null) {
      leccionesMap = {};
      final rawMap = json['leccionesCompletadasPorCurso'] as Map;
      rawMap.forEach((key, value) {
        if (value is List) {
          leccionesMap![key.toString()] = value.map((e) => int.parse(e.toString())).toList();
        }
      });
    }

    // Migración para usuarios antiguos (todo el avance anterior es "Suma")
    if (nivelesMap == null) {
      nivelesMap = {'Suma': 1};
    } else if (!nivelesMap.containsKey('Suma')) {
      nivelesMap['Suma'] = 1;
    }

    if (leccionesMap == null) {
      leccionesMap = {'Suma': leccionesCompletadasMap.keys.toList()};
    } else if (!leccionesMap.containsKey('Suma')) {
      leccionesMap['Suma'] = leccionesCompletadasMap.keys.toList();
    }

    // Parseo de Habilidades
    final listaHabilidades = (json['habilidades'] as List<dynamic>?)
            ?.map((h) => Habilidad.desdeJson(h))
            .toList() ??
        [];

    // Parseo de Sesiones
    final listaSesiones = (json['historialSesiones'] as List<dynamic>?)
            ?.map((s) => SesionEstudio.desdeJson(s))
            .toList() ??
        [];

    // Parseo de Errores
    final listaErrores = (json['erroresHistorial'] as List<dynamic>?)
            ?.map((e) => ErrorMatematico.desdeJson(e))
            .toList() ??
        [];

    // Parseo examenes realizados
    Map<String, bool>? examenesMap;
    if (json['examenesRealizadosPorCurso'] != null) {
      examenesMap = Map<String, bool>.from(json['examenesRealizadosPorCurso']);
    } else {
      bool viejo = json['examenNivelRealizado'] as bool? ?? false;
      examenesMap = { 'Suma': viejo };
    }

    // Migración o lectura directa
    return PerfilUsuario(
      nombreCompleto:
          json['nombreCompleto'] as String? ?? json['fullName'] as String? ?? '',
      edad: json['edad'] as int? ?? json['age'] as int? ?? 0,
      gradoEscolar:
          json['gradoEscolar'] as int? ?? json['schoolYear'] as int? ?? 1,
      idAvatar: json['idAvatar'] as int? ?? json['avatarId'] as int? ?? 0,
      contrasenhaHash: json['contrasenhaHash'] as String? ??
          json['hashedPassword'] as String? ?? '',
      rol: json['rol'] as String? ?? 'estudiante',
      tema: json['tema'] as String? ?? 'Clásico',
      monedas: json['monedas'] as int? ?? 0,
      gemas: json['gemas'] as int? ?? 0,
      racha: json['racha'] as int? ?? 0,
      examenesRealizadosPorCurso: examenesMap,
      skinsDesbloqueadas: (json['skinsDesbloqueadas'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      leccionesCompletadas: leccionesCompletadasMap,
      nivelesMaximosPorCurso: nivelesMap,
      leccionesCompletadasPorCurso: leccionesMap,
      habilidades: listaHabilidades,
      historialSesiones: listaSesiones,
      erroresHistorial: listaErrores,
    );
  }

  // Obtener iniciales del usuario para avatar
  String obtenerIniciales() {
    final nombres = nombreCompleto.trim().split(' ');
    if (nombres.isEmpty) return '?';
    if (nombres.length == 1) return nombres[0][0].toUpperCase();
    return (nombres[0][0] + nombres[nombres.length - 1][0]).toUpperCase();
  }
}

// SERVICIO DE GESTIÓN DE PERFIL
class ServicioPerfilUsuario {
  static const String _clavePerfil = 'user_profile';
  static const String _claveEstaLogueado = 'is_logged_in';

  // Hashear contraseña usando SHA-256
  static String hashearContrasenha(String contrasenha) {
    final bytes = utf8.encode(contrasenha);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Guardar perfil de usuario
  static Future<bool> guardarPerfil(PerfilUsuario perfil) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(perfil.aJson());
      await prefs.setString(_clavePerfil, jsonString);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Cargar perfil de usuario
  static Future<PerfilUsuario?> cargarPerfil() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_clavePerfil);
      if (jsonString == null) return null;

      final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
      return PerfilUsuario.desdeJson(jsonMap);
    } catch (e) {
      return null;
    }
  }

  // Verificar si existe usuario
  static Future<bool> existeUsuario() async {
    final perfil = await cargarPerfil();
    return perfil != null;
  }

  // Verificar si está logueado
  static Future<bool> estaLogueado() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_claveEstaLogueado) ?? false;
  }

  // Establecer estado de logueo
  static Future<void> establecerLogueado(bool estado) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_claveEstaLogueado, estado);
  }

  // Verificar contraseña
  static Future<bool> verificarContrasenha(String contrasenha) async {
    final perfil = await cargarPerfil();
    if (perfil == null) return false;

    final hashEntrada = hashearContrasenha(contrasenha);
    return hashEntrada == perfil.contrasenhaHash;
  }

  // Actualizar progreso de lecciones
  static Future<bool> actualizarProgreso({
    required int nivelMaximo,
    required int progreso,
    required Map<int, String> leccionesCompletadas,
    String curso = 'Suma',
  }) async {
    final perfil = await cargarPerfil();
    if (perfil == null) return false;

    final nuevosNiveles = Map<String, int>.from(perfil.nivelesMaximosPorCurso);
    nuevosNiveles[curso] = nivelMaximo;

    final nuevasLecciones = Map<String, List<int>>.from(perfil.leccionesCompletadasPorCurso);
    nuevasLecciones[curso] = leccionesCompletadas.keys.toList();

    final perfilActualizado = perfil.copiarCon(
      leccionesCompletadas: curso == 'Suma' ? leccionesCompletadas : perfil.leccionesCompletadas,
      nivelesMaximosPorCurso: nuevosNiveles,
      leccionesCompletadasPorCurso: nuevasLecciones,
    );

    return await guardarPerfil(perfilActualizado);
  }

  // Marcar examen de nivel como completado
  static Future<bool> marcarExamenNivelCompletado(int nuevoNivelMaximo, {String curso = 'Suma'}) async {
    final perfil = await cargarPerfil();
    if (perfil == null) return false;

    // Rellenamos las lecciones hasta el nivel obtenido
    Map<int, String> lecciones = Map.from(perfil.leccionesCompletadas);
    if (curso == 'Suma') {
      for (int i = 1; i < nuevoNivelMaximo; i++) {
        lecciones[i] = "completed"; 
      }
    }

    final nuevosNiveles = Map<String, int>.from(perfil.nivelesMaximosPorCurso);
    nuevosNiveles[curso] = nuevoNivelMaximo;

    final nuevasLecciones = Map<String, List<int>>.from(perfil.leccionesCompletadasPorCurso);
    final listaActual = List<int>.from(nuevasLecciones[curso] ?? []);
    for (int i = 1; i < nuevoNivelMaximo; i++) {
      if (!listaActual.contains(i)) listaActual.add(i);
    }
    nuevasLecciones[curso] = listaActual;

    final nuevosExamenes = Map<String, bool>.from(perfil.examenesRealizadosPorCurso);
    nuevosExamenes[curso] = true;

    final perfilActualizado = perfil.copiarCon(
      examenesRealizadosPorCurso: nuevosExamenes,
      leccionesCompletadas: curso == 'Suma' ? lecciones : perfil.leccionesCompletadas,
      nivelesMaximosPorCurso: nuevosNiveles,
      leccionesCompletadasPorCurso: nuevasLecciones,
    );

    return await guardarPerfil(perfilActualizado);
  }

  // Actualizar Tema
  static Future<bool> actualizarTema(String nuevoTema) async {
    final perfil = await cargarPerfil();
    if (perfil == null) return false;

    final perfilActualizado = perfil.copiarCon(tema: nuevoTema);
    return await guardarPerfil(perfilActualizado);
  }

  // Cerrar sesión
  static Future<void> cerrarSesion() async {
    await establecerLogueado(false);
  }

  // Borrar todos los datos (eliminar perfil)
  static Future<void> borrarTodo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_clavePerfil);
    await prefs.remove(_claveEstaLogueado);
  }

  // Actualizar estadísticas (Habilidades y Sesiones)
  static Future<bool> actualizarEstadisticas({
    List<Habilidad>? nuevasHabilidades,
    SesionEstudio? nuevaSesion,
  }) async {
    final perfil = await cargarPerfil();
    if (perfil == null) return false;

    List<Habilidad> habilidadesActuales = List.from(perfil.habilidades);
    List<SesionEstudio> sesionesActuales = List.from(perfil.historialSesiones);

    if (nuevasHabilidades != null) {
      for (var nueva in nuevasHabilidades) {
        int index = habilidadesActuales.indexWhere((h) => h.id == nueva.id);
        if (index != -1) {
          habilidadesActuales[index] = nueva;
        } else {
          habilidadesActuales.add(nueva);
        }
      }
    }

    if (nuevaSesion != null) {
      sesionesActuales.add(nuevaSesion);
    }

    final perfilActualizado = perfil.copiarCon(
      habilidades: habilidadesActuales,
      historialSesiones: sesionesActuales,
    );

    return await guardarPerfil(perfilActualizado);
  }

  // Registrar un Error de IA en el historial
  static Future<bool> registrarError(ErrorMatematico nuevoError) async {
    final perfil = await cargarPerfil();
    if (perfil == null) return false;

    List<ErrorMatematico> erroresActuales = List.from(perfil.erroresHistorial);
    erroresActuales.add(nuevoError);

    // Mantener un límite razonable (ej. 50 últimos errores) para no llenar el JSON
    if (erroresActuales.length > 50) {
      erroresActuales = erroresActuales.sublist(erroresActuales.length - 50);
    }

    final perfilActualizado = perfil.copiarCon(
      erroresHistorial: erroresActuales,
    );

    return await guardarPerfil(perfilActualizado);
  }
}



