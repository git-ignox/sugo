import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../modelo/entidades/habilidad.dart';
import '../modelo/entidades/sesion_estudio.dart';
import '../modelo/entidades/error_matematico.dart';
import '../modelo/entidades/perfil_usuario.dart';
import '../modelo/repositorios/repositorio_perfil.dart';
import '../modelo/repositorios/impl_firebase/perfil_firestore.dart';
import '../servicios/servicio_auth.dart';

class ControladorPerfil {
  final RepositorioPerfil _repo;

  ControladorPerfil({RepositorioPerfil? repo})
      : _repo = repo ?? PerfilFirestore();
  

  static String hashearContrasenha(String contrasenha) {
    final bytes = utf8.encode(contrasenha);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<PerfilUsuario?> cargarPerfil() => _repo.cargar();
  
  Future<bool> guardarPerfil(PerfilUsuario perfil) => _repo.guardar(perfil);

  Future<bool> existeUsuario() => _repo.existeUsuario();

  Future<bool> estaLogueado() async {
    // Delegamos la verdad de logueo a Firebase Auth
    if (servicioAuth.usuarioActual == null) return false;
    // Y verificamos que además tenga un perfil en la base de datos
    return await existeUsuario();
  }

  Future<void> establecerLogueado(bool estado) async {
    // El estado de sesión ahora es manejado íntegramente por Firebase Auth
  }

  Future<bool> verificarContrasenha(String contrasenha) async {
    final perfil = await cargarPerfil();
    if (perfil == null) return false;

    final hashEntrada = hashearContrasenha(contrasenha);
    return hashEntrada == perfil.contrasenhaHash;
  }

  Future<bool> actualizarProgreso({
    required int nivelMaximo,
    required int progreso, // Legacy 
    required Map<int, String> leccionesCompletadas, // Legacy
    String curso = 'Suma',
  }) async {
    return _repo.actualizarProgreso(
      nivelMaximo: nivelMaximo,
      curso: curso,
      leccionesCompletadas: leccionesCompletadas.keys.toList(),
    );
  }

  Future<bool> actualizarTema(String nuevoTema) async {
    final perfil = await cargarPerfil();
    if (perfil == null) return false;

    final perfilActualizado = perfil.copiarCon(tema: nuevoTema);
    return await guardarPerfil(perfilActualizado);
  }

  Future<void> cerrarSesion() async {
    await servicioAuth.cerrarSesion();
  }

  Future<void> borrarTodo() async {
    await cerrarSesion();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Limpiamos rastro local antiguo
  }

  Future<bool> actualizarEstadisticas({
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

  Future<bool> registrarError(ErrorMatematico nuevoError) async {
    final perfil = await cargarPerfil();
    if (perfil == null) return false;

    List<ErrorMatematico> erroresActuales = List.from(perfil.erroresHistorial);
    erroresActuales.add(nuevoError);

    // Mantener un límite razonable
    if (erroresActuales.length > 50) {
      erroresActuales = erroresActuales.sublist(erroresActuales.length - 50);
    }

    final perfilActualizado = perfil.copiarCon(
      erroresHistorial: erroresActuales,
    );

    return await guardarPerfil(perfilActualizado);
  }

  Future<bool> marcarExamenNivelCompletado(int nuevoNivelMaximo, {String curso = 'Suma'}) async {
    final perfil = await cargarPerfil();
    if (perfil == null) return false;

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
}

// Singleton for easy access across views
final controladorPerfil = ControladorPerfil();
