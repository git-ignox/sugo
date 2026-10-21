import 'package:flutter/material.dart';
import '../core/tema_app.dart';

// WIDGET: BOTÓN 3D CON EFECTO ISOMÉTRICO
enum EstadoBoton {
  bloqueado, // "Ya llegaremos 😊"
  actual, // "Este es tu camino"
  completado,
  evento, // "Orgullo, no obligación"
}

class BotonIsometrico extends StatefulWidget {
  final EstadoBoton estado;
  final bool esPuntoControl;
  final int numero;
  final VoidCallback? alTocar;
  final double tamano;

  const BotonIsometrico({
    super.key,
    required this.estado,
    this.esPuntoControl = false,
    required this.numero,
    this.alTocar,
    this.tamano = 80,
  });

  @override
  State<BotonIsometrico> createState() => _EstadoBotonIsometrico();
}

class _EstadoBotonIsometrico extends State<BotonIsometrico>
    with SingleTickerProviderStateMixin {
// PROPIEDADES Y ANIMACIÓN
  bool _presionado = false;
  late AnimationController _controladorPulso;
  late Animation<double> _animacionPulso;

// CICLO DE VIDA
  @override
  void initState() {
    super.initState();

    // Animación de pulso para el nodo actual
    _controladorPulso = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _animacionPulso = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _controladorPulso, curve: Curves.easeInOut),
    );

    if (widget.estado == EstadoBoton.actual) {
      _controladorPulso.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controladorPulso.dispose();
    super.dispose();
  }

// LÓGICA VISUAL
  Color _obtenerColor() {
    switch (widget.estado) {
      case EstadoBoton.bloqueado:
        return ColoresApp.bloqueado;
      case EstadoBoton.actual:
        return widget.esPuntoControl
            ? ColoresApp.amarilloAtencion
            : ColoresApp.azulPrimario;
      case EstadoBoton.completado:
        return ColoresApp.verdeExito;
      case EstadoBoton.evento:
        return ColoresApp.verdeExito;
    }
  }

  Color _obtenerColorSombra() {
    return _obtenerColor().withValues(alpha: 0.4);
  }

  IconData _obtenerIcono() {
    if (widget.esPuntoControl) {
      return widget.estado == EstadoBoton.completado
          ? Icons.workspace_premium
          : Icons.verified;
    }

    switch (widget.estado) {
      case EstadoBoton.bloqueado:
        return Icons.lock;
      case EstadoBoton.actual:
        return Icons.play_arrow;
      case EstadoBoton.completado:
        return Icons.check;
      case EstadoBoton.evento:
        return Icons.star;
    }
  }

// INTERFAZ DE USUARIO
  @override
  Widget build(BuildContext context) {
    final escala = widget.estado == EstadoBoton.actual && !_presionado
        ? _animacionPulso.value
        : (_presionado ? 0.95 : 1.0);

    return GestureDetector(
      onTapDown: widget.estado != EstadoBoton.bloqueado
          ? (_) => setState(() => _presionado = true)
          : null,
      onTapUp: widget.estado != EstadoBoton.bloqueado
          ? (_) {
              setState(() => _presionado = false);
              widget.alTocar?.call();
            }
          : null,
      onTapCancel: () => setState(() => _presionado = false),
      child: AnimatedBuilder(
        animation: _animacionPulso,
        builder: (context, child) {
          return Transform.scale(
            scale: escala,
            child: SizedBox(
              width: widget.tamano,
              height: widget.tamano,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Capa de sombra (profundidad isométrica)
                  Positioned(
                    top: 4,
                    left: 4,
                    child: Container(
                      width: widget.tamano - 8,
                      height: widget.tamano - 8,
                      decoration: BoxDecoration(
                        color: _obtenerColorSombra(),
                        borderRadius:
                            BorderRadius.circular(TokensDiseno.radioL),
                      ),
                    ),
                  ),

                  // Cara principal
                  Container(
                    width: widget.tamano - 8,
                    height: widget.tamano - 8,
                    decoration: BoxDecoration(
                      color: _obtenerColor(),
                      borderRadius: BorderRadius.circular(TokensDiseno.radioL),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                        width: 2,
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Brillo (resplandor superior izquierdo)
                        Positioned(
                          top: 0,
                          left: 0,
                          right: widget.tamano * 0.4,
                          bottom: widget.tamano * 0.4,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0.3),
                                  Colors.transparent,
                                ],
                              ),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(TokensDiseno.radioL),
                              ),
                            ),
                          ),
                        ),

                        // Icono
                        Center(
                          child: Icon(
                            _obtenerIcono(),
                            color: Colors.white,
                            size: widget.tamano * 0.4,
                          ),
                        ),

                        // Insignia de número
                        if (!widget.esPuntoControl)
                          Positioned(
                            bottom: 4,
                            right: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(
                                    TokensDiseno.radioPildora),
                              ),
                              child: Text(
                                '${widget.numero}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
