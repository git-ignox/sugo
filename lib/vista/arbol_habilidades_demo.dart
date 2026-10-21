import 'package:flutter/material.dart';
import '../widgets/nodo_isometrico.dart';
import '../widgets/nodo_examen.dart';

class ArbolHabilidadesDemo extends StatefulWidget {
  const ArbolHabilidadesDemo({super.key});

  @override
  State<ArbolHabilidadesDemo> createState() => _ArbolHabilidadesDemoState();
}

class NodoData {
  final String id;
  final String? parentId; // Para dibujar la conexión
  final IconData icon;
  final bool isLocked;
  final bool isCompleted;
  final bool isExam;
  final int repetitionLevel; // Nivel de la planta de repaso (0 a 3)

  NodoData({
    required this.id,
    this.parentId,
    required this.icon,
    this.isLocked = false,
    this.isCompleted = false,
    this.isExam = false,
    this.repetitionLevel = 0,
  });
}

class _ArbolHabilidadesDemoState extends State<ArbolHabilidadesDemo> {
  // Definición dinámica del árbol para exhibir todos los estados
  final List<List<NodoData>> _niveles = [
    // Fila 1: Nodos de Piedra (Normal)
    [
      NodoData(id: 'n1', icon: Icons.lock, isLocked: true), // Bloqueado
      NodoData(id: 'n2', icon: Icons.calculate, isCompleted: false), // Disponible
    ],
    // Fila 2: Nodos Completados (Sin planta y Nivel 1)
    [
      NodoData(id: 'n3', parentId: 'n2', icon: Icons.done, isCompleted: true, repetitionLevel: 0),
      NodoData(id: 'n4', parentId: 'n2', icon: Icons.done, isCompleted: true, repetitionLevel: 1),
    ],
    // Fila 3: Nodos Completados (Nivel 2 y Nivel 3)
    [
      NodoData(id: 'n5', parentId: 'n4', icon: Icons.done, isCompleted: true, repetitionLevel: 2),
      NodoData(id: 'n6', parentId: 'n4', icon: Icons.done, isCompleted: true, repetitionLevel: 3),
    ],
    // Fila 4: Nodos de Examen (Disponible y Bloqueado)
    [
      NodoData(id: 'n7', parentId: 'n6', icon: Icons.diamond, isExam: true, isCompleted: false),
      NodoData(id: 'n8', parentId: 'n6', icon: Icons.lock, isExam: true, isLocked: true),
    ],
    // Fila 5: Nodo Examen (Completado)
    [
      NodoData(id: 'n9', parentId: 'n7', icon: Icons.workspace_premium, isExam: true, isCompleted: true),
    ],
  ];

  // Mapa para guardar las posiciones calculadas (centro de cada nodo)
  final Map<String, Offset> _posicionesNodos = {};

  final double _nivelHeight = 180.0;
  final double _nodoSize = 70.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C), // Fondo oscuro premium
      appBar: AppBar(
        title: const Text('Ramas de Progreso'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double screenWidth = constraints.maxWidth;
          _calcularPosiciones(screenWidth);

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: SizedBox(
              height: _niveles.length * _nivelHeight + 100, // Altura total
              width: screenWidth,
              child: Stack(
                children: [
                  // 1. Capa de Ramas (Rutas conectadas)
                  CustomPaint(
                    size: Size(screenWidth, _niveles.length * _nivelHeight),
                    painter: RamasPainter(
                      niveles: _niveles,
                      posiciones: _posicionesNodos,
                    ),
                  ),

                  // 2. Capa de Nodos Isométricos
                  ..._construirNodos(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _calcularPosiciones(double screenWidth) {
    _posicionesNodos.clear();
    double currentY = 50.0; // Margen superior

    for (int i = 0; i < _niveles.length; i++) {
      final nodosEnNivel = _niveles[i];
      final double widthPerNode = screenWidth / nodosEnNivel.length;

      for (int j = 0; j < nodosEnNivel.length; j++) {
        final nodo = nodosEnNivel[j];
        // Calcular centro X para distribuir equitativamente
        final double currentX = (widthPerNode * j) + (widthPerNode / 2);
        
        // El centro Y de este nodo
        final centerOffset = Offset(currentX, currentY + (_nodoSize / 2));
        _posicionesNodos[nodo.id] = centerOffset;
      }

      currentY += _nivelHeight; // Bajar al siguiente nivel
    }
  }

  List<Widget> _construirNodos() {
    List<Widget> widgets = [];
    
    for (var nivel in _niveles) {
      for (var nodo in nivel) {
        final pos = _posicionesNodos[nodo.id]!;
        final actualSize = nodo.isExam ? _nodoSize * 1.3 : _nodoSize;
        
        Widget nodeWidget;
        
        if (nodo.isExam) {
          nodeWidget = NodoExamen(
            size: actualSize,
            isLocked: nodo.isLocked,
            isCompleted: nodo.isCompleted,
            maxThickness: 30.0, 
            onTap: () {
              if (!nodo.isLocked) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Abriendo Examen: ${nodo.id}')),
                );
              }
            },
            child: Icon(nodo.icon, color: const Color(0xFF1A1A24), size: 40),
          );
        } else {
          nodeWidget = NodoIsometrico(
            size: actualSize,
            isLocked: nodo.isLocked,
            isCompleted: nodo.isCompleted,
            repetitionLevel: nodo.repetitionLevel,
            maxThickness: 24.0, 
            onTap: () {
              if (!nodo.isLocked) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Abriendo nodo: ${nodo.id}')),
                );
              }
            },
            child: Icon(nodo.icon, color: const Color(0xFF1A1A24), size: 32),
          );
        }

        widgets.add(
          Positioned(
            left: pos.dx - actualSize, // Alineación basada en el ancho 2.0 * size
            top: pos.dy - actualSize - 20, 
            child: nodeWidget,
          ),
        );
      }
    }
    return widgets;
  }
}

// Custom Painter para dibujar las ramas que bajan
class RamasPainter extends CustomPainter {
  final List<List<NodoData>> niveles;
  final Map<String, Offset> posiciones;

  RamasPainter({required this.niveles, required this.posiciones});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paintRuta = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0
      ..strokeCap = StrokeCap.round;

    final Paint paintRutaBorde = Paint()
      ..color = Colors.white10
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14.0
      ..strokeCap = StrokeCap.round;

    for (var nivel in niveles) {
      for (var nodo in nivel) {
        if (nodo.parentId != null && posiciones.containsKey(nodo.parentId)) {
          final Offset start = posiciones[nodo.parentId]!;
          final Offset end = posiciones[nodo.id]!;

          // Dibujar curva suave de Bezier en lugar de línea recta
          final Path path = Path();
          path.moveTo(start.dx, start.dy);
          
          // Puntos de control para la curva (para que salga hacia abajo y entre desde arriba)
          final double controlY = (start.dy + end.dy) / 2;
          path.cubicTo(
            start.dx, controlY, // Control 1: Baja recto
            end.dx, controlY,   // Control 2: Sube recto desde el final
            end.dx, end.dy,     // Punto final
          );

          // Dibujar borde oscuro primero y luego el centro más claro
          canvas.drawPath(path, paintRutaBorde);
          canvas.drawPath(path, paintRuta);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
