import 'package:flame/components.dart';
import 'package:flutter/material.dart';

// HUD: BARRA DE ENERGÍA VISUAL
class BarraEnergia extends PositionComponent {
  double porcentaje = 1.0;
  // Solid dark background instead of opacity
  final Paint _fondoPaint = Paint()..color = const Color(0xFF5D4037); 
  final Paint _rellenoPaint = Paint()..color = const Color(0xFF43A047);
  final Paint _bordePaint = Paint()
    ..color = const Color(0xFF3E2723)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4.0;
  void render(Canvas canvas) {
    super.render(canvas);
    
    // DIBUJO DE FONDO, RELLENO Y BORDE (Sharp Flat Shading)
    
    // 1. Drop shadow offset block for 3D effect (Solid color, no blur)
    final Rect shadowRect = Rect.fromLTWH(4, 4, size.x, size.y);
    canvas.drawRect(shadowRect, Paint()..color = const Color(0xFF3E2723));

    // 2. Base Background
    canvas.drawRect(size.toRect(), _fondoPaint);
    
    // 3. Energy Fill
    if (porcentaje < 0.3) {
      _rellenoPaint.color = const Color(0xFFE53935); // Solid flat red
    } else if (porcentaje < 0.6) {
      _rellenoPaint.color = const Color(0xFFFFB300); // Solid flat amber
    } else {
      _rellenoPaint.color = const Color(0xFF43A047); // Solid flat green
    }

    final double anchoRelleno = size.x * porcentaje;
    canvas.drawRect(Rect.fromLTWH(0, 0, anchoRelleno, size.y), _rellenoPaint);

    // 4. Highlight bevel for fill
    if (anchoRelleno > 0) {
       final Paint highlight = Paint()..color = Colors.white24; // Slight flat tint
       canvas.drawRect(Rect.fromLTWH(0, 0, anchoRelleno, size.y * 0.3), highlight);
    }

    // 5. Hard Border
    canvas.drawRect(size.toRect(), _bordePaint);
  }

  void actualizarEnergia(double actual, double maximo) {
    porcentaje = (actual / maximo).clamp(0.0, 1.0);
  }
}
