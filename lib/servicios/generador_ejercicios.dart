import 'dart:math';
import '../datos_ejercicios.dart';
import '../datos_resta.dart';
import '../datos_multiplicacion.dart';
import '../datos_division.dart';
import '../perfil_usuario.dart';
import '../modelos/habilidad.dart';
import 'motor_cognitivo.dart';

// SERVICIO: GENERACIÓN INTELIGENTE DE EJERCICIOS
class GeneradorEjercicios {
  
  static List<EjercicioModelo> obtenerEjerciciosParaLeccion({
    required int numeroLeccion,
    required String curso,
    required PerfilUsuario perfil,
    int cantidad = 10,
  }) {
    // REPOSITORIOS POR CURSO
    // 1. Obtener repositorio base
    Map<int, List<EjercicioModelo>> repositorio;
    if (curso == 'Resta') repositorio = repositorioResta;
    else if (curso == 'Multiplicación') repositorio = repositorioMultiplicacion;
    else if (curso == 'División') repositorio = repositorioDivision;
    else repositorio = repositorioEjercicios;

    List<EjercicioModelo> base = List.from(repositorio[numeroLeccion] ?? []);
    
    // Si no hay ejercicios, devolver default
    if (base.isEmpty) return [const EjercicioModelo(id: 0, a: 1, b: 1, resultado: 2)];

// GENERACIÓN ADAPTATIVA V1.0
    bool necesitaRepaso = perfil.habilidades.any((h) => 
        h.id.contains(curso.toLowerCase()) && MotorCognitivo.calcularDecaimiento(h) < 0.6
    );

    if (necesitaRepaso) {
      // Inyectar 2 ejercicios de niveles anteriores si existen
      if (numeroLeccion > 1) {
        List<EjercicioModelo> repaso = repositorio[numeroLeccion - 1] ?? [];
        if (repaso.isNotEmpty) {
           base.shuffle();
           repaso.shuffle();
           // Tomar 8 nuevos y 2 de repaso
           if (base.length > cantidad - 2) base = base.sublist(0, cantidad - 2);
           base.addAll(repaso.take(2));
        }
      }
    }

    // Asegurar cantidad
    if (base.length > cantidad) {
      base.shuffle();
      base = base.sublist(0, cantidad);
    }

    return base;
  }
}
