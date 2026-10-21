import 'package:flutter_test/flutter_test.dart';
import 'package:sugo_math/modelo/repositorios/impl_local/ejercicios_json.dart';
import 'package:sugo_math/modelo/datos/datos_ejercicios.dart';
import 'package:flutter/services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Mock de la carga de assets
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', (ByteData? message) async {
      final String key = String.fromCharCodes(message!.buffer.asUint8List());
      if (key == 'assets/data/suma.json') {
        const jsonString = '''{
          "1": [
            {"id": 1, "a": 2, "b": 3, "resultado": 5, "esOpcionMultiple": false, "operacion": "+", "esFraccion": false, "tipo": "completar"},
            {"id": 2, "a": 4, "b": 1, "resultado": 5, "esOpcionMultiple": true, "operacion": "+", "esFraccion": false, "tipo": "opcionMultiple"}
          ]
        }''';
        return ByteData.view(Uint8List.fromList(jsonString.codeUnits).buffer);
      }
      return null;
    });
  });

  group('EjerciciosJson', () {
    test('obtenerLeccion carga y parsea JSON correctamente', () async {
      final repo = EjerciciosJson();
      final list = await repo.obtenerLeccion(1, 'Suma');

      expect(list.length, 2);
      expect(list[0].a, 2);
      expect(list[0].resultado, 5);
      expect(list[0].tipo, TipoEjercicio.completar);

      expect(list[1].esOpcionMultiple, true);
      expect(list[1].tipo, TipoEjercicio.opcionMultiple);
    });

    test('obtenerCursoCompleto carga todas las lecciones del curso', () async {
      final repo = EjerciciosJson();
      final map = await repo.obtenerCursoCompleto('Suma');

      expect(map.containsKey(1), true);
      expect(map[1]!.length, 2);
    });
  });
}
