import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'personaje_esfera.dart';

// COMPONENTE: ROBOT JUGADOR (MULTIPARTE)
class PersonajeRobot extends PositionComponent with HasGameRef {

  bool turnoIzquierda = true;

  final Paint _paintBrazo = Paint()
    ..color = const Color(0xFF00838F) // Same as Body
    ..style = PaintingStyle.stroke
    ..strokeWidth = 14.0
    ..strokeCap = StrokeCap.round;

  final Paint _paintArticulacion = Paint()
    ..color = const Color(0xFF006064)
    ..style = PaintingStyle.fill;

  late PersonajeEsfera manoIzquierda;
  late PersonajeEsfera manoDerecha;
  late CuerpoRobot cuerpo;

  double _velocidadAngular = 0.0;
  double _anguloCuerpo = 0.0;
  Vector2 velocidad = Vector2.zero();
  final double gravedad = 200.0;
  
  bool manoIzquierdaAgarrada = false;
  bool manoDerechaAgarrada = false;
// INICIALIZACIÓN
  PersonajeRobot(Vector2 sizeCava) : super(size: sizeCava) {
    manoIzquierda = PersonajeEsfera(color: const Color(0xFF006064), radio: 15.0)
      ..position = Vector2(size.x * 0.4, size.y * 0.8)
      ..anchor = Anchor.center;
    manoIzquierda.setActivo(false);

    manoDerecha = PersonajeEsfera(color: const Color(0xFF006064), radio: 15.0)
      ..position = Vector2(size.x * 0.6, size.y * 0.8)
      ..anchor = Anchor.center;
    manoDerecha.setActivo(false);

    cuerpo = CuerpoRobot()..position = Vector2(0, 30);
  }

  @override
  Future<void> onLoad() async {
    add(manoIzquierda);
    add(manoDerecha);
    add(cuerpo);
  }
  
// ACTUALIZACIÓN Y FÍSICA (PÉNDULO Y CAÍDA)
  @override
  void update(double dt) {
    if (!manoIzquierdaAgarrada && !manoDerechaAgarrada) {
       // Free fall
       velocidad.y += gravedad * dt;
       position += velocidad * dt;
    } else {
       // Gripped
       velocidad = Vector2.zero();
    }
    
    // 2. Apply Gravity to Hands (Dangle) if not active (dragging) and not gripped
    // We need to know if we are dragging them. 'esActivo' usually means "selected/dragging".
    // mano.esActivo is true when dragging.
    
    if (!manoIzquierda.esActivo && !manoIzquierdaAgarrada && manoIzquierda.targetPosition == null) {
        // Apply gravity relative to shoulder?
        // Simple: just push y down until max length from shoulder.
        // Shoulder position: 
        Vector2 offsetIzq = Vector2(-50, 0)..rotate(_anguloCuerpo);
        Vector2 hombroIzq = (cuerpo.position + offsetIzq);
        
        // Hand local pos
        Vector2 manoPos = manoIzquierda.position;
        
        // Gravity effect
        manoPos.y += 300 * dt; // Faster gravity for hands
        
        // Constraint: Max length 120 (Arm length)
        Vector2 diff = manoPos - hombroIzq;
        if (diff.length > 120) {
            diff = diff.normalized() * 120;
            manoPos = hombroIzq + diff;
        }
        manoIzquierda.position = manoPos;
    }
    
    if (!manoDerecha.esActivo && !manoDerechaAgarrada && manoDerecha.targetPosition == null) {
         Vector2 offsetDer = Vector2(50, 0)..rotate(_anguloCuerpo);
         Vector2 hombroDer = (cuerpo.position + offsetDer);
         
         Vector2 manoPos = manoDerecha.position;
         manoPos.y += 300 * dt;
         
         Vector2 diff = manoPos - hombroDer;
         if (diff.length > 120) {
             diff = diff.normalized() * 120;
             manoPos = hombroDer + diff;
         }
         manoDerecha.position = manoPos;
    }

    super.update(dt);
    // El cuerpo sigue el punto medio de las manos
    // Si ambas manos están sueltas, el cuerpo cae (position += vel).
    // Si una mano está agarrada, el cuerpo "cuelga" de ella?
    // Logica actual: 'cuerpo.position' se sobreescribe aqui.
    // Esto anula la fisica de caida global si no tenemos cuidado.
    // Si caemos, 'position' (global transform) cambia. 'cuerpo' es hijo.
    // Si 'cuerpo.position' se basa en manos (hijos), y manos se mueven con 'position'...
    // Es un ciclo.
    
    // Better logic:
    // If gripped: Body hangs from gripped hand(s).
    // If falling: Body is falling. Hands follow body (relative pos constant? or simulating drag?).
    
    // Current logic:
    // cuerpo.position = midpoint(hands) + offset.
    // Movement of 'position' moves everything.
    // If we simply update 'position', hands move with it.
    // So 'midpoint' stays logic relative to parent.
    // This seems fine for simple falling.
    
    Vector2 puntoMedio = (manoIzquierda.position + manoDerecha.position) / 2;
    cuerpo.position = puntoMedio + Vector2(0, 20); 

    // FÍSICA DE PÉNDULO (ROTACIÓN)
    // Target angle 0 (vertical)
    const double gPendulo = 10.0;
    const double amortiguacion = 0.95;

    // Calcular aceleracion angular basada en la gravedad (pendulo simple)
    // acc = - (g / L) * sin(theta)
    double aceleracionAngular = -gPendulo * sin(_anguloCuerpo);
    
    // Si las manos estan muy desniveladas, el cuerpo podria inclinarse un poco
    double diferenciaAltura = manoDerecha.position.y - manoIzquierda.position.y;
    double anguloTarget = diferenciaAltura * 0.005; // Leve inclinacion si manos desniveladas

    aceleracionAngular += (anguloTarget - _anguloCuerpo) * 2.0;

    _velocidadAngular += aceleracionAngular * dt;
    _velocidadAngular *= amortiguacion;
    _anguloCuerpo += _velocidadAngular * dt;

    cuerpo.angle = _anguloCuerpo;
  }
  
// LÓGICA DE AGARRE Y MOVIMIENTO
  void setManoIzquierdaAgarrada(bool valor) {
    manoIzquierdaAgarrada = valor;
  }

  void setManoDerechaAgarrada(bool valor) {
    manoDerechaAgarrada = valor;
  }

  void moverManoIzquierda(Vector2 globalDestino) {
    // Convert Global to Local
    Vector2 localDestino = globalDestino - position;
    manoIzquierda.teletransportar(localDestino);
    manoIzquierda.setActivo(true);
    manoDerecha.setActivo(false);
    // If moving, we lose grip? User said "solo no si te agarras".
    // If we are actively moving it (dragging), it is NOT grabbing the wall yet.
    setManoIzquierdaAgarrada(false);
  }

  void moverManoDerecha(Vector2 globalDestino) {
    Vector2 localDestino = globalDestino - position;
    manoDerecha.teletransportar(localDestino);
    manoDerecha.setActivo(true);
    manoIzquierda.setActivo(false);
    setManoDerechaAgarrada(false);
  }
  
  @override
  void render(Canvas canvas) {
    if (isMounted) {
       // Calcular posicion hombros rotados usando los anchors del cuerpo procedural
       // El cuerpo procedural tiene articulaciones en +/- 50 (escala 100 base)
       // Anchor es center (0,0 relativo al parent si no se ajusta, pero Components tienen su sistema)
       
       // CuerpoRobot es un PositionComponent. Sus hijos son relativos a él.
       // ArticulacionIzq esta en (-50, 0) relativo al centro del cuerpo.
       
       Vector2 offsetIzq = Vector2(-50, 0); 
       offsetIzq.rotate(_anguloCuerpo);
       Offset hombroIzq = (cuerpo.position + offsetIzq).toOffset();

       Vector2 offsetDer = Vector2(50, 0);
       offsetDer.rotate(_anguloCuerpo);
       Offset hombroDer = (cuerpo.position + offsetDer).toOffset();

       Offset posManoIzq = manoIzquierda.position.toOffset();
       Offset posManoDer = manoDerecha.position.toOffset();
       
       _dibujarBrazoArticulado(canvas, hombroIzq, posManoIzq);
       _dibujarBrazoArticulado(canvas, hombroDer, posManoDer);
    }
    super.render(canvas); 
  }

  void _dibujarBrazoArticulado(Canvas canvas, Offset inicio, Offset fin) {
      Offset codo = (inicio + fin) / 2;
      
      // Dibujar segmentos
      canvas.drawLine(inicio, codo, _paintBrazo);
      canvas.drawLine(codo, fin, _paintBrazo);
      
      // Articulación (Codo) - Slightly smaller (10.0)
      canvas.drawCircle(codo, 10.0, _paintArticulacion);
  }



  void soltarManos() {
    // Reset visual state. Note: targetPosition is NOT cleared here
    // to allow 'move to tap' animations to finish their flight.
    manoIzquierda.setActivo(false);
    manoDerecha.setActivo(false);
  }
}

// CUERPO PROCEDURAL DEL ROBOT
class CuerpoRobot extends PositionComponent {
  // Config
  static const double baseScale = 100.0; 
  
  // Colors
  // Reference Image Match
  final Paint _paintCuerpo = Paint()..color = const Color(0xFF00838F); // Cyan 800 (Teal Oscuro)
  final Paint _paintArticulacion = Paint()..color = const Color(0xFF006064); // Cyan 900 (Más oscuro)
  final Paint _paintVisor = Paint()..color = const Color(0xFF000000); // Negro Puro
  
  // Ojos (Bright Cyan / Light Blue) - SOLID COLOR
  final Paint _paintOjosBase = Paint()
    ..color = const Color(0xFF40C4FF) 
    ..style = PaintingStyle.fill;
    
  // Animation State
  double _blinkTimer = 2.0;
  bool _isBlinking = false;
  double _blinkProgress = 0.0; 
  final double _blinkDuration = 0.2; 
  final Random _rng = Random();

  CuerpoRobot() : super(anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    // Blink logic
    if (_isBlinking) {
      _blinkProgress += dt;
      if (_blinkProgress >= _blinkDuration) {
        _isBlinking = false;
        _blinkTimer = _rng.nextDouble() * 3.0 + 1.0; 
      }
    } else {
      _blinkTimer -= dt;
      if (_blinkTimer <= 0) {
        _isBlinking = true;
        _blinkProgress = 0.0;
      }
    }
  }
  
  @override
  void render(Canvas canvas) {
     // Render Order:
     
     // 1. Articulaciones (Detras)
     // Adjusted for body (100 width)
     canvas.drawCircle(const Offset(-50, 0), 14, _paintArticulacion); 
     canvas.drawCircle(const Offset(50, 0), 14, _paintArticulacion);
     
     // 2. Cuerpo Principal
     // Capsula: 100x50 (2:1 Ratio). Radius 25.
     final RRect cuerpoRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 100, height: 50), 
        const Radius.circular(25)
     );
     canvas.drawRRect(cuerpoRect, _paintCuerpo);
     
     // 3. Visor
     // Inside body. 80x30. Radius 15.
     final RRect visorRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 80, height: 30), 
        const Radius.circular(15)
     );
     canvas.drawRRect(visorRect, _paintVisor);
     
     // 4. Ojos 
     // Tall vertical pills. Solid color.
     double currentScaleY = 1.0;
     if (_isBlinking) {
        double t = (_blinkProgress / _blinkDuration).clamp(0.0, 1.0);
        currentScaleY = 1.0 - sin(t * pi);
        if (currentScaleY < 0.1) currentScaleY = 0.1; // Squint
     }

     double eyeHeight = 22.0 * currentScaleY; // Taller for 50px height
     double eyeWidth = 10.0; 
     
     // Ojo Izq
     final RRect ojoIzq = RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(-20, 0), width: eyeWidth, height: eyeHeight), 
        const Radius.circular(5)
     );
     canvas.drawRRect(ojoIzq, _paintOjosBase);
     
     // Ojo Der
     final RRect ojoDer = RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(20, 0), width: eyeWidth, height: eyeHeight), 
        const Radius.circular(5)
     );
     canvas.drawRRect(ojoDer, _paintOjosBase);
  }
}
