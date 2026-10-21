import '../../entidades/ejercicio.dart';
import '../repositorio_ejercicios.dart';

class EjerciciosFirestore implements RepositorioEjercicios {
  @override
  Future<List<Ejercicio>> obtenerLeccion(int numero, String curso) => throw UnimplementedError();
}
