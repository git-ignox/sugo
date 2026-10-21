import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../../../modelo/datos/datos_ejercicios.dart';

class EjerciciosJson {
  Future<List<EjercicioModelo>> obtenerLeccion(int numero, String curso) async {
    try {
      final String fileName = _getFileNameForCourse(curso);
      final String jsonString = await rootBundle.loadString('assets/data/$fileName.json');
      final Map<String, dynamic> jsonData = jsonDecode(jsonString);
      
      final String levelKey = numero.toString();
      if (!jsonData.containsKey(levelKey)) {
        return [];
      }
      
      final List<dynamic> levelData = jsonData[levelKey];
      return levelData.map((e) => EjercicioModelo.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Error al cargar ejercicios de JSON: $e');
      return [];
    }
  }

  Future<Map<int, List<EjercicioModelo>>> obtenerCursoCompleto(String curso) async {
    try {
      final String fileName = _getFileNameForCourse(curso);
      final String jsonString = await rootBundle.loadString('assets/data/$fileName.json');
      final Map<String, dynamic> jsonData = jsonDecode(jsonString);
      
      final Map<int, List<EjercicioModelo>> resultado = {};
      for (final key in jsonData.keys) {
        final numKey = int.tryParse(key);
        if (numKey != null) {
          final List<dynamic> levelData = jsonData[key];
          resultado[numKey] = levelData.map((e) => EjercicioModelo.fromJson(e as Map<String, dynamic>)).toList();
        }
      }
      return resultado;
    } catch (e) {
      print('Error al cargar curso completo de JSON: $e');
      return {};
    }
  }

  String _getFileNameForCourse(String curso) {
    switch (curso.toLowerCase()) {
      case 'suma': return 'suma';
      case 'resta': return 'resta';
      case 'multiplicación': return 'multiplicacion'; // Note no accent
      case 'división': return 'division'; // Note no accent
      case 'fracciones': return 'fracciones';
      default: return 'suma';
    }
  }
}
