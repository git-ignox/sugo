import 'dart:math' as math;
import 'package:flutter/material.dart';

class PantallaCargaAnimada extends StatefulWidget {
  final VoidCallback? alTerminar;
  const PantallaCargaAnimada({super.key, this.alTerminar});

  @override
  State<PantallaCargaAnimada> createState() => _PantallaCargaAnimadaState();
}

class _PantallaCargaAnimadaState extends State<PantallaCargaAnimada> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    );

    _controller.forward().then((_) {
      if (widget.alTerminar != null) {
        widget.alTerminar!();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: PintorCargaSugo(progreso: _controller.value),
              size: const Size(300, 100),
            );
          },
        ),
      ),
    );
  }
}

class PintorCargaSugo extends CustomPainter {
  final double progreso;
  PintorCargaSugo({required this.progreso});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red // Rojo solicitado
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10.0 // Líneas más gruesas (solicitado)
      ..strokeCap = StrokeCap.round;

    final centro = Offset(size.width / 2, size.height / 2);
    
    // Etapa 1: Aparición (0.0 - 0.2)
    // Etapa 2: Curvatura (0.2 - 0.4)
    // Etapa 3: Fusión a 'sugo' (0.4 - 0.7)
    // Etapa 4: Emoticon y guiño (0.7 - 1.0)

    if (progreso < 0.2) {
      _dibujarSimbolosEntrada(canvas, centro, progreso / 0.2, paint);
    } else if (progreso < 0.4) {
      _dibujarSimbolosCurvados(canvas, centro, (progreso - 0.2) / 0.2, paint);
    } else if (progreso < 0.7) {
      _dibujarTransformacionSugo(canvas, centro, (progreso - 0.4) / 0.3, paint);
    } else {
      _dibujarEstadoFinal(canvas, centro, (progreso - 0.7) / 0.3, paint);
    }
  }

  void _dibujarSimbolosEntrada(Canvas canvas, Offset centro, double t, Paint paint) {
    final espaciado = 50.0;
    for (int i = 0; i < 4; i++) {
      double tIndividual = (t * 4 - i).clamp(0.0, 1.0);
      if (tIndividual <= 0) continue;

      final x = centro.dx - 75 + (i * espaciado);
      final y = centro.dy;
      
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(Curves.easeOutBack.transform(tIndividual));
      canvas.rotate(math.pi * (1 - tIndividual) * 0.5);
      
      _dibujarSimbolo(canvas, i, paint);
      canvas.restore();
    }
  }

  void _dibujarSimbolo(Canvas canvas, int index, Paint paint) {
    const s = 15.0;
    switch (index) {
      case 0: // +
        canvas.drawLine(const Offset(-s, 0), const Offset(s, 0), paint);
        canvas.drawLine(const Offset(0, -s), const Offset(0, s), paint);
        break;
      case 1: // -
        canvas.drawLine(const Offset(-s, 0), const Offset(s, 0), paint);
        break;
      case 2: // ×
        canvas.drawLine(const Offset(-s, -s), const Offset(s, s), paint);
        canvas.drawLine(const Offset(s, -s), const Offset(-s, s), paint);
        break;
      case 3: // ÷
        canvas.drawLine(const Offset(-s, 0), const Offset(s, 0), paint);
        canvas.drawCircle(const Offset(0, -s), 2, paint..style = PaintingStyle.fill);
        canvas.drawCircle(const Offset(0, s), 2, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
        break;
    }
  }

  void _dibujarSimbolosCurvados(Canvas canvas, Offset centro, double t, Paint paint) {
    final espaciado = 50.0;
    final curveFactor = t * 8.0; // Curvatura más pronunciada
    
    for (int i = 0; i < 4; i++) {
      final x = centro.dx - 75 + (i * espaciado);
      final y = centro.dy;
      
      canvas.save();
      canvas.translate(x, y);
      _dibujarSimboloCurvado(canvas, i, curveFactor, paint);
      canvas.restore();
    }
  }

  void _dibujarSimboloCurvado(Canvas canvas, int index, double f, Paint paint) {
    const s = 15.0;
    final path = Path();
    switch (index) {
      case 0: // +
        path.moveTo(-s, 0);
        path.quadraticBezierTo(0, f, s, 0);
        canvas.drawPath(path, paint);
        path.reset();
        path.moveTo(0, -s);
        path.quadraticBezierTo(f, 0, 0, s);
        canvas.drawPath(path, paint);
        break;
      case 1: // -
        path.moveTo(-s, 0);
        path.quadraticBezierTo(0, f, s, 0);
        canvas.drawPath(path, paint);
        break;
      case 2: // ×
        path.moveTo(-s, -s);
        path.quadraticBezierTo(0, f, s, s);
        canvas.drawPath(path, paint);
        path.reset();
        path.moveTo(s, -s);
        path.quadraticBezierTo(f, 0, -s, s);
        canvas.drawPath(path, paint);
        break;
      case 3: // ÷
        path.moveTo(-s, 0);
        path.quadraticBezierTo(0, f, s, 0);
        canvas.drawPath(path, paint);
        canvas.drawCircle(const Offset(0, -s), 2, paint..style = PaintingStyle.fill);
        canvas.drawCircle(const Offset(0, s), 2, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
        break;
    }
  }

  void _dibujarTransformacionSugo(Canvas canvas, Offset centro, double t, Paint paint) {
    final espaciadoSimbolos = 50.0;
    final espaciadoLetras = 40.0;
    final startX = centro.dx - 75;
    final endX = centro.dx - 90;

    for (int i = 0; i < 4; i++) {
      final currentX = lerpDouble(startX + (i * espaciadoSimbolos), endX + (i * espaciadoLetras), t)!;
      final currentY = centro.dy;
      canvas.save();
      canvas.translate(currentX, currentY);
      _dibujarMorfismo(canvas, i, t, paint);
      canvas.restore();
    }
  }

  void _dibujarMorfismo(Canvas canvas, int index, double t, Paint paint) {
    const s = 15.0;
    final path = Path();
    switch (index) {
      case 0: // + -> s
        final topCurve = Path();
        topCurve.moveTo(lerpDouble(-s, s, t)!, lerpDouble(0, -s, t)!);
        topCurve.quadraticBezierTo(lerpDouble(0, -s, t)!, lerpDouble(15, -s, t)!, lerpDouble(s, -s, t)!, lerpDouble(0, 0, t)!);
        canvas.drawPath(topCurve, paint);
        final bottomCurve = Path();
        bottomCurve.moveTo(lerpDouble(0, -s, t)!, lerpDouble(-s, 0, t)!);
        bottomCurve.quadraticBezierTo(lerpDouble(15, s, t)!, lerpDouble(0, s, t)!, lerpDouble(0, s, t)!, lerpDouble(s, s, t)!);
        canvas.drawPath(bottomCurve, paint);
        break;
      case 1: // - -> u
        path.moveTo(-s, lerpDouble(0, -s, t)!);
        path.quadraticBezierTo(lerpDouble(0, 0, t)!, lerpDouble(15, s, t)!, s, lerpDouble(0, -s, t)!);
        path.lineTo(s, s);
        canvas.drawPath(path, paint);
        break;
      case 2: // × -> g
        canvas.drawArc(Rect.fromCircle(center: Offset(0, lerpDouble(0, -5, t)!), radius: s), 0, 2 * math.pi * lerpDouble(0.5, 1, t)!, false, paint);
        if (t > 0.4) {
          final tailT = (t - 0.4) * 1.6;
          final tailPath = Path();
          tailPath.moveTo(s, -5);
          tailPath.lineTo(s, 10);
          tailPath.quadraticBezierTo(s, 22 * tailT, 0, 22 * tailT);
          canvas.drawPath(tailPath, paint);
        }
        break;
      case 3: // ÷ -> o
        canvas.drawCircle(const Offset(0, 0), s, paint);
        final opacity = (1 - t * 2).clamp(0.0, 1.0);
        if (opacity > 0) {
          final dotPaint = Paint()..color = paint.color.withOpacity(opacity)..style = PaintingStyle.fill;
          canvas.drawCircle(const Offset(0, -s), 3, dotPaint);
          canvas.drawCircle(const Offset(0, s), 3, dotPaint);
        }
        break;
    }
  }

  void _dibujarEstadoFinal(Canvas canvas, Offset centro, double t, Paint paint) {
    final espaciadoLetras = 40.0;
    final startX = centro.dx - 90;
    
    for (int i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(startX + (i * espaciadoLetras), centro.dy);
      _dibujarLetraFinal(canvas, i, paint);
      canvas.restore();
    }
    
    final emoX = startX + (4 * espaciadoLetras) + 15;
    final emoY = centro.dy;
    final emoOpacity = t.clamp(0.0, 1.0);
    final emoPaint = Paint()
      ..color = paint.color.withOpacity(emoOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0
      ..strokeCap = StrokeCap.round;
    
    double eyeSize = 4.0; // Ojos más notorios
    // Parpadeo cíclico para que sea más evidente
    bool isWinking = (t > 0.2 && t < 0.4) || (t > 0.5 && t < 0.7) || (t > 0.8 && t < 0.95);
    
    // Ojo izquierdo
    canvas.drawCircle(Offset(emoX, emoY - 10), eyeSize, emoPaint..style = PaintingStyle.fill);
    
    // Ojo derecho (guiño)
    if (isWinking) {
       final winkPath = Path();
       winkPath.moveTo(emoX + 15, emoY - 7);
       winkPath.quadraticBezierTo(emoX + 22, emoY - 15, emoX + 30, emoY - 7);
       canvas.drawPath(winkPath, emoPaint..style = PaintingStyle.stroke..strokeWidth = 6);
    } else {
       canvas.drawCircle(Offset(emoX + 22, emoY - 10), eyeSize, emoPaint..style = PaintingStyle.fill);
    }
    
    final mouthPath = Path();
    mouthPath.moveTo(emoX, emoY + 5);
    mouthPath.quadraticBezierTo(emoX + 11, emoY + 20, emoX + 22, emoY + 5);
    canvas.drawPath(mouthPath, emoPaint..style = PaintingStyle.stroke);
  }

  void _dibujarLetraFinal(Canvas canvas, int index, Paint paint) {
    const s = 15.0;
    final path = Path();
    switch (index) {
      case 0: canvas.drawPath(_crearPathS(s), paint); break;
      case 1:
        path.moveTo(-s, -s); path.lineTo(-s, s - 5);
        path.quadraticBezierTo(-s, s, 0, s); path.quadraticBezierTo(s, s, s, s - 5);
        path.lineTo(s, -s); path.moveTo(s, 0); path.lineTo(s, s);
        canvas.drawPath(path, paint); break;
      case 2:
        canvas.drawCircle(const Offset(0, 0), s, paint);
        path.moveTo(s, 0); path.lineTo(s, s + 5);
        path.quadraticBezierTo(s, s + 15, 0, s + 15);
        canvas.drawPath(path, paint); break;
      case 3: canvas.drawCircle(const Offset(0, 0), s, paint); break;
    }
  }

  Path _crearPathS(double s) {
    final p = Path();
    p.moveTo(s, -s + 5); p.quadraticBezierTo(0, -s - 7, -s, -s + 5);
    p.quadraticBezierTo(-s, 0, 0, 0); p.quadraticBezierTo(s, 0, s, s - 5);
    p.quadraticBezierTo(0, s + 7, -s, s - 5);
    return p;
  }

  double? lerpDouble(num a, num b, double t) => a + (b - a) * t;

  @override
  bool shouldRepaint(covariant PintorCargaSugo oldDelegate) => oldDelegate.progreso != progreso;
}
