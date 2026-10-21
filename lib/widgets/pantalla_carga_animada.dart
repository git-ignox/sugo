import 'dart:math' as math;
import 'package:flutter/material.dart';

class PantallaCargaAnimada extends StatefulWidget {
  final VoidCallback? alTerminar;
  const PantallaCargaAnimada({super.key, this.alTerminar});

  @override
  State<PantallaCargaAnimada> createState() => _PantallaCargaAnimadaState();
}

class _PantallaCargaAnimadaState extends State<PantallaCargaAnimada>
    with SingleTickerProviderStateMixin {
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
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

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

  void _dibujarSimbolosEntrada(
      Canvas canvas, Offset centro, double t, Paint paint) {
    const espaciado = 50.0;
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
        canvas.drawCircle(
            const Offset(0, -s), 2, paint..style = PaintingStyle.fill);
        canvas.drawCircle(
            const Offset(0, s), 2, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
        break;
    }
  }

  void _dibujarSimbolosCurvados(
      Canvas canvas, Offset centro, double t, Paint paint) {
    const espaciado = 50.0;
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
        canvas.drawCircle(
            const Offset(0, -s), 2, paint..style = PaintingStyle.fill);
        canvas.drawCircle(
            const Offset(0, s), 2, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
        break;
    }
  }

  void _dibujarTransformacionSugo(
      Canvas canvas, Offset centro, double t, Paint paint) {
    const espaciadoSimbolos = 50.0;
    const espaciadoLetras = 40.0;
    final startX = centro.dx - 75;
    final endX = centro.dx - 90;

    for (int i = 0; i < 4; i++) {
      final currentX = lerpDouble(
          startX + (i * espaciadoSimbolos), endX + (i * espaciadoLetras), t)!;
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
        topCurve.moveTo(
            lerpDouble(-s, s * 0.8, t)!, lerpDouble(0, -s * 0.6, t)!);
        topCurve.quadraticBezierTo(
            lerpDouble(0, -s, t)!,
            lerpDouble(15, -s * 1.0, t)!,
            lerpDouble(s, 0, t)!,
            lerpDouble(0, 0, t)!);
        canvas.drawPath(topCurve, paint);
        final bottomCurve = Path();
        bottomCurve.moveTo(lerpDouble(0, 0, t)!, lerpDouble(-s, 0, t)!);
        bottomCurve.quadraticBezierTo(
            lerpDouble(15, s, t)!,
            lerpDouble(0, s * 1.1, t)!,
            lerpDouble(0, s * 1.1, t)!,
            lerpDouble(s * 0.8, s * 0.7, t)!);
        canvas.drawPath(bottomCurve, paint);
        break;
      case 1: // - -> u
        path.moveTo(-s * 0.9, lerpDouble(0, -s, t)!);
        path.lineTo(-s * 0.9, lerpDouble(0, s * 0.3, t)!);
        path.quadraticBezierTo(lerpDouble(0, 0, t)!,
            lerpDouble(15, s * 1.1, t)!, s * 0.9, lerpDouble(0, s * 0.3, t)!);
        path.lineTo(s * 0.9, lerpDouble(0, -s, t)!);
        canvas.drawPath(path, paint);
        break;
      case 2: // × -> g
        canvas.drawArc(
            Rect.fromCircle(
                center: Offset(0, lerpDouble(0, -s * 0.2, t)!),
                radius: s * 0.9),
            0,
            2 * math.pi * lerpDouble(0.5, 1, t)!,
            false,
            paint);
        if (t > 0.4) {
          final tailT = (t - 0.4) * 1.6;
          final tailPath = Path();
          tailPath.moveTo(s * 0.9, lerpDouble(0, -s * 0.2, t)!);
          tailPath.lineTo(s * 0.9, s * 1.2 * tailT);
          tailPath.quadraticBezierTo(
              s * 0.9, s * 2.2 * tailT, 0, s * 2.2 * tailT);
          canvas.drawPath(tailPath, paint);
        }
        break;
      case 3: // ÷ -> o
        canvas.drawCircle(const Offset(0, 0), s * 0.9, paint);
        final opacity = (1 - t * 2).clamp(0.0, 1.0);
        if (opacity > 0) {
          final dotPaint = Paint()
            ..color = paint.color.withOpacity(opacity)
            ..style = PaintingStyle.fill;
          canvas.drawCircle(const Offset(0, -s), 3, dotPaint);
          canvas.drawCircle(const Offset(0, s), 3, dotPaint);
        }
        break;
    }
  }

  void _dibujarEstadoFinal(
      Canvas canvas, Offset centro, double t, Paint paint) {
    const espaciadoLetras = 40.0;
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
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    double eyeRadius = 5.0;

    canvas.drawCircle(Offset(emoX, emoY - 10), eyeRadius,
        emoPaint..style = PaintingStyle.fill);

    double winkProgress = 0.0;
    if (t > 0.4 && t < 0.9) {
      // Guiño un poco más lento (0.4 a 0.9 = 0.5s)
      double winkT = (t - 0.4) / 0.5;
      winkProgress = math.sin(winkT * math.pi);
    }

    if (winkProgress > 0.0) {
      // currentHeight bajará como máximo hasta 1.5 en vez de 0.0
      // para que el ojo se deforme (apachurre) pero no se cierre en una línea tan cortada
      double minHeight = 1.5;
      double currentHeight =
          eyeRadius - ((eyeRadius - minHeight) * winkProgress);

      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(emoX + 22, emoY - 10),
              width: eyeRadius * 2,
              height: currentHeight * 2),
          emoPaint..style = PaintingStyle.fill);
    } else {
      canvas.drawCircle(Offset(emoX + 22, emoY - 10), eyeRadius,
          emoPaint..style = PaintingStyle.fill);
    }

    final mouthPath = Path();
    mouthPath.moveTo(emoX, emoY + 5);
    mouthPath.quadraticBezierTo(emoX + 11, emoY + 14, emoX + 22, emoY + 5);
    canvas.drawPath(
        mouthPath,
        emoPaint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8.0);
  }

  void _dibujarLetraFinal(Canvas canvas, int index, Paint paint) {
    const s = 15.0;
    final path = Path();
    switch (index) {
      case 0: // 's'
        path.moveTo(s * 0.8, -s * 0.6);
        path.quadraticBezierTo(s * 0.8, -s * 1.0, 0, -s * 1.0);
        path.quadraticBezierTo(-s * 0.8, -s * 1.0, -s * 0.8, -s * 0.3);
        path.quadraticBezierTo(-s * 0.8, s * 0.1, 0, s * 0.1);
        path.quadraticBezierTo(s * 0.8, s * 0.1, s * 0.8, s * 0.6);
        path.quadraticBezierTo(s * 0.8, s * 1.1, 0, s * 1.1);
        path.quadraticBezierTo(-s * 0.8, s * 1.1, -s * 0.8, s * 0.7);
        canvas.drawPath(path, paint);
        break;
      case 1: // 'u'
        path.moveTo(-s * 0.9, -s);
        path.lineTo(-s * 0.9, s * 0.3);
        path.quadraticBezierTo(-s * 0.9, s * 1.1, 0, s * 1.1);
        path.quadraticBezierTo(s * 0.9, s * 1.1, s * 0.9, s * 0.3);
        path.lineTo(s * 0.9, -s);
        canvas.drawPath(path, paint);
        break;
      case 2: // 'g'
        canvas.drawOval(
            Rect.fromCircle(center: const Offset(0, -s * 0.2), radius: s * 0.9),
            paint);
        path.moveTo(s * 0.9, -s * 0.2);
        path.lineTo(s * 0.9, s * 1.2);
        path.quadraticBezierTo(s * 0.9, s * 2.2, 0, s * 2.2);
        path.quadraticBezierTo(-s * 0.6, s * 2.2, -s * 0.8, s * 1.6);
        canvas.drawPath(path, paint);
        break;
      case 3: // 'o'
        canvas.drawCircle(const Offset(0, 0), s * 0.9, paint);
        break;
    }
  }

  double? lerpDouble(num a, num b, double t) => a + (b - a) * t;

  @override
  bool shouldRepaint(covariant PintorCargaSugo oldDelegate) =>
      oldDelegate.progreso != progreso;
}
