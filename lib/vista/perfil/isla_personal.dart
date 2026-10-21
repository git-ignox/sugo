import 'package:flutter/material.dart';
import 'dart:math' as math;

class IslaPersonal extends StatefulWidget {
  final String nombre;
  final int leccionesCompletadas;

  const IslaPersonal({
    super.key,
    this.nombre = 'Ignacio',
    this.leccionesCompletadas = 12,
  });

  @override
  State<IslaPersonal> createState() => _IslaPersonalState();
}

class _IslaPersonalState extends State<IslaPersonal> with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8), 
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Color _darken(Color color, [double amount = .1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }

  Widget _buildFloatingEarthChunk() {
    const size = 160.0;
    const thickness = 40.0;
    
    // Tierra y Pasto
    const topColor = Color(0xFF69F0AE); // Pasto vibrante
    const sideColor = Color(0xFF795548); // Tierra marrón

    List<BoxShadow> extrusionShadows = [];
    final darkSide = _darken(sideColor, 0.15);

    for (double i = 1; i <= thickness; i += 1.0) {
      extrusionShadows.add(
        BoxShadow(
          color: i > thickness * 0.2 ? darkSide : _darken(topColor, 0.2), // Las primeras capas simulan pasto cayendo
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
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: topColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: extrusionShadows,
        ),
        // Podríamos poner pequeños monumentos aquí rotados a -0.785
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 350,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1E1E2C), // Cielo oscuro superior
            Color(0xFF2C3E50), // Horizonte
          ],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Fondo con animaciones pasivas (Estrellas/Luciérnagas flotantes)
          ...List.generate(15, (index) {
            final random = math.Random(index);
            final startX = random.nextDouble() * 400 - 200;
            final startY = random.nextDouble() * 300 - 150;
            final speed = random.nextDouble() * 0.5 + 0.5;

            return AnimatedBuilder(
              animation: _animController,
              builder: (context, child) {
                final moveY = math.sin(_animController.value * math.pi * 2 * speed) * 15;
                return Transform.translate(
                  offset: Offset(startX, startY + moveY),
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3 + (random.nextDouble() * 0.4)),
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(color: Colors.white24, blurRadius: 4, spreadRadius: 2)
                      ],
                    ),
                  ),
                );
              },
            );
          }),

          // 2. La Isla Flotante (con levitación suave)
          AnimatedBuilder(
            animation: _animController,
            builder: (context, child) {
              final levitationY = math.sin(_animController.value * math.pi) * 10;
              return Transform.translate(
                offset: Offset(0, 50 + levitationY),
                child: _buildFloatingEarthChunk(),
              );
            },
          ),

          // 3. Avatar del Jugador parado en la isla
          AnimatedBuilder(
            animation: _animController,
            builder: (context, child) {
              final levitationY = math.sin(_animController.value * math.pi) * 10;
              return Positioned(
                bottom: 120 - levitationY, 
                child: Column(
                  children: [
                    // El avatar puede ser un icono o una imagen del usuario
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(color: const Color(0xFF69F0AE), width: 4),
                        boxShadow: const [
                          BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 5))
                        ],
                        image: const DecorationImage(
                          image: NetworkImage('https://api.dicebear.com/7.x/avataaars/png?seed=Ignacio'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Etiqueta de nombre estilo placa
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))
                        ],
                      ),
                      child: Text(
                        widget.nombre,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          
          // 4. Pequeños monumentos (frutos/gemas) orbitando o puestos en la isla
          AnimatedBuilder(
            animation: _animController,
            builder: (context, child) {
              final levitationY = math.sin((_animController.value + 0.5) * math.pi) * 8;
              return Positioned(
                bottom: 110 - levitationY,
                right: 60,
                child: const Icon(Icons.apple, color: Colors.redAccent, size: 32),
              );
            },
          ),
        ],
      ),
    );
  }
}
