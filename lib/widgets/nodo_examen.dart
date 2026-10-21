import 'package:flutter/material.dart';

class NodoExamen extends StatefulWidget {
  final double size;
  final Widget? child;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final double maxThickness;
  final bool isLocked;
  final bool isCompleted;
  final List<Color>? coloresTema;

  const NodoExamen({
    super.key,
    this.size = 110.0, // Más grande que los nodos normales
    this.child,
    this.onTap,
    this.onDoubleTap,
    this.maxThickness = 20.0,
    this.isLocked = false,
    this.isCompleted = false,
    this.coloresTema,
  });

  @override
  State<NodoExamen> createState() => _NodoExamenState();
}

class _NodoExamenState extends State<NodoExamen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300), 
      reverseDuration: const Duration(milliseconds: 600), // Caída pesada de jefe
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.bounceOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPointerDown(PointerDownEvent event) {
    if (widget.onTap != null && !widget.isLocked) {
      _controller.forward();
    }
  }

  void _onPointerUp(PointerUpEvent event) {
    if (widget.onTap != null && !widget.isLocked) {
      _controller.reverse();
      widget.onTap!();
    }
  }

  void _onPointerCancel(PointerCancelEvent event) {
    if (widget.onTap != null && !widget.isLocked) {
      _controller.reverse();
    }
  }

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
          borderRadius: BorderRadius.circular(8), // Borde ligeramente más afilado para el examen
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

  Color _muteColor(Color color) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withSaturation((hsl.saturation * 0.35).clamp(0.0, 1.0))
        .withLightness((hsl.lightness * 0.6).clamp(0.0, 1.0))
        .toColor();
  }

  @override
  Widget build(BuildContext context) {
    Color baseColor;
    Color middleColor;
    Color topColor;

    if (widget.coloresTema != null && widget.coloresTema!.isNotEmpty) {
      final tema = widget.coloresTema!;
      if (tema.length >= 3) {
        baseColor = tema[0];
        middleColor = tema[1];
        topColor = tema[2];
      } else if (tema.length == 2) {
        baseColor = tema[0];
        middleColor = tema[1];
        topColor = tema[1];
      } else {
        topColor = tema[0];
        middleColor = _darken(tema[0], 0.15);
        baseColor = _darken(tema[0], 0.3);
      }

      if (widget.isLocked) {
        baseColor = _muteColor(baseColor);
        middleColor = _muteColor(middleColor);
        topColor = _muteColor(topColor);
      }
    } else {
      // Paletas de color basadas únicamente en piedras (Pizarra, Obsidiana, Mármol)
      
      // Piedra Pizarra / Granito (Disponible)
      const baseColorAvailable = Color(0xFF64748B);
      const middleColorAvailable = Color(0xFF94A3B8);
      const topColorAvailable = Color(0xFFCBD5E1);
      
      // Obsidiana (Bloqueado)
      const baseColorLocked = Color(0xFF0F172A);
      const middleColorLocked = Color(0xFF1E293B);
      const topColorLocked = Color(0xFF334155);

      // Mármol Blanco Brillante (Completado)
      const baseColorCompleted = Color(0xFFCBD5E1); 
      const middleColorCompleted = Color(0xFFE2E8F0); 
      const topColorCompleted = Color(0xFFF8FAFC);  

      baseColor = widget.isLocked ? baseColorLocked : (widget.isCompleted ? baseColorCompleted : baseColorAvailable);
      middleColor = widget.isLocked ? middleColorLocked : (widget.isCompleted ? middleColorCompleted : middleColorAvailable);
      topColor = widget.isLocked ? topColorLocked : (widget.isCompleted ? topColorCompleted : topColorAvailable);
    }

    return GestureDetector(
      onDoubleTap: widget.onDoubleTap,
      child: Listener(
        onPointerDown: _onPointerDown,
        onPointerUp: _onPointerUp,
        onPointerCancel: _onPointerCancel,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final progress = _animation.value;

          // Tamaños de las 5 capas del octaedro (diamante escalonado)
          final peakSize = widget.size * 0.45;
          final midSize = widget.size * 0.75;
          final baseSize = widget.size * 1.0;

          // Grosores en proyección local (aumentados para mayor pendiente y visibilidad de la base)
          const thickness = 15.0; 
          const localToScreenY = 0.764;

          // La distancia exacta para apilar sin huecos (forma sólida)
          const spreadOffset = thickness * localToScreenY;
          
          // Expansión dinámica al presionar
          final dynamicSpread = spreadOffset + (widget.maxThickness * progress * 0.5);

          // Posiciones en Y calculadas hacia abajo (positivas) y hacia arriba (negativas) desde la Base
          const baseY = 40.0;
          final bottomMidY = baseY + dynamicSpread;
          final bottomPeakY = baseY + (dynamicSpread * 2);
          
          final topMidY = baseY - dynamicSpread;
          final topPeakY = baseY - (dynamicSpread * 2);

          return SizedBox(
            width: widget.size * 2.0,
            height: widget.size * 2.5 + widget.maxThickness * 2, // Más alto por tener 5 capas
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 1. Bottom Peak (Más bajo en Z, dibujado primero)
                Transform.translate(
                  offset: Offset(0, bottomPeakY),
                  child: _buildIsometricTile(
                    color: baseColor, 
                    currentSize: peakSize,
                    thickness: thickness,
                  ),
                ),
                
                // 2. Bottom Mid
                Transform.translate(
                  offset: Offset(0, bottomMidY),
                  child: _buildIsometricTile(
                    color: middleColor, 
                    currentSize: midSize,
                    thickness: thickness,
                  ),
                ),
                
                // 3. Base (Capa central más ancha)
                Transform.translate(
                  offset: const Offset(0, baseY),
                  child: _buildIsometricTile(
                    color: baseColor, // Mismo color que base para dar peso
                    currentSize: baseSize,
                    thickness: thickness,
                  ),
                ),

                // 4. Top Mid
                Transform.translate(
                  offset: Offset(0, topMidY),
                  child: _buildIsometricTile(
                    color: middleColor,
                    currentSize: midSize,
                    thickness: thickness,
                  ),
                ),

                // 5. Top Peak (Más alto en Z, dibujado al final)
                Transform.translate(
                  offset: Offset(0, topPeakY),
                  child: _buildIsometricTile(
                    color: topColor,
                    currentSize: peakSize,
                    thickness: thickness,
                    content: widget.isLocked 
                        ? const Icon(Icons.lock, color: Colors.white70, size: 24)
                        : Transform.scale( 
                            scale: 0.8,
                            child: widget.child ?? const Icon(Icons.stars_rounded, color: Colors.black87, size: 36),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ));
  }
}
