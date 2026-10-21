import 'package:flutter/material.dart';

class NodoIsometrico extends StatefulWidget {
  final double size;
  final Widget? child;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final double maxThickness;
  final bool isLocked;
  final bool isCompleted;
  final int repetitionLevel;
  final List<Color>? coloresTema;

  const NodoIsometrico({
    super.key,
    this.size = 90.0, // Un poco más grande para compensar las capas más pequeñas
    this.child,
    this.onTap,
    this.onDoubleTap,
    this.maxThickness = 30.0, // Qué tanto se despliegan al presionar
    this.isLocked = false,
    this.isCompleted = false,
    this.repetitionLevel = 0,
    this.coloresTema,
  });

  @override
  State<NodoIsometrico> createState() => _NodoIsometricoState();
}

class _NodoIsometricoState extends State<NodoIsometrico>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300), // Subida mágica más pausada
      reverseDuration: const Duration(milliseconds: 500), // Caída con peso
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic, // Subida suave y orgánica
      reverseCurve: Curves.bounceOut, // Rebote al chocar contra la base (caída)
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPointerDown(PointerDownEvent event) {
    if (widget.onTap != null && !widget.isLocked) {
      _controller.forward(); // Inicia el despliegue
    }
  }

  void _onPointerUp(PointerUpEvent event) {
    if (widget.onTap != null && !widget.isLocked) {
      _controller.reverse(); // Regresa a estar pegadas
      widget.onTap!();
    }
  }

  void _onPointerCancel(PointerCancelEvent event) {
    if (widget.onTap != null && !widget.isLocked) {
      _controller.reverse();
    }
  }

  Widget _buildIsometricTile({
    required Color color,
    required double currentSize,
    required double thickness,
    Widget? content,
  }) {
    final sideColor = _darken(color, 0.2);
    
    List<BoxShadow> extrusionShadows = [];
    
    // Capas de sombra para crear la extrusión 3D (bloque sólido)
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
          borderRadius: BorderRadius.circular(10), // Borde suave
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

  Color _darken(Color color, [double amount = .1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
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
      if (widget.isLocked) {
        baseColor = const Color(0xFF455A64);  // Gris piedra oscuro
        middleColor = const Color(0xFF5D4037); // Marrón tierra oscuro
        topColor = const Color(0xFF78909C);    // Pasto seco/grisáceo
      } else {
        baseColor = const Color(0xFF78909C);  // Gris piedra
        middleColor = const Color(0xFF8D6E63); // Marrón tierra
        topColor = const Color(0xFF4CAF50);    // Verde pasto
      }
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
          // El progreso va de 0.0 (pegadas) a 1.0 (desplegadas)
          final progress = _animation.value;

          // Tamaños concéntricos (decrecientes)
          final baseSize = widget.size;
          final middleSize = widget.size * 0.82;
          final topSize = widget.size * 0.64;

          // Grosores de los bloques en la proyección local
          const baseThickness = 14.0;
          const middleThickness = 12.0;
          const topThickness = 10.0;

          // Factor de conversión aproximado de unidad local a píxeles en pantalla vertical (Y)
          const localToScreenY = 0.764;

          // Distancia mínima para que los bloques parezcan apilados uno sobre otro sin tapar los bordes
          const minSpreadMiddle = (middleThickness * localToScreenY);
          const minSpreadTop = (topThickness * localToScreenY);

          // Separación dinámica
          final spreadMiddle = minSpreadMiddle + (widget.maxThickness * progress);
          final spreadTop = minSpreadTop + (widget.maxThickness * progress);

          // Determinar qué capas dibujar según el nivel de excavación (repetitionLevel)
          // Nivel 0: 3 capas (Pasto en la cima)
          // Nivel 1: 2 capas (Piedra media)
          // Nivel >= 2: 1 capa (Piedra base)
          final bool drawTop = !widget.isCompleted || widget.repetitionLevel == 0;
          final bool drawMid = !widget.isCompleted || widget.repetitionLevel <= 1;

          return SizedBox(
            // El contenedor debe ser suficientemente grande para alojar la expansión
            width: widget.size * 2.0,
            height: widget.size * 2.0 + widget.maxThickness * 2,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 1. Capa Base (Siempre se dibuja)
                Transform.translate(
                  offset: const Offset(0, 20), // Centro base 
                  child: _buildIsometricTile(
                    color: baseColor, 
                    currentSize: baseSize,
                    thickness: baseThickness,
                    content: (!drawMid) ? _buildMainContent() : null,
                  ),
                ),
                
                // 2. Capa Media (Se excava en nivel >= 2)
                if (drawMid)
                  Transform.translate(
                    offset: Offset(0, 20 - spreadMiddle),
                    child: _buildIsometricTile(
                      color: middleColor, 
                      currentSize: middleSize,
                      thickness: middleThickness,
                      content: (!drawTop) ? _buildMainContent() : null,
                    ),
                  ),
                
                // 3. Capa Superior (Se excava en nivel >= 1)
                if (drawTop)
                  Transform.translate(
                    offset: Offset(0, 20 - spreadMiddle - spreadTop),
                    child: _buildIsometricTile(
                      color: topColor,
                      currentSize: topSize,
                      thickness: topThickness,
                      content: _buildMainContent(),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    ));
  }

  Widget _buildMainContent() {
    if (widget.isLocked) {
      return const Icon(Icons.lock, color: Colors.black54, size: 24);
    }
    
    // Si llegamos a la base y el nivel es 3, hemos desenterrado el fragmento de medalla
    if (widget.isCompleted && widget.repetitionLevel >= 3) {
      return Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Transform.scale(
            scale: 0.9,
            child: const Icon(Icons.extension, color: Color(0xFFFBBF24), size: 44, shadows: [
              Shadow(color: Colors.black45, blurRadius: 4, offset: Offset(0, 2))
            ]), // Pieza de rompecabezas dorada (fragmento de medalla)
          ),
          // El icono original de la lección flotando en la base como identificador
          if (widget.child != null)
            Positioned(
              bottom: -15,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))
                  ],
                ),
                child: Transform.scale(
                  scale: 0.5,
                  child: widget.child,
                ),
              ),
            ),
        ],
      );
    }

    return Transform.scale( 
      scale: 0.8,
      child: widget.child,
    );
  }
}


