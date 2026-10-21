import '../../../modelo/datos/datos_ejercicios.dart';
import 'ejercicios_json.dart';

class DatosEstaticos {
  static Map<int, List<EjercicioModelo>> suma = {};
  static Map<int, List<EjercicioModelo>> resta = {};
  static Map<int, List<EjercicioModelo>> multiplicacion = {};
  static Map<int, List<EjercicioModelo>> division = {};
  static Map<int, List<EjercicioModelo>> fracciones = {};

  static Future<void> inicializar() async {
    try {
      final repo = EjerciciosJson();
      suma = await repo.obtenerCursoCompleto('Suma');
      resta = await repo.obtenerCursoCompleto('Resta');
      multiplicacion = await repo.obtenerCursoCompleto('Multiplicación');
      division = await repo.obtenerCursoCompleto('División');
      fracciones = await repo.obtenerCursoCompleto('Fracciones');
    } catch (e) {
      print("Error inicializando DatosEstaticos: $e");
    }
  }
}
