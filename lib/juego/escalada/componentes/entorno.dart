import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

// ELEMENTO: PAREDES LATERALES
class Pared extends PositionComponent {
  // Layers: back (dark/red) → front (light/beige) — painted in that order
  final Paint _paintBottom = Paint()..color = const Color(0xFFB54C37);
  final Paint _paintMiddle = Paint()..color = const Color(0xFFBC8B5E);
  final Paint _paintTop    = Paint()..color = const Color(0xFFC8B6A3);

  /// Inner edge faces left (set true for right-side wall).
  final bool esParedDerecha;

  Pared({
    required Vector2 position,
    required Vector2 size,
    this.esParedDerecha = false,
  }) : super(position: position, size: size);

  // Horizontal offset per layer — increase for more visible 3D separation
  static const double _shift = 9.0;

  // Irregular module heights — vary so the pinch pattern doesn't look tiled
  static const List<double> _alturas  = [180.0, 130.0, 215.0, 155.0, 200.0, 125.0];

  // How far the inner edge pinches inward at each module
  static const List<double> _pinches  = [20.0, 12.0, 24.0, 14.0, 18.0, 10.0];

  // Fractional vertical position of the pinch within a module (adds asymmetry)
  static const List<double> _pinchPos = [0.45, 0.55, 0.38, 0.60, 0.50, 0.48];

  @override
  void render(Canvas canvas) {
    // For the left wall layers shift left (-); for the right wall they shift right (+)
    // so depth always faces outward, away from the play area.
    final double dir = esParedDerecha ? 1.0 : -1.0;
    _drawLayer(canvas, _paintBottom, 0);
    _drawLayer(canvas, _paintMiddle, dir * _shift);
    _drawLayer(canvas, _paintTop,    dir * _shift * 2.0);
  }

  void _drawLayer(Canvas canvas, Paint paint, double dx) {
    final double w      = size.x;
    final double totalH = size.y;

    // Outer-edge x: straight vertical, flush with the screen edge
    final double outerX = esParedDerecha ? (w + dx) : dx;

    // Inner-edge x at wide point and at each pinch depth
    double innerWide(int i) => esParedDerecha
        ? dx
        : w + dx;

    double innerPinch(int i) {
      final double depth = _pinches[i % _pinches.length];
      return esParedDerecha ? (dx + depth) : (w + dx - depth);
    }

    // Build module-boundary Y positions top-down
    final List<double> bounds = [];
    double y = -_alturas[0];
    int k = 0;
    while (y <= totalH + _alturas.last) {
      bounds.add(y);
      y += _alturas[k % _alturas.length];
      k++;
    }
    bounds.add(y); // one extra to close off the bottom

    final Path path = Path();

    // 1. Outer edge: straight line from top to bottom
    path.moveTo(outerX, bounds.first);
    path.lineTo(outerX, bounds.last);

    // 2. Inner edge: bottom corner then zigzag up to top
    path.lineTo(innerWide(0), bounds.last);

    for (int i = bounds.length - 1; i >= 0; i--) {
      // Wide point at this boundary
      path.lineTo(innerWide(i), bounds[i]);

      // Pinch inside the module above (toward the top)
      if (i > 0) {
        final int m     = (i - 1) % _alturas.length;
        final double h  = _alturas[m];
        final double t  = _pinchPos[m % _pinchPos.length];
        final double yP = bounds[i - 1] + h * t;
        path.lineTo(innerPinch(m), yP);
      }
    }

    path.close();
    canvas.drawPath(path, paint);
  }
}

// ELEMENTO: SUELO
class Suelo extends PositionComponent {
  final Paint _paint = Paint()..color = const Color(0xFF8D6E63);

  Suelo({required Vector2 position, required Vector2 size})
      : super(position: position, size: size);

  @override
  void render(Canvas canvas) {
    canvas.drawRect(size.toRect(), _paint);
  }
}

// ELEMENTO: ROCAS Y AGARRES
class Roca extends PositionComponent {
  // Original palette colors (base red/brown earthtones)
  static final Color _colorSombra = const Color(0xFF8D3B2B); // Darker
  static final Color _colorBase = const Color(0xFFB54C37);   // Base
  static final Color _colorLuz = const Color(0xFFD26A55);    // Lighter highlight
  static final Color _colorTop = const Color(0xFFC8B6A3);    // Center flat patch

  static const double radioMin = 14.0;
  static const double radioMax = 26.0;

  static final _rng = math.Random();

  final double radio;
  final double _rotacion;
  final int    _lados; // Sharp polygons: 5, 6, 7 or 8 sides
  final int?   preguntaId;

  String? label;
  bool isCorrect = true;
  bool isFalling = false;
  double _fallSpeed = 0;
  final double _gravity = 800;

  Roca._create({
    required Vector2 position,
    required this.radio,
    required double rotacion,
    required int lados,
    this.preguntaId,
    this.label,
    this.isCorrect = true,
  })  : _rotacion = rotacion,
        _lados    = lados,
        super(position: position, size: Vector2.all(radio * 2));

  factory Roca({required Vector2 position, String? label, bool isCorrect = true, int? preguntaId}) {
     // Use strictly polygonal shapes (5 to 8 sides)
    final double r   = radioMin + _rng.nextDouble() * (radioMax - radioMin);
    final double rot = _rng.nextDouble() * math.pi * 2;
    final int lados = _rng.nextInt(4) + 5; 
    return Roca._create(
      position: position, 
      radio: r, 
      rotacion: rot, 
      lados: lados, 
      preguntaId: preguntaId,
      label: label, 
      isCorrect: isCorrect
    );
  }

  @override
  void update(double dt) {
    if (isFalling) {
      _fallSpeed += _gravity * dt;
      position.y += _fallSpeed * dt;
    }
    super.update(dt);
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(radio, radio);
    canvas.rotate(_rotacion);

    // Flat Shading panels calculation
    // Base polygon
    final Path polyBase = _sharpPolygon(radio, _lados);
    canvas.drawPath(polyBase, Paint()..color = _colorSombra);

    // Shift offset for highlight face (towards top-left)
    final double offsetLuz = radio * 0.15;
    
    // Main face
    final Path polyMain = _sharpPolygon(radio * 0.85, _lados);
    final Paint mainPaint = Paint()..color = _colorBase;
    
    // To give faceted look, we can draw the shifted main face
    canvas.save();
    canvas.translate(-offsetLuz, -offsetLuz);
    canvas.drawPath(polyMain, mainPaint);
    
    // Draw an even brighter smaller top face
    final Path polyTop = _sharpPolygon(radio * 0.5, _lados);
    // Add an inner rotation for irregularity
    canvas.rotate(0.2);
    canvas.drawPath(polyTop, Paint()..color = _colorLuz);
    
    canvas.restore(); // Undo translation for shading
    canvas.restore(); // Undo main rotation

    // Render label if present
    if (label != null) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace', // Gives a more rigid, blocky look if custom font isn't loaded
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      
      textPainter.paint(
        canvas, 
        Offset(radio - textPainter.width / 2, radio - textPainter.height / 2)
      );
    }
  }

  static Path _sharpPolygon(double r, int lados) {
    final double step = 2 * math.pi / lados;
    final path = Path();
    for (int i = 0; i < lados; i++) {
      final double ang = i * step;
      final double px = r * math.cos(ang);
      final double py = r * math.sin(ang);
      if (i == 0) {
        path.moveTo(px, py);
      } else {
        path.lineTo(px, py);
      }
    }
    path.close();
    return path;
  }
}

// ELEMENTO: CARTEL DE PREGUNTAS
class CartelPregunta extends PositionComponent {
  final String text;
  final Paint _paintSombra = Paint()..color = const Color(0xFF8D3B2B); // Bottom bevel
  final Paint _paintFondo = Paint()..color = const Color(0xFFC8B6A3); // Main bright top
  
  CartelPregunta({
    required this.text,
    required Vector2 position,
    required Vector2 size,
  }) : super(position: position, size: size, anchor: Anchor.center);

  @override
  void render(Canvas canvas) {
    // Sharp Polygon Base (Trapezoid or Beveled Rectangle)
    
    // Draw the shadow/bottom bevel block
    _drawBeveledRect(canvas, _paintSombra, size.x, size.y, offset: const Offset(4, 6));
    
    // Draw the main bright block
    _drawBeveledRect(canvas, _paintFondo, size.x, size.y, offset: Offset.zero);

    // Render Text (Blocky and sharp)
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Color(0xFF5D4037), // Dark brown text
          fontSize: 32,
          fontWeight: FontWeight.w900,
          fontFamily: 'monospace',
          letterSpacing: 2.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset((size.x - textPainter.width) / 2, (size.y - textPainter.height) / 2),
    );
  }

  void _drawBeveledRect(Canvas canvas, Paint paint, double w, double h, {required Offset offset}) {
    final Path path = Path();
    final double cut = 16.0; // The 45-degree angle cut length
    
    // Draws a rectangle with sharp angled corners
    path.moveTo(offset.dx + cut, offset.dy);
    path.lineTo(offset.dx + w - cut, offset.dy);
    path.lineTo(offset.dx + w, offset.dy + cut);
    path.lineTo(offset.dx + w, offset.dy + h - cut);
    path.lineTo(offset.dx + w - cut, offset.dy + h);
    path.lineTo(offset.dx + cut, offset.dy + h);
    path.lineTo(offset.dx, offset.dy + h - cut);
    path.lineTo(offset.dx, offset.dy + cut);
    path.close();

    canvas.drawPath(path, paint);
  }
}
