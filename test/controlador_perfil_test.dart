import 'package:sugo_math/modelo/repositorios/impl_local/perfil_local.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sugo_math/controlador/controlador_perfil.dart';
import 'package:sugo_math/modelo/entidades/error_matematico.dart';
import 'package:sugo_math/modelo/entidades/perfil_usuario.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ControladorPerfil', () {
    test('Puede hashear contraseña', () {
      final hash = ControladorPerfil.hashearContrasenha('1234');
      expect(hash.isNotEmpty, true);
    });

    test('Puede cargar y guardar un perfil', () async {
      final controlador = ControladorPerfil(repo: PerfilLocal());
      
      final nuevoPerfil = PerfilUsuario(
        nombreCompleto: 'Test User', 
        edad: 10, 
        gradoEscolar: 4, 
        contrasenhaHash: ControladorPerfil.hashearContrasenha('0000'), 
        tema: 'claro', 
        leccionesCompletadas: {}, 
        habilidades: [], 
        historialSesiones: [], 
        erroresHistorial: [],
      );

      final guardado = await controlador.guardarPerfil(nuevoPerfil);
      expect(guardado, true);

      final recuperado = await controlador.cargarPerfil();
      expect(recuperado, isNotNull);
      expect(recuperado?.nombreCompleto, 'Test User');
    });

    test('registrarError limita el historial a 50', () async {
      final controlador = ControladorPerfil(repo: PerfilLocal());
      final pOriginal = PerfilUsuario(
        nombreCompleto: 'User Limit', 
        edad: 8, 
        gradoEscolar: 3, 
        contrasenhaHash: 'hash'
      );
      await controlador.guardarPerfil(pOriginal);

      // Add 55 errors
      for (int i = 0; i < 55; i++) {
        await controlador.registrarError(ErrorMatematico(
          a: i, b: 1, operacion: '+', respuestaUsuario: '0', resultadoEsperado: i+1, tipoError: 'CALCULO', fecha: DateTime.now(),
        ));
      }

      final perfilActualizado = await controlador.cargarPerfil();
      expect(perfilActualizado?.erroresHistorial.length, 50, reason: 'Solo debe mantener los últimos 50 errores');
      
      // The oldest error should be from iteration 5
      expect(perfilActualizado?.erroresHistorial.first.a, 5);
      expect(perfilActualizado?.erroresHistorial.last.a, 54);
    });
  });
}
