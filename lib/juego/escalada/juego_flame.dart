import 'dart:ui';
import 'dart:math' as math;
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'componentes/personaje_esfera.dart';
import 'componentes/personaje_robot.dart';
import 'componentes/barra_energia.dart';
import 'componentes/entorno.dart';
import '../../datos_ejercicios.dart';

enum GameStatus { waiting, playing, gameOver }

// PROPIEDADES Y ESTADO
class JuegoEscalada extends FlameGame with TapDetector, PanDetector {
  late PersonajeRobot robot;
  late BarraEnergia barraEnergia;
  
  final List<Pared> leftWalls = [];
  final List<Pared> rightWalls = [];
  List<Roca> rocas = [];

  late TextComponent debugText;

  double energia = 100.0;
  final double nivelMaximoEnergia = 100.0;
  final double tasaDecaimiento = 0.0;

  late Suelo suelo;
  double scrollSpeed = 80.0;
  double generatedHeight = 0;
  
  GameStatus status = GameStatus.waiting;
  
  int _currentQuestionIndex = 0;
  final int _lessonId = 1;
  late List<EjercicioModelo> _questions;

  double _leftHandGracePeriod = 0;
  double _rightHandGracePeriod = 0;
  final double _graceTime = 0.15;

  // Fondo base (cielo polvoriento)
  @override
  Color backgroundColor() => const Color(0xFFEDC9AF);

  // Colores para montañas de fondo (paleta original apagada)
  final Paint _paintMontanasLejanas = Paint()..color = const Color(0xFFD9B59D);
  final Paint _paintMontanasMedias = Paint()..color = const Color(0xFFC8A38B);

// CARGA E INICIALIZACIÓN
  @override
  Future<void> onLoad() async {
    super.onLoad();
    
    // CONFIGURACIÓN DE CÁMARA Y ASSETS
    images.prefix = '';
    camera.viewfinder.anchor = Anchor.topLeft;
    camera.viewfinder.zoom = 1.0;
    
    // Añadir fondo geométrico (Montañas Flat Low-Poly)
    world.add(FondoMontanas(
       paintLejanas: _paintMontanasLejanas,
       paintMedias: _paintMontanasMedias,
       width: size.x
    )..priority = -10); // Sent far behind everything

    // GENERACIÓN INICIAL DE ENTORNO
    _questions = repositorioEjercicios[_lessonId] ?? [];
    const double wallH = 2010;
    for (int i = 0; i < 2; i++) {
        final lw = Pared(position: Vector2(0, -wallH * i), size: Vector2(75, wallH));
        final rw = Pared(position: Vector2(size.x - 75, -wallH * i), size: Vector2(75, wallH), esParedDerecha: true);
        leftWalls.add(lw);
        rightWalls.add(rw);
        world.add(lw);
        world.add(rw);
    }
    
    // SUELO
    suelo = Suelo(position: Vector2(0, size.y - 50), size: Vector2(size.x, 50));
    world.add(suelo);
    
    // Rocas Iniciales (agarrar al robot aquí)
    _generarInicio();

    // CONFIGURACIÓN DEL PERSONAJE
    robot = PersonajeRobot(size)..priority = 10; 
    robot.position = Vector2(size.x / 2, size.y - 150); 
    robot.velocidad = Vector2(0, 0);
    _pegarRobotAInicio();
    world.add(robot);

    // ELEMENTOS DE INTERFAZ (HUD)
    barraEnergia = BarraEnergia()
      ..position = Vector2(20, 50)
      ..size = Vector2(size.x - 40, 30);
    add(barraEnergia);

    debugText = TextComponent(
        text: 'TOCA PARA JUGAR',
        position: Vector2(size.x / 2, size.y / 2),
        anchor: Anchor.center,
        textRenderer: TextPaint(style: const TextStyle(
          color: Color(0xFF5D4037), 
          fontSize: 32, 
          fontWeight: FontWeight.w900,
          fontFamily: 'monospace',
          letterSpacing: 2.0,
        ))
    );
    add(debugText);
  }
  
  void _generarInicio() {
     // Dos rocas centrales para empezar
     final r1 = Roca(position: Vector2(size.x / 2 - 40, size.y - 180), label: null); 
     final r2 = Roca(position: Vector2(size.x / 2 + 40, size.y - 180), label: null);
     rocas.add(r1);
     rocas.add(r2);
     world.add(r1);
     world.add(r2);
     generatedHeight = -500; 
  }

  void _pegarRobotAInicio() {
     robot.setManoIzquierdaAgarrada(true);
     robot.setManoDerechaAgarrada(true);
     // Posicionar manos sobre las rocas
     robot.manoIzquierda.position = Vector2(-40, -30);
     robot.manoDerecha.position = Vector2(40, -30);
  }
  
  void startGame() {
    status = GameStatus.playing;
    debugText.text = 'Altura: 0';
    debugText.position = Vector2(20, 90);
    debugText.anchor = Anchor.topLeft;
    debugText.textRenderer = TextPaint(style: const TextStyle(color: Color(0xFF5D4037), fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'monospace'));
  }

  void _restartGame() {
    // Basic reset: reload current level
    status = GameStatus.waiting;
    _currentQuestionIndex = 0;
    generatedHeight = -500;
    camera.viewfinder.position = Vector2.zero();
    
    // Clear dynamic components
    rocas.forEach((r) => world.remove(r));
    rocas.clear();
    
    // Respawn initial
    _generarInicio();
    
    // Reset robot
    robot.position = Vector2(size.x / 2, size.y - 150);
    robot.velocidad = Vector2.zero();
    _pegarRobotAInicio();
    
    // Reset UI
    debugText.text = 'TOCA PARA JUGAR';
    debugText.position = Vector2(size.x / 2, size.y / 2);
    debugText.anchor = Anchor.center;
    debugText.textRenderer = TextPaint(style: const TextStyle(color: Color(0xFF5D4037), fontSize: 32, fontWeight: FontWeight.w900, fontFamily: 'monospace', letterSpacing: 2.0));
  }
  
  Vector2 _getValidRockPosition(double minY, double maxY, {double minDistance = 100.0, int maxAttempts = 20, double minX = 80.0, double maxX = -1.0}) {
    if (maxX < 0) maxX = size.x - 80.0;
    final rng = math.Random();
    Vector2 bestPos = Vector2.zero();
    double bestMinDist = -1;

    for (int i = 0; i < maxAttempts; i++) {
        final double spawnX = minX + rng.nextDouble() * (maxX - minX);
        final double spawnY = minY + rng.nextDouble() * (maxY - minY);
        final Vector2 testPos = Vector2(spawnX, spawnY);
        
        double minDist = double.infinity;
        for (final r in rocas) {
            double dist = (testPos - r.position).length;
            if (dist < minDist) minDist = dist;
        }
        
        if (minDist >= minDistance) {
            return testPos;
        }
        
        if (minDist > bestMinDist) {
            bestMinDist = minDist;
            bestPos = testPos;
        }
    }
    return bestPos;
  }

  void _spawnRoca(double center_yPos) {
     final rng = math.Random();
     final count = rng.nextInt(3) + 2; // 2 to 4 rocks per spawn
     for (int i = 0; i < count; i++) {
        double minY = center_yPos - 100.0;
        double maxY = center_yPos + 100.0;
        final pos = _getValidRockPosition(minY, maxY, minDistance: 90.0);
        
        final r = Roca(position: pos);
        rocas.add(r);
        world.add(r);
     }
  }

  @override
  void update(double dt) {
    if (status == GameStatus.waiting) {
       // Wait for input to start
       super.update(dt);
       return;
    }

    if (status == GameStatus.gameOver) {
       super.update(dt);
       return;
    }

    if (tasaDecaimiento > 0 && energia > 0) {
      energia -= tasaDecaimiento * dt;
      if (energia < 0) energia = 0;
    }
    barraEnergia.actualizarEnergia(energia, nivelMaximoEnergia);
    
    if (_leftHandGracePeriod > 0) _leftHandGracePeriod -= dt;
    if (_rightHandGracePeriod > 0) _rightHandGracePeriod -= dt;
    
    // DESPLAZAMIENTO AUTOMÁTICO (AUTO-SCROLL)
    final currentPos = camera.viewfinder.position;
    camera.viewfinder.position = Vector2(currentPos.x, currentPos.y - scrollSpeed * dt);
    
    final double camY = camera.viewfinder.position.y;
    final double screenH = size.y;

    debugText.text = 'Altura: ${(-camY / 10).toInt()}';

    // El suelo sube con la cámara
    suelo.position.y = camY + screenH - 50;
    
    // Reposicionamiento de paredes (Leapfrog)
    const double wallH = 2010;
    for (var wall in leftWalls) {
        if (wall.position.y > camY + screenH) {
            wall.position.y -= wallH * 2;
        }
    }
    for (var wall in rightWalls) {
        if (wall.position.y > camY + screenH) {
            wall.position.y -= wallH * 2;
        }
    }
    
    // GENERACIÓN DE DESAFÍOS Y ROCAS
    if (camY < generatedHeight + 600) {
        _spawnChallengeBlock(generatedHeight);
        
        // Generar rocas neutrales esparcidas de forma única al crear el bloque
        _spawnRoca(generatedHeight + 400); 
        _spawnRoca(generatedHeight + 700);
        
        generatedHeight -= 1000; // Un desafío cada 1000px
    }
    
    // Limpieza de rocas (solo si no están cayendo o están muy lejos)
    rocas.removeWhere((r) {
       if (r.position.y > camY + screenH + 500) {
          world.remove(r);
          return true;
       }
       return false;
    });
    
    // DETECCIÓN DE FIN DE JUEGO (GAME OVER)
    final double robotWorldY = robot.position.y + robot.cuerpo.position.y;
    if (robotWorldY > camY + screenH + 100) {
        _handleGameOver();
    }

    // Continuous Collision Checking (Floor, Walls, Rocks)
    if (_leftHandGracePeriod <= 0) {
      _checkAndUpdateGrip(robot.manoIzquierda, (grabbed) => robot.setManoIzquierdaAgarrada(grabbed));
    }
    if (_rightHandGracePeriod <= 0) {
      _checkAndUpdateGrip(robot.manoDerecha, (grabbed) => robot.setManoDerechaAgarrada(grabbed));
    }

    super.update(dt);
  }

  void _spawnChallengeBlock(double yPos) {
      if (_questions.isEmpty) return;
      
      final ejercicio = _questions[_currentQuestionIndex % _questions.length];
      final int preguntaId = _currentQuestionIndex;
      _currentQuestionIndex++;

      // Nuevo Cartel de Pregunta estilizado
      final questionBanner = CartelPregunta(
          text: '${ejercicio.a} + ${ejercicio.b} = ?',
          position: Vector2(size.x / 2, yPos - 200),
          size: Vector2(320, 100),
      );
      world.add(questionBanner);

      // Generar 3 rocas: una correcta, dos incorrectas
      final List<int> options = [ejercicio.resultado];
      final rng = math.Random();
      while (options.length < 3) {
          int off = rng.nextInt(11) - 5; // -5 to +5
          int fake = ejercicio.resultado + off;
          if (fake != ejercicio.resultado && !options.contains(fake) && fake >= 0) {
              options.add(fake);
          }
      }
      options.shuffle();

      final double startX = 150.0;
      final double endX = size.x - 150.0;
      final double stepX = (endX - startX) / 2;

      for (int i = 0; i < 3; i++) {
          // Keep them aligned vertically but spaced horizontally so they are easy to read
          final pos = Vector2(startX + stepX * i, yPos - 400);

          final r = Roca(
            position: pos,
            label: options[i].toString(),
            isCorrect: options[i] == ejercicio.resultado,
            preguntaId: preguntaId
          );
          rocas.add(r);
          world.add(r);
      }
  }

  void _handleGameOver() {
      status = GameStatus.gameOver;
      debugText.text = 'GAME OVER - TOCA PARA REINTENTAR';
      debugText.position = Vector2(size.x / 2, size.y / 2);
      debugText.anchor = Anchor.center;
  }
  
  void _checkAndUpdateGrip(PersonajeEsfera mano, Function(bool) setGrabbed) {
      if (mano.esActivo || mano.targetPosition != null) return;
      _checkCollision(mano, setGrabbed);
  }


// ENTRADAS Y CONTROLES (COORDENADAS DE MUNDO)
  PersonajeEsfera? _draggedHand;

  @override
  void onTapDown(TapDownInfo info) {
    if (status == GameStatus.waiting) {
        startGame();
        return;
    }
    if (status == GameStatus.gameOver) {
        _restartGame();
        return;
    }

    // IMPORTANTE: Convertir de pantalla a mundo
    final worldPos = camera.globalToLocal(info.eventPosition.widget);
    _detectAndStartDrag(worldPos);
  }

  @override
  void onTapUp(TapUpInfo info) {
    if (_draggedHand != null) {
      if (_draggedHand == robot.manoIzquierda) _leftHandGracePeriod = _graceTime;
      if (_draggedHand == robot.manoDerecha) _rightHandGracePeriod = _graceTime;
      _draggedHand = null;
    }
    robot.soltarManos();
  }
  
  @override
  void onPanUpdate(DragUpdateInfo info) {
    if (_draggedHand != null) {
      final worldPos = camera.globalToLocal(info.eventPosition.widget);
      _moverManoDirecta(_draggedHand!, worldPos);
    }
  }

  @override
  void onPanEnd(DragEndInfo info) {
    if (_draggedHand != null) {
      if (_draggedHand == robot.manoIzquierda) _leftHandGracePeriod = _graceTime;
      if (_draggedHand == robot.manoDerecha) _rightHandGracePeriod = _graceTime;
      _draggedHand = null;
    }
    robot.soltarManos();
  }
  
  void _detectAndStartDrag(Vector2 worldPosition) {
    // Buscar si tocamos una ROCA directamente (Agarre Doble si tiene etiqueta)
    for (Roca r in rocas) {
      Vector2 rocaCenter = r.position + Vector2(r.radio, r.radio);
      double dist = (worldPosition - rocaCenter).length;
      if (dist < r.radio * 2.5 && r.label != null) {
        // ES UNA RESPUESTA -> AGARRE DOBLE
        _draggedHand = null;
        robot.moverManoIzquierda(rocaCenter - Vector2(10, 0));
        robot.moverManoDerecha(rocaCenter + Vector2(10, 0));
        
        if (r.isCorrect) {
          robot.setManoIzquierdaAgarrada(true);
          robot.setManoDerechaAgarrada(true);
        } else {
          int? pId = r.preguntaId;
          if (pId != null) {
            for (Roca roc in rocas) {
               if (roc.preguntaId == pId) roc.isFalling = true;
            }
          } else {
            r.isFalling = true;
          }
          robot.setManoIzquierdaAgarrada(false);
          robot.setManoDerechaAgarrada(false);
        }
        return;
      }
    }

    // Comportamiento normal de arrastre de manos
    Vector2 manoIzqGlobal = robot.position + robot.manoIzquierda.position;
    Vector2 manoDerGlobal = robot.position + robot.manoDerecha.position;
    
    double distToLeft = (worldPosition - manoIzqGlobal).length;
    double distToRight = (worldPosition - manoDerGlobal).length;
    
    double handRadius = robot.manoIzquierda.radio;
    
    if (distToLeft < handRadius * 3) {
      _draggedHand = robot.manoIzquierda;
      robot.manoIzquierda.setActivo(true);
      robot.manoDerecha.setActivo(false);
      robot.setManoIzquierdaAgarrada(false);
    } else if (distToRight < handRadius * 3) {
      _draggedHand = robot.manoDerecha;
      robot.manoDerecha.setActivo(true);
      robot.manoIzquierda.setActivo(false);
      robot.setManoDerechaAgarrada(false);
    } else {
      _draggedHand = null;
      _moverManoSegunPosicion(worldPosition);
    }
  }
  
  void _moverManoDirecta(PersonajeEsfera mano, Vector2 worldPosition) {
    mano.position = worldPosition - robot.position;
    mano.targetPosition = null;
  }

  void _moverManoSegunPosicion(Vector2 worldPosition) {
    if (worldPosition.x > robot.position.x) {
       robot.moverManoDerecha(worldPosition);
    } else {
       robot.moverManoIzquierda(worldPosition);
    }
  }
  
  void _verificarAgarre() {
     // Check Active Hand
     // We need to know which hand was just moved. We can check which one is 'active'.
     // But internal 'activo' flag might be private or we might not have access if not exposed.
     // PersonajeEsfera (PositionComponent) doesn't have 'esActivo' by default unless we added it.
     // We added 'setActivo' and 'esActivo' boolean in previous turns.
     
     if (robot.manoIzquierda.esActivo) {
        _checkCollision(robot.manoIzquierda, (grabbed) => robot.setManoIzquierdaAgarrada(grabbed));
     } 
     if (robot.manoDerecha.esActivo) {
        _checkCollision(robot.manoDerecha, (grabbed) => robot.setManoDerechaAgarrada(grabbed));
     }
  }

// LÓGICA DE FÍSICA Y AGARRE
  void _checkCollision(PersonajeEsfera mano, Function(bool) setGrabbed) {
      // Get Hand Global Position
      Vector2 handGlobal = robot.position + mano.position;
      double handRadius = mano.radio; 

      bool grabbed = false;

      // Check Floor
      if (handGlobal.y + handRadius >= suelo.position.y) {
         grabbed = true;
      }

      // Check Walls
      // Left Walls
      for (var lw in leftWalls) {
        if (handGlobal.x - handRadius < lw.position.x + lw.size.x && 
            handGlobal.x + handRadius > lw.position.x) {
            grabbed = true;
            break;
        }
      }
      
      // Right Walls
      if (!grabbed) {
        for (var rw in rightWalls) {
          if (handGlobal.x + handRadius > rw.position.x && 
              handGlobal.x - handRadius < rw.position.x + rw.size.x) {
              grabbed = true;
              break;
          }
        }
      }

      // Check Rocks
      if (!grabbed) {
        for (Roca r in rocas) {
            Vector2 rocaCenter = r.position + Vector2(r.radio, r.radio);
            double distance = (handGlobal - rocaCenter).length;
            if (distance < handRadius + r.radio) {
                
                // Si la roca es incorrecta, se cae
                if (!r.isCorrect) {
                  int? pId = r.preguntaId;
                  if (pId != null) {
                    for (Roca roc in rocas) {
                       if (roc.preguntaId == pId) roc.isFalling = true;
                    }
                  } else {
                    r.isFalling = true;
                  }
                  grabbed = false;
                } else {
                  grabbed = true;
                }
                
                break;
            }
        }
      }

      setGrabbed(grabbed);
  }

}

class FondoMontanas extends Component {
  final Paint paintLejanas;
  final Paint paintMedias;
  final double width;

  FondoMontanas({
    required this.paintLejanas,
    required this.paintMedias,
    required this.width,
  });

  @override
  void render(Canvas canvas) {
    // Renderea montañas infinitas usando el mod de la cámara de FlameGame?
    // En este caso, ya es un component en el World, por lo que su posición y transforma con la cámara.
    // Dibuja montañas altas 
    
    // Far layer (slower parallax simulated visually by scaling heights)
    final Path lejanas = Path();
    lejanas.moveTo(0, 1000);
    lejanas.lineTo(0, -6000); // Very tall background
    lejanas.lineTo(width * 0.3, -6500);
    lejanas.lineTo(width * 0.6, -5800);
    lejanas.lineTo(width, -6300);
    lejanas.lineTo(width, 1000);
    lejanas.close();
    canvas.drawPath(lejanas, paintLejanas);

    // Mid layer
    final Path medias = Path();
    medias.moveTo(0, 1000);
    medias.lineTo(0, -5000); 
    medias.lineTo(width * 0.4, -5800);
    medias.lineTo(width * 0.8, -4800);
    medias.lineTo(width, -5200);
    medias.lineTo(width, 1000);
    medias.close();
    canvas.drawPath(medias, paintMedias);
    
    // Removed the geometric clouds as they were perceived as strange white spots
  }
}
