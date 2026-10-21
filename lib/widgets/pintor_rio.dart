import 'package:flutter/material.dart';

class PintorRioSerpenteante extends CustomPainter {
  final List<Offset> puntosDibujo;
  final double anchoPantalla;
  final List<double> separadoresVerticales;

  final pincelSombra = Paint()
    ..color = const Color.fromARGB(255, 0, 0, 0).withAlpha(31)
    ..strokeWidth = 90
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  final pincelRio = Paint()
    ..color = const Color(0xFF1CA7C4)
    ..strokeWidth = 80
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  final pincelOlas = Paint()
    ..color = Colors.white.withAlpha(153)
    ..strokeWidth = 6
    ..style = PaintingStyle.stroke;

  final pincelSeparador = Paint()
    ..color = Colors.black.withValues(alpha: 0.4)
    ..strokeWidth = 2.0
    ..style = PaintingStyle.stroke;

  PintorRioSerpenteante({
    required this.puntosDibujo,
    required this.anchoPantalla,
    required this.separadoresVerticales,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (puntosDibujo.isEmpty) return;

    _dibujarRio(canvas, size);
    _dibujarSeparadores(canvas, size);
    _dibujarOlas(canvas);
  }

  void _dibujarRio(Canvas canvas, Size size) {
    final p1 = puntosDibujo.first;
    final caminoRio = Path()..moveTo(p1.dx, p1.dy);

    const double desplazamientoBase = 6.0;
    const double desplazamientoSombra = desplazamientoBase;

    final caminoSombra = Path()
      ..moveTo(p1.dx + desplazamientoSombra, p1.dy + desplazamientoSombra);

    for (int i = 0; i < puntosDibujo.length - 1; i++) {
      final a = puntosDibujo[i];
      final b = puntosDibujo[i + 1];

      final c1 = Offset((a.dx + b.dx) / 2, a.dy);
      final c2 = Offset((a.dx + b.dx) / 2, b.dy);

      caminoRio.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, b.dx, b.dy);
      caminoSombra.cubicTo(
        c1.dx + desplazamientoSombra,
        c1.dy + desplazamientoSombra,
        c2.dx + desplazamientoSombra,
        c2.dy + desplazamientoSombra,
        b.dx + desplazamientoSombra,
        b.dy + desplazamientoSombra,
      );
    }

    canvas.drawPath(caminoSombra, pincelSombra);
    canvas.drawPath(caminoRio, pincelRio);
  }

  void _dibujarSeparadores(Canvas canvas, Size size) {
    const double anchoGuion = 8.0;
    const double espacioGuion = 8.0;

    for (final y in separadoresVerticales) {
      double inicioX = 0;
      while (inicioX < size.width) {
        canvas.drawLine(
          Offset(inicioX, y),
          Offset(inicioX + anchoGuion, y),
          pincelSeparador,
        );
        inicioX += anchoGuion + espacioGuion;
      }
    }
  }

  void _dibujarOlas(Canvas canvas) {
    for (int i = 0; i < puntosDibujo.length - 1; i++) {
      final a = puntosDibujo[i];
      final b = puntosDibujo[i + 1];
      final medio = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);

      final ola = Path()
        ..moveTo(medio.dx - 24, medio.dy)
        ..quadraticBezierTo(medio.dx, medio.dy - 14, medio.dx + 24, medio.dy);

      canvas.drawPath(ola, pincelOlas);
    }
  }

  @override
  bool shouldRepaint(covariant PintorRioSerpenteante viejoDelegado) {
    return viejoDelegado.puntosDibujo != puntosDibujo ||
        viejoDelegado.anchoPantalla != anchoPantalla ||
        viejoDelegado.separadoresVerticales != separadoresVerticales;
  }
}
