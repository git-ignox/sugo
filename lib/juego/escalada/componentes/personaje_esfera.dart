import 'package:flame/components.dart';
import 'package:flutter/material.dart';

// COMPONENTE: ESFERA DE ACCIÓN (MANO)
class PersonajeEsfera extends PositionComponent {
  final Paint _paint;
  final Paint _bordePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.0
    ..color = Colors.white;
    
  final double radio;
  bool esActivo = false;
  
  // Smooth movement
  Vector2? targetPosition;
  final double moveSpeed = 20.0; // Faster lerp for more responsive feel

  PersonajeEsfera({
    required Color color, 
    this.radio = 18.0,
  }) : _paint = Paint()..color = color,
       super(size: Vector2.all(radio * 2));
       
// CICLO DE ACTUALIZACIÓN (MOVIMIENTO SUAVE)
  @override
  void update(double dt) {
    super.update(dt);
    
    // Smooth lerp to target if set
    if (targetPosition != null) {
      Vector2 diff = targetPosition! - position;
      if (diff.length > 0.5) { // Smaller threshold for more accuracy
        position += diff * moveSpeed * dt;
      } else {
        position = targetPosition!; // Snap to target
        targetPosition = null; // Clear target
      }
    }
  }

// RENDERIZADO Y ASPECTO VISUAL
  @override
  void render(Canvas canvas) {
    _paint.color = _paint.color.withOpacity(1.0);
    canvas.drawCircle(Offset(size.x / 2, size.y / 2), radio, _paint);
    
    // Brillo/Reflejo simple
    final Paint brillo = Paint()..color = Colors.white.withOpacity(0.5);
    canvas.drawCircle(Offset(size.x / 2 + 4, size.y / 2 - 4), 4, brillo);

    // Borde indicador de turno
    if (esActivo) {
       canvas.drawCircle(Offset(size.x / 2, size.y / 2), radio + 2, _bordePaint);
    }
  }

  void teletransportar(Vector2 nuevaPosicion) {
    // Change to smooth movement
    targetPosition = nuevaPosicion;
  }

  void setActivo(bool activo) {
    esActivo = activo;
  }
}
