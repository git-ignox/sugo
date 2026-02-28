import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'modelos/habilidad.dart';
import 'modelos/sesion_estudio.dart';

// MODELO DE PERFIL DE USUARIO
class PerfilUsuario {
  final String nombreCompleto;
  final int edad;
  final int gradoEscolar; // 1 a 12
  final int idAvatar; // 0 a N
  final String contrasenhaHash;
  
  // Campos de progreso de lecciones
  final int nivelMaximoDesbloqueado;
  final int progresoUsuario;
  final Map<int, String> leccionesCompletadas; // Mapa de número de lección a ruta de asset
  
  // Preferencia de Tema
  final String tema;

  // Economía y Gamificación
  final int monedas;
  final int gemas;
  final int? racha;  // Días de racha
  final List<String> skinsDesbloqueadas;

  // NÚCLEO COGNITIVO 2.0
  final List<Habilidad> habilidades;
  final List<SesionEstudio> historialSesiones;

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
    this.nivelMaximoDesbloqueado = 1,
    this.progresoUsuario = 1,
    this.tema = 'Clásico',
    this.monedas = 0,
    this.gemas = 0,
    this.racha = 0,
    List<String>? skinsDesbloqueadas,
    Map<int, String>? leccionesCompletadas,
    List<Habilidad>? habilidades,
    List<SesionEstudio>? historialSesiones,
  }) : leccionesCompletadas = leccionesCompletadas ?? {},
       skinsDesbloqueadas = skinsDesbloqueadas ?? ['default'],
       habilidades = habilidades ?? [],
       historialSesiones = historialSesiones ?? [];

  // Método copiar con para actualizar perfil
  PerfilUsuario copiarCon({
    String? nombreCompleto,
    int? edad,
    int? gradoEscolar,
    int? idAvatar,
    String? contrasenhaHash,
    int? nivelMaximoDesbloqueado,
    int? progresoUsuario,
    String? tema,
    int? monedas,
    int? gemas,
    List<String>? skinsDesbloqueadas,
    Map<int, String>? leccionesCompletadas,
    List<Habilidad>? habilidades,
    List<SesionEstudio>? historialSesiones,
  }) {
    return PerfilUsuario(
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      edad: edad ?? this.edad,
      gradoEscolar: gradoEscolar ?? this.gradoEscolar,
      idAvatar: idAvatar ?? this.idAvatar,
      contrasenhaHash: contrasenhaHash ?? this.contrasenhaHash,
      nivelMaximoDesbloqueado: nivelMaximoDesbloqueado ?? this.nivelMaximoDesbloqueado,
      progresoUsuario: progresoUsuario ?? this.progresoUsuario,
      tema: tema ?? this.tema,
      monedas: monedas ?? this.monedas,
      gemas: gemas ?? this.gemas,
      skinsDesbloqueadas: skinsDesbloqueadas ?? this.skinsDesbloqueadas,
      leccionesCompletadas: leccionesCompletadas ?? this.leccionesCompletadas,
      habilidades: habilidades ?? this.habilidades,
      historialSesiones: historialSesiones ?? this.historialSesiones,
    );
  }

// CONVERSIÓN Y SERIALIZACIÓN
  Map<String, dynamic> aJson() {
    return {
      'fullName': nombreCompleto, // Mantenemos claves JSON para compatibilidad
      'edad': edad,
      'gradoEscolar': gradoEscolar,
      'idAvatar': idAvatar,
      'contrasenhaHash': contrasenhaHash,
      'nivelMaximoDesbloqueado': nivelMaximoDesbloqueado,
      'progresoUsuario': progresoUsuario,
      'tema': tema,
      'monedas': monedas,
      'gemas': gemas,
      'skinsDesbloqueadas': skinsDesbloqueadas,
      'leccionesCompletadas': leccionesCompletadas.map((key, value) => MapEntry(key.toString(), value)),
      'habilidades': habilidades.map((h) => h.aJson()).toList(),
      'historialSesiones': historialSesiones.map((s) => s.aJson()).toList(),
    };
  }

  // Crear desde JSON
  factory PerfilUsuario.desdeJson(Map<String, dynamic> json) {
    final leccionesCompletadasMap = <int, String>{};
    // Soporte para clave nueva 'leccionesCompletadas' o vieja 'completedLessons'
    final mapaLecciones = json['leccionesCompletadas'] ?? json['completedLessons'];
    
    if (mapaLecciones != null) {
      (mapaLecciones as Map<String, dynamic>).forEach((key, value) {
        leccionesCompletadasMap[int.parse(key)] = value as String;
      });
    }

    // Parseo de Habilidades
    final listaHabilidades = (json['habilidades'] as List<dynamic>?)
        ?.map((h) => Habilidad.desdeJson(h))
        .toList() ?? [];

    // Parseo de Sesiones
    final listaSesiones = (json['historialSesiones'] as List<dynamic>?)
        ?.map((s) => SesionEstudio.desdeJson(s))
        .toList() ?? [];

    // Migración o lectura directa
    return PerfilUsuario(
      nombreCompleto: json['nombreCompleto'] as String? ?? json['fullName'] as String,
      edad: json['edad'] as int? ?? json['age'] as int,
      gradoEscolar: json['gradoEscolar'] as int? ?? json['schoolYear'] as int? ?? 1,
      idAvatar: json['idAvatar'] as int? ?? json['avatarId'] as int? ?? 0,
      contrasenhaHash: json['contrasenhaHash'] as String? ?? json['hashedPassword'] as String,
      nivelMaximoDesbloqueado: json['nivelMaximoDesbloqueado'] as int? ?? 1,
      progresoUsuario: json['progresoUsuario'] as int? ?? 1,
      tema: json['tema'] as String? ?? 'Clásico',
      monedas: json['monedas'] as int? ?? 0,
      gemas: json['gemas'] as int? ?? 0,
      skinsDesbloqueadas: (json['skinsDesbloqueadas'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      leccionesCompletadas: leccionesCompletadasMap,
      habilidades: listaHabilidades,
      historialSesiones: listaSesiones,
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
  }) async {
    final perfil = await cargarPerfil();
    if (perfil == null) return false;

    final perfilActualizado = perfil.copiarCon(
      nivelMaximoDesbloqueado: nivelMaximo,
      progresoUsuario: progreso,
      leccionesCompletadas: leccionesCompletadas,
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
}

