import 'package:flutter/material.dart';

class NodoEventoGlobal extends StatelessWidget {
  final double size;
  final Widget? child; // Aquí irá el SVG del árbol que cargará el usuario
  final double progress; // Progreso de sanación de la comunidad (0.0 a 1.0)

  const NodoEventoGlobal({
    super.key,
    this.size = 180.0,
    this.child,
    this.progress = 0.0,
  });

  Color _darken(Color color, [double amount = .1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }

  Widget _buildIsometricTile({
    required Color color,
    required double currentSize,
    required double thickness,
    Widget? content,
  }) {
    final sideColor = _darken(color, 0.15);
    List<BoxShadow> extrusionShadows = [];
    
    for (double i = 1; i <= thickness; i += 1.0) {
      extrusionShadows.add(
        BoxShadow(
          color: sideColor,
          offset: Offset(i, i),
          blurRadius: 0,
          spreadRadius: 0,
        ),
      );
    }

    return Transform(
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001) 
        ..rotateX(1.0) 
        ..rotateZ(0.785), 
      alignment: Alignment.center,
      child: Container(
        width: currentSize,
        height: currentSize,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16), // Borde suave y masivo
          boxShadow: extrusionShadows,
        ),
        child: content != null
            ? Transform.rotate(
                angle: -0.785,
                child: Center(child: content),
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Paleta de piedra ancestral para el evento global
    const baseColor = Color(0xFF64748B);
    const middleColor = Color(0xFF94A3B8);
    const topColor = Color(0xFFCBD5E1);

    final midSize = size * 0.9;
    final topSize = size * 0.7;

    const localToScreenY = 0.764;
    const thicknessBase = 15.0;
    const thicknessMid = 12.0;
    const thicknessTop = 8.0;

    const baseY = 40.0 + (thicknessMid * localToScreenY) + (thicknessTop * localToScreenY);
    const midY = 40.0 + (thicknessTop * localToScreenY);
    const topY = 40.0;

    return SizedBox(
      width: size * 2.0,
      height: size * 2.0 + 80.0,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // 1. Base Inmensa
          Transform.translate(
            offset: const Offset(0, baseY),
            child: _buildIsometricTile(
              color: baseColor,
              currentSize: size,
              thickness: thicknessBase,
            ),
          ),
          
          // 2. Capa Media
          Transform.translate(
            offset: const Offset(0, midY),
            child: _buildIsometricTile(
              color: middleColor,
              currentSize: midSize,
              thickness: thicknessMid,
            ),
          ),

          // 3. Pedestal Superior (Donde va el árbol)
          Transform.translate(
            offset: const Offset(0, topY),
            child: _buildIsometricTile(
              color: topColor,
              currentSize: topSize,
              thickness: thicknessTop,
              content: const SizedBox(), // El árbol no lo rotamos isométricamente, lo pondremos flotando 2D
            ),
          ),

          // 4. El Árbol (Vector 2D plano a cámara, puesto sobre el pedestal)
          if (child != null)
            Positioned(
              bottom: 60.0, // Flotando justo sobre el pedestal
              child: SizedBox(
                width: size * 1.5,
                height: size * 1.5,
                child: child, // Aquí irá tu vector
              ),
            )
          else
            // Placeholder si no hay vector cargado
            Positioned(
              bottom: 80.0,
              child: Column(
                children: [
                  Icon(Icons.park_outlined, size: 60, color: Colors.green.withOpacity(0.5)),
                  const SizedBox(height: 8),
                  const Text(
                    'Espacio para\nÁrbol Vectorial',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

          // 5. Interfaz Comunitaria (Barra de Sanación Flotante)
          Positioned(
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green.shade400, width: 2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.healing, color: Colors.greenAccent, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Sanación: ${(progress * 100).toInt()}%',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
