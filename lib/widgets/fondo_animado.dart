import 'dart:math';
import 'package:flutter/material.dart';
import '../core/tema_app.dart';

class FondoFigurasAnimadas extends StatefulWidget {
  final bool esOscuro;
  
  const FondoFigurasAnimadas({super.key, required this.esOscuro});

  @override
  State<FondoFigurasAnimadas> createState() => _EstadoFondoFigurasAnimadas();
}

class _EstadoFondoFigurasAnimadas extends State<FondoFigurasAnimadas> with SingleTickerProviderStateMixin {
  late AnimationController _controlador;
  final List<FiguraDatos> _figuras = [];
  final Random _rnd = Random();

  @override
  void initState() {
    super.initState();
    // Crear figuras iniciales
    for (int i = 0; i < 5; i++) {
      _figuras.add(FiguraDatos(
        x: _rnd.nextDouble(),
        y: _rnd.nextDouble(),
        tamano: 50.0 + _rnd.nextDouble() * 150.0,
        velocidadX: (_rnd.nextDouble() - 0.5) * 0.2,
        velocidadY: (_rnd.nextDouble() - 0.5) * 0.2,
        rotacion: _rnd.nextDouble() * pi * 2,
        velRotacion: (_rnd.nextDouble() - 0.5) * 0.5,
        tipo: i % 3, // 0 círculo, 1 cuadrado, 2 triángulo
        color: _obtenerColorVariado(i).withValues(alpha: 0.05),
      ));
    }

    _controlador = AnimationController(vsync: this, duration: const Duration(seconds: 10))
      ..addListener(() {
        setState(() {
          for (var f in _figuras) {
            f.x += f.velocidadX * 0.003;
            f.y += f.velocidadY * 0.003;
            f.rotacion += f.velRotacion * 0.003;
            
            if (f.x < -0.2) f.x = 1.2;
            if (f.x > 1.2) f.x = -0.2;
            if (f.y < -0.2) f.y = 1.2;
            if (f.y > 1.2) f.y = -0.2;
          }
        });
      })
      ..repeat();
  }

  Color _obtenerColorVariado(int indice) {
    List<Color> colores = [
      ColoresApp.azulPrimario,
      ColoresApp.moradoAcento,
      ColoresApp.verdeExito,
      Colors.orangeAccent,
      Colors.pinkAccent,
    ];
    return colores[indice % colores.length];
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: widget.esOscuro 
              ? [const Color(0xFF1A1A24), const Color(0xFF0D0D14)]
              : [const Color(0xFFE8F0FE), const Color(0xFFF3E8FE)],
        ),
      ),
      child: CustomPaint(
        painter: PintorFiguras(figuras: _figuras),
        size: Size.infinite,
      ),
    );
  }
}

class FiguraDatos {
  double x, y, tamano, rotacion;
  double velocidadX, velocidadY, velRotacion;
  int tipo;
  Color color;

  FiguraDatos({
    required this.x, required this.y, required this.tamano, 
    required this.velocidadX, required this.velocidadY, 
    required this.rotacion, required this.velRotacion,
    required this.tipo, required this.color,
  });
}

class PintorFiguras extends CustomPainter {
  final List<FiguraDatos> figuras;
  
  PintorFiguras({required this.figuras});

  @override
  void paint(Canvas canvas, Size size) {
    for (var f in figuras) {
      final paint = Paint()
        ..color = f.color
        ..style = PaintingStyle.fill;
        
      final centroX = f.x * size.width;
      final centroY = f.y * size.height;
      
      canvas.save();
      canvas.translate(centroX, centroY);
      canvas.rotate(f.rotacion);
      
      if (f.tipo == 0) { // Círculo
        canvas.drawCircle(Offset.zero, f.tamano / 2, paint);
      } else if (f.tipo == 1) { // Cuadrado redondeado
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: f.tamano, height: f.tamano),
            Radius.circular(f.tamano * 0.2)
          ),
          paint
        );
      } else { // Triángulo
        final path = Path();
        final r = f.tamano / 2;
        path.moveTo(0, -r);
        path.lineTo(r * 0.866, r * 0.5);
        path.lineTo(-r * 0.866, r * 0.5);
        path.close();
        // Suavizar las esquinas (truco visual con stroke/fill)
        canvas.drawPath(path, paint..strokeJoin = StrokeJoin.round);
      }
      
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant PintorFiguras oldDelegate) => true;
}
