// Run from project root with: dart tool/convert_to_json.dart
import 'dart:convert';
import 'dart:io';

Map<String, dynamic> parseRepo(String filePath) {
  final content = File(filePath).readAsStringSync();

  // Match each lesson block: N: [ ... ]
  final lessonPattern = RegExp(r'(\d+):\s*\[', dotAll: true);
  final result = <String, dynamic>{};

  final matches = lessonPattern.allMatches(content).toList();

  for (int i = 0; i < matches.length; i++) {
    final lessonNum = matches[i].group(1)!;
    final start = matches[i].end;
    // Find closing ] that ends this lesson list
    int depth = 1;
    int pos = start;
    while (pos < content.length && depth > 0) {
      if (content[pos] == '[') depth++;
      if (content[pos] == ']') depth--;
      pos++;
    }
    final lessonBody = content.substring(start, pos - 1);
    final exercises = <Map<String, dynamic>>[];

    // Match EjercicioModelo(id: X, a: X, b: X, resultado: X, ...)
    // The regex matches the first 4 named args regardless of trailing args
    final exRegex = RegExp(
      r'EjercicioModelo\(\s*id:\s*(\d+),\s*a:\s*(\d+),\s*b:\s*(\d+),\s*resultado:\s*(-?\d+)',
      dotAll: true,
    );

    // Also detect esOpcionMultiple and esFraccion
    final esOpcionRegex = RegExp(r'esOpcionMultiple:\s*(true|false)');
    final esFraccionRegex = RegExp(r'esFraccion:\s*(true|false)');

    // Split on EjercicioModelo boundaries for per-exercise context
    final entries = lessonBody.split('EjercicioModelo(');
    for (int j = 1; j < entries.length; j++) {
      final entry = 'EjercicioModelo(${entries[j]}';
      final m = exRegex.firstMatch(entry);
      if (m != null) {
        final esOpcion = esOpcionRegex.firstMatch(entry)?.group(1) == 'true';
        final esFraccion = esFraccionRegex.firstMatch(entry)?.group(1) == 'true';
        exercises.add({
          'id': int.parse(m.group(1)!),
          'a': int.parse(m.group(2)!),
          'b': int.parse(m.group(3)!),
          'resultado': int.parse(m.group(4)!),
          'esOpcionMultiple': esOpcion,
          'esFraccion': esFraccion,
        });
      }
    }

    if (exercises.isNotEmpty) {
      result[lessonNum] = exercises;
    }
  }

  return result;
}

void main() async {
  const encoder = JsonEncoder.withIndent('  ');

  Future<void> write(String name, String dartFile) async {
    final data = parseRepo('lib/$dartFile');
    final file = File('assets/data/$name.json');
    await file.writeAsString(encoder.convert(data));
    print('✅  $name.json  —  ${data.length} lecciones');
  }

  await write('suma', 'datos_ejercicios.dart');
  await write('resta', 'datos_resta.dart');
  await write('multiplicacion', 'datos_multiplicacion.dart');
  await write('division', 'datos_division.dart');
  await write('fracciones', 'datos_fracciones.dart');

  print('\n🎉 Done! All exercise JSON files written to assets/data/');
}
