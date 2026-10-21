import '../entidades/ejercicio.dart';

abstract class RepositorioEjercicios {
  Future<List<Ejercicio>> obtenerLeccion(int numero, String curso);
}
