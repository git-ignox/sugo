import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';

import 'datos_ejercicios.dart';
import 'datos_resta.dart';
import 'datos_multiplicacion.dart';
import 'datos_division.dart';
import 'perfil_usuario.dart';
import 'pantalla_acceso.dart';
import 'configuracion_perfil.dart';
import 'pantalla_perfil.dart';
import 'tema_app.dart';
import 'widgets/boton_isometrico.dart';
import 'widgets/componentes_ui.dart';
import 'utils/mensajes_app.dart';
import 'vistas_juego/pantalla_juego.dart';
import 'vistas_juego/pantalla_pares.dart';
import 'vistas_juego/pantalla_leccion.dart';
import 'pantalla_inicio.dart';
import 'widgets/pantalla_carga_animada.dart';

void main() {
  runApp(const MiApp());
}

// MODELO DE DATOS
/// Almacena la posición de un nodo y su imagen asociada.
class DatosNodo {
  final Offset posicion;
  final String rutaImagen;
  final int numeroNodo;
  final bool esMisionSecundaria;
  
  DatosNodo(this.posicion, this.rutaImagen, this.numeroNodo, {this.esMisionSecundaria = false});
}

// APLICACIÓN Y ESTADO
class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sugo',
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: ColoresApp.azulPrimario,
        scaffoldBackgroundColor: ColoresApp.fondoClaro,
        fontFamily: TipografiaApp.fuente,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: ColoresApp.azulPrimario,
        scaffoldBackgroundColor: ColoresApp.fondoOscuro,
        fontFamily: TipografiaApp.fuente,
      ),
      themeMode: ThemeMode.system,
      home: const VerificadorSesion(),
      routes: {
        '/main': (context) => const PantallaPrincipal(),
        '/login': (context) => const PantallaAcceso(),
        '/setup': (context) => const ConfiguracionPerfil(),
      },
    );
  }
}

// NÚCLEO: VERIFICADOR DE SESIÓN
class VerificadorSesion extends StatefulWidget {
  const VerificadorSesion({super.key});

  @override
  State<VerificadorSesion> createState() => _VerificadorSesionState();
}

class _VerificadorSesionState extends State<VerificadorSesion> {
  bool _animacionCompletada = false;
  bool? _existeUsuario;
  bool? _estaLogueado;

  @override
  void initState() {
    super.initState();
    _verificarTodo();
  }

  Future<void> _verificarTodo() async {
    final resultados = await Future.wait([
      ServicioPerfilUsuario.existeUsuario(),
      ServicioPerfilUsuario.estaLogueado(),
    ]);

    if (mounted) {
      setState(() {
        _existeUsuario = resultados[0];
        _estaLogueado = resultados[1];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_animacionCompletada) {
      return PantallaCargaAnimada(
        alTerminar: () {
          setState(() => _animacionCompletada = true);
        },
      );
    }

    if (_existeUsuario == null || _estaLogueado == null) {
      return const PantallaCargaAnimada(); 
    }

    if (!_existeUsuario!) {
      return const ConfiguracionPerfil();
    }

    if (_estaLogueado!) {
      return const PantallaPrincipal();
    } else {
      return const PantallaAcceso();
    }
  }
}

// SECCIÓN: PANTALLA PRINCIPAL
class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  int indiceActual = 0;
  String cursoSeleccionado = 'Suma';
  
  PerfilUsuario? perfilUsuario;

  @override
  void initState() {
    super.initState();
    cargarPerfil();
  }

  Future<void> cargarPerfil() async {
    final perfil = await ServicioPerfilUsuario.cargarPerfil();
    if (perfil == null && mounted) {
      // Si no hay perfil, ir a configuración
      Navigator.of(context).pushReplacementNamed('/setup');
    } else {
      if (mounted) {
        setState(() {
          perfilUsuario = perfil;
        });
      }
    }
  }

  void alTocarPestanha(int indice) {
    setState(() {
      indiceActual = indice;
    });
  }
  
  Future<void> mostrarDialogoPerfil() async {
      await showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Cerrar',
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (context, anim1, anim2) {
           return Align(
             alignment: Alignment.topCenter, 
             child: Container(
               margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
               child: Material(
                 color: Colors.transparent, 
                 elevation: 8,
                 borderRadius: BorderRadius.circular(32),
                 clipBehavior: Clip.antiAlias,
                 child: PantallaPerfil(
                   perfilUsuario: perfilUsuario!,
                   alCerrarSesion: () async {
                      await ServicioPerfilUsuario.cerrarSesion();
                      if (mounted) {
                        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                      }
                   },
                   alActualizarPerfil: cargarPerfil,
                 ),
               ),
             ),
           );
        },
        transitionBuilder: (context, anim1, anim2, child) {
           return SlideTransition(
             position: Tween<Offset>(
               begin: const Offset(0, -1), // Empezar desde arriba
               end: Offset.zero,
             ).animate(CurvedAnimation(
               parent: anim1,
               curve: Curves.easeOutCubic,
             )),
             child: child,
           );
        },
      );
  }

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    
    // Si no hay perfil cargado, mostrar carga
    if (perfilUsuario == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    
    // Vistas
    final List<Widget> vistas = [
      PantallaInicio(
        perfil: perfilUsuario!,
        alContinuar: () {
          // Navegar al mapa
          setState(() => indiceActual = 1); 
        },
        alSeleccionarCurso: (curso) {
          // Actualizar curso y navegar al mapa
          setState(() {
            cursoSeleccionado = curso;
            indiceActual = 1; 
          });
        },
      ),
      VistaMapa(
        cursoActual: cursoSeleccionado,
        tema: perfilUsuario?.tema ?? 'Clásico',
      ),
      const PantallaJuego(),
    ];

    return Scaffold(
      extendBody: true, 
      appBar: AppBar(
        title: Row(
          children: [
             // PERFIL
             GestureDetector(
               onTap: mostrarDialogoPerfil,
               child: Container(
                 padding: const EdgeInsets.all(2),
                 decoration: BoxDecoration(
                   shape: BoxShape.circle,
                   border: Border.all(color: ColoresApp.textoPrincipalClaro, width: 2),
                 ),
                 child: CircleAvatar(
                   radius: 18,
                   backgroundColor: Colors.white,
                   child: perfilUsuario != null
                      ? ClipOval(
                          child: Image.asset(
                            PerfilUsuario.imagenesAvatar[perfilUsuario!.idAvatar % PerfilUsuario.imagenesAvatar.length],
                            fit: BoxFit.cover,
                            width: 36, height: 36,
                            errorBuilder: (_,__,___) => const Icon(Icons.person, color: Colors.grey),
                          ),
                        )
                      : const Icon(Icons.person, color: Colors.grey),
                 ),
               ),
             ),
             const SizedBox(width: 12),
             
             // NOMBRE DEL CURSO
             if (indiceActual == 1) 
               Container(
                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                 decoration: BoxDecoration(
                   color: ColoresApp.azulPrimario.withValues(alpha: 0.15),
                   borderRadius: BorderRadius.circular(20),
                 ),
                 child: Text(
                   cursoSeleccionado,
                   style: TextStyle(
                     fontFamily: TipografiaApp.fuentePrincipal,
                     fontSize: 16,
                     fontWeight: FontWeight.bold,
                     color: ColoresApp.azulPrimario,
                   ),
                 ),
               )
             else
               Text(
                 'Sugo Math',
                 style: TextStyle(
                   fontFamily: TipografiaApp.fuentePrincipal,
                   fontSize: 18,
                   fontWeight: FontWeight.bold,
                   color: esOscuro ? Colors.white : ColoresApp.textoPrincipalClaro,
                 ),
               ),
          ],
        ),
        actions: [
          // Gemas / Racha
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.orange.shade300),
            ),
            child: Row(
               children: [
                 const Icon(Icons.local_fire_department, color: Colors.orange, size: 20),
                 const SizedBox(width: 4),
                 Text("${perfilUsuario?.racha ?? 0}", style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
               ],
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: indiceActual,
        children: vistas,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: esOscuro ? const Color(0xFF181920) : Colors.white,
          border: Border(top: BorderSide(color: esOscuro ? Colors.white10 : Colors.black12)),
        ),
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom, top: 0),
        child: NavigationBar(
          selectedIndex: indiceActual,
          onDestinationSelected: alTocarPestanha,
          backgroundColor: Colors.transparent,
          indicatorColor: ColoresApp.azulPrimario.withValues(alpha: 0.2),
          elevation: 0,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: ColoresApp.azulPrimario),
              label: 'Inicio',
            ),
            NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map, color: ColoresApp.azulPrimario),
              label: 'Mapa',
            ),
            NavigationDestination(
              icon: Icon(Icons.videogame_asset_outlined),
              selectedIcon: Icon(Icons.videogame_asset, color: ColoresApp.azulPrimario),
              label: 'Arcade',
            ),
          ],
        ),
      ),
    );
  }
}

// SECCIÓN: MAPA Y JUEGO
class VistaMapa extends StatefulWidget {
  final String cursoActual;
  final String tema;
  
  const VistaMapa({
    super.key, 
    required this.cursoActual,
    required this.tema,
  });

  @override
  State<VistaMapa> createState() => _EstadoVistaMapa();
}

class _EstadoVistaMapa extends State<VistaMapa> {
  // Datos del camino y nodos
  List<Offset> puntosDibujo = []; 
  List<DatosNodo> nodos = [];
  double anchoReferencia = 400.0;
  
  // Controlador de scroll 
  final ScrollController controladorScroll = ScrollController();
  
  static const int totalNodos = 500; 

  // Estado del Jugador
  int nivelMaximo = 1; 
  int progresoUsuario = 1; 
  Map<int, String> leccionesCompletadas = {};

  @override
  void initState() {
    super.initState();
    cargarProgreso();
    controladorScroll.addListener(alHacerScroll);
  }

  Future<void> cargarProgreso() async {
    final perfil = await ServicioPerfilUsuario.cargarPerfil();
    if (perfil != null && mounted) {
      setState(() {
        nivelMaximo = perfil.nivelMaximoDesbloqueado;
        progresoUsuario = perfil.progresoUsuario;
        leccionesCompletadas = perfil.leccionesCompletadas; // Asumiendo cambio a español en modelo
      });
    }
  }
  
  void generarNodosYCamino() {
    final Size tamanhoPantalla = MediaQuery.of(context).size;
    anchoReferencia = tamanhoPantalla.width; 

    final camino = <Offset>[];
    final listaNodos = <DatosNodo>[];
    
    // Configuración de Generación
    const double pasoY = 120.0; 
    final double alturaTotal = totalNodos * pasoY;
    
    final centerX = anchoReferencia / 2;
    final maxOffset = anchoReferencia * 0.25; 
    
    // Generador Onda Senoidal
    for (int i = 0; i < alturaTotal; i+=10) {
       final sinusoidal = sin(i/300.0);
       final xRuta = centerX + maxOffset * sinusoidal;
       camino.add(Offset(xRuta, i.toDouble()));
    }
    
    // Generar Nodos & Misiones Secundarias
    for (int i = 1; i <= totalNodos; i++) {
        final double posH = i * 150.0; 
        final sinusoidal = sin(posH/300.0);
        final x = centerX + maxOffset * sinusoidal;
        
        final Offset pos = Offset(x, posH);
        
        String tipo = 'normal';
        if (i % 10 == 0) tipo = 'checkpoint';
        
        listaNodos.add(DatosNodo(pos, tipo, i));
        
        // Misiones Secundarias (En picos fuera del río)
        if (sinusoidal.abs() > 0.95 && i % 3 != 0) { 
           final double ladoX = (sinusoidal > 0) 
              ? x - 130.0  
              : x + 130.0; 
           
           final Offset posLado = Offset(ladoX, posH);
           
           listaNodos.add(DatosNodo(posLado, 'mission_secundaria', -1, esMisionSecundaria: true));
        }
    }

    setState(() {
      puntosDibujo = camino;
      nodos = listaNodos;
    });
    
    // Auto scroll al nivel actual
    WidgetsBinding.instance.addPostFrameCallback((_) {
       if (controladorScroll.hasClients) {
          scrollAlNivel(progresoUsuario);
       }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nuevoAncho = MediaQuery.of(context).size.width;
    if ((nuevoAncho - anchoReferencia).abs() > 1.0 || nodos.isEmpty) {
        generarNodosYCamino();
    }
  }
  
  @override
  void dispose() {
    controladorScroll.dispose();
    super.dispose();
  }

  void alHacerScroll() {
     // Lógica de paralaje de fondo opcional
  }

  void scrollAlNivel(int nivel) {
    try {
      final nodo = nodos.firstWhere((n) => n.numeroNodo == nivel, orElse: () => nodos.first);
      final offset = (nodo.posicion.dy - MediaQuery.of(context).size.height / 2).clamp(0.0, controladorScroll.position.maxScrollExtent);
      controladorScroll.animateTo(offset, duration: const Duration(milliseconds: 800), curve: Curves.easeOut);
    } catch(e) {}
  }

  Future<void> alTocarNodo(DatosNodo datosNodo) async {
     // Si es Punto de Control (Cada 10 niveles)
     if (datosNodo.numeroNodo % 10 == 0) {
        await _mostrarMenuPuntoControl(datosNodo);
     } else {
        // Nivel Normal
        await _iniciarNivel(datosNodo.numeroNodo, esExamen: false, esPruebaSalto: false);
     }
  }

  Future<void> _mostrarMenuPuntoControl(DatosNodo datosNodo) async {
      final esOscuro = Theme.of(context).brightness == Brightness.dark;
      
      await showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (ctx) => DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, controladorScrollLocal) => Container(
            decoration: BoxDecoration(
              color: esOscuro ? const Color(0xFF1F222B) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                // Barra de agarre
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2)
                    ),
                  ),
                ),
                // Título
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    "Unidad ${datosNodo.numeroNodo ~/ 10}",
                    style: TextStyle(
                      fontFamily: TipografiaApp.fuentePrincipal,
                      fontSize: 24, 
                      fontWeight: FontWeight.bold,
                      color: esOscuro ? Colors.white : ColoresApp.textoPrincipalClaro
                    ),
                  ),
                ),
                
                // Lista de lecciones anteriores
                Expanded(
                  child: ListView.builder(
                    controller: controladorScrollLocal,
                    itemCount: 9, 
                    itemBuilder: (context, indice) {
                       final numLeccion = datosNodo.numeroNodo - 9 + indice;
                       final esCompletada = numLeccion < progresoUsuario;
                       final esLaSiguiente = numLeccion == progresoUsuario;
                       
                       return ListTile(
                         leading: CircleAvatar(
                           backgroundColor: esCompletada ? ColoresApp.verdeExito : (esLaSiguiente ? ColoresApp.azulPrimario : Colors.grey),
                           child: Icon(
                             esCompletada ? Icons.check : Icons.lock_open,
                             color: Colors.white, size: 16
                           ),
                         ),
                         title: Text("Lección $numLeccion"),
                         trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                         onTap: () {
                            Navigator.pop(ctx);
                            _iniciarNivel(numLeccion, esExamen: false, esPruebaSalto: false);
                         },
                       );
                    },
                  ),
                ),
                
                Divider(color: Colors.grey.withOpacity(0.2)),
                
                // Botones de Acción
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                       // Botón Examen Normal
                       Boton3D(
                         texto: "TOMAR EXAMEN",
                         icono: Icons.star,
                         colorFondo: ColoresApp.azulPrimario, 
                         alPresionar: () {
                            Navigator.pop(ctx);
                            _iniciarNivel(datosNodo.numeroNodo, esExamen: true, esPruebaSalto: false);
                         },
                       ),
                       const SizedBox(height: 12),
                       
                       // Botón Test Out
                       if (datosNodo.numeroNodo >= progresoUsuario)
                         TextButton.icon(
                           onPressed: () {
                              Navigator.pop(ctx);
                              _alTocarPruebaSalto(datosNodo.numeroNodo);
                           },
                           icon: const Icon(Icons.rocket_launch, color: ColoresApp.amarilloAtencion),
                           label: const Text(
                             "SALTAR HASTA AQUÍ",
                             style: TextStyle(fontWeight: FontWeight.bold, color: ColoresApp.amarilloAtencion)
                           ),
                         ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  }

  Future<void> _alTocarPruebaSalto(int nivelDestino) async {
       final confirmar = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
             title: const Text("Evaluación Diagnóstica"),
             content: const Text(
               "Si apruebas este examen especial, completarás automáticamente todas las lecciones anteriores de esta unidad.\n\n¿Estás listo?"
             ),
             actions: [
                TextButton(onPressed: ()=>Navigator.pop(ctx, false), child: const Text("CANCELAR")),
                TextButton(onPressed: ()=>Navigator.pop(ctx, true), child: const Text("COMENZAR")),
             ],
          )
       );
       
       if (confirmar == true) {
          await _iniciarNivel(nivelDestino, esExamen: true, esPruebaSalto: true);
       }
  }

  Future<void> _iniciarNivel(int numeroNivel, {required bool esExamen, required bool esPruebaSalto}) async {
     bool bloqueado = numeroNivel > nivelMaximo;
     
     if (esPruebaSalto) bloqueado = false; 

     if (bloqueado && !esExamen) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lección Bloqueada")));
         return;
     }
     
     if(!mounted) return;
     
     final aprobado = await Navigator.push(
       context,
       MaterialPageRoute(builder: (ctx) => PantallaLeccion(
          numeroLeccion: numeroNivel,
          modoOscuro: Theme.of(ctx).brightness == Brightness.dark,
          esModoExamen: esExamen || esPruebaSalto,
          cursoActual: widget.cursoActual
       ))
     );
     
     if (aprobado == true) {
        if (esPruebaSalto) {
           // Completar todo hasta este nivel
           for (int i = 1; i <= numeroNivel; i++) {
              if (i > nivelMaximo) nivelMaximo = i; 
              leccionesCompletadas[i] = "completed"; 
           }
           // Desbloquear siguiente
           nivelMaximo = numeroNivel + 1;
           if (progresoUsuario <= numeroNivel) progresoUsuario = numeroNivel + 1;
           
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("¡Salto Exitoso! Unidad Completada.")));
        } else {
           // Normal
           leccionesCompletadas[numeroNivel] = "completed";
           if (numeroNivel >= nivelMaximo) nivelMaximo = numeroNivel + 1;
           if (numeroNivel >= progresoUsuario) progresoUsuario = numeroNivel + 1;
        }
        
        await ServicioPerfilUsuario.actualizarProgreso(
           nivelMaximo: nivelMaximo,
           progreso: progresoUsuario,
           leccionesCompletadas: leccionesCompletadas,
        );
        cargarProgreso();
     }
  }

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    final colorFondo = ColoresApp.fondo(context);
    
    return Scaffold(
      body: Container(
        color: colorFondo,
        child: Stack(
          children: [
             // Patrón de Fondo
             Positioned.fill(
               child: Opacity(
                 opacity: 0.05,
                 child: Container(), // Placeholder para evitar errores
               ),
             ),
             
             // MAPA
             LayoutBuilder(
               builder: (context, restricciones) {
                 return SingleChildScrollView(
                   controller: controladorScroll,
                   padding: EdgeInsets.only(bottom: restricciones.maxHeight / 2),
                   child: SizedBox(
                     height: nodos.isNotEmpty ? nodos.last.posicion.dy + 200 : 0,
                     child: Stack(
                       children: [
                          // CAMINO (Río)
                          CustomPaint(
                            painter: PintorCamino(
                              puntos: puntosDibujo, 
                              color: ColoresApp.azulPrimario.withOpacity(0.5)
                            ),
                            size: Size(restricciones.maxWidth, nodos.isNotEmpty ? nodos.last.posicion.dy : 0),
                          ),
                          
                           // NODOS & MISIONES
                           ...nodos.map((nodo) {
                              if (nodo.esMisionSecundaria) {
                                 // RENDERIZAR BOTÓN MISIÓN SECUNDARIA
                                 return Positioned(
                                    left: nodo.posicion.dx - 40, 
                                    top: nodo.posicion.dy - 40,
                                    child: GestureDetector(
                                       onTap: () {
                                          Navigator.push(context, MaterialPageRoute(
                                             builder: (_) => PantallaJuegoPares(
                                                nivelDificultad: 1,
                                                alCompletar: () {
                                                   ScaffoldMessenger.of(context).showSnackBar(
                                                      const SnackBar(content: Text("¡Misión Completada! +50 Monedas"))
                                                   );
                                                }
                                             )
                                          ));
                                       },
                                       child: Container(
                                          width: 80, height: 80,
                                          decoration: BoxDecoration(
                                             color: Colors.amber,
                                             shape: BoxShape.circle,
                                             border: Border.all(color: Colors.white, width: 3),
                                             boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0,2))]
                                          ),
                                          child: const Icon(Icons.timer, color: Colors.white, size: 40),
                                       ),
                                    ),
                                 );
                              }
                           
                              int estadoInt = 2; // Por defecto Bloqueado
                              if (nodo.numeroNodo < nivelMaximo) {
                                estadoInt = 0; // Completado
                              } else if (nodo.numeroNodo == nivelMaximo) {
                                estadoInt = 1; // Actual
                              }
                              
                              return BotonNodoProgramado(
                                 posicion: nodo.posicion,
                                 tipo: nodo.rutaImagen, // 'normal' o 'checkpoint'
                                 numero: nodo.numeroNodo,
                                 estado: estadoInt,
                                 alTocar: () => alTocarNodo(nodo),
                              );
                          }).toList(),
                       ],
                     ),
                   ),
                 );
               }
             ),
             
             // CABECERA FLOTANTE (Resumen)
             Positioned(
               top: 16, left: 16, right: 16,
               child: TarjetaSuave(
                 relleno: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                 hijo: Row(
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Nivel Actual", style: TextStyle(color: Colors.grey, fontSize: 12)),
                          Text("$progresoUsuario", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: ColoresApp.azulPrimario)),
                        ],
                      ),
                      Boton3D(
                        texto: "IR AL NIVEL",
                        alto: 36,
                        icono: Icons.my_location,
                        alPresionar: () => scrollAlNivel(progresoUsuario),
                      )
                   ],
                 ),
               ),
             ),
          ],
        ),
      ),
    );
  }
}

// PINTORES Y WIDGETS DE MAPA
class PintorCamino extends CustomPainter {
  final List<Offset> puntos;
  final Color color;
  
  // Cache para evitar recomposiciones innecesarias
  static Path? _cachedPath;
  static List<Offset>? _cachedPoints;

  PintorCamino({required this.puntos, required this.color});
  
  @override
  void paint(Canvas canvas, Size size) {
    if (puntos.isEmpty) return;
    
    // BASE DEL RÍO
    final paintSombra = Paint()
      ..color = const Color(0xFF1899D6) // Azul oscuro Duolingo (Sombra)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 110.0 
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // AGUA DEL RÍO
    final paintRio = Paint()
      ..color = const Color(0xFF1CB0F6) // Azul Duolingo (Agua)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 85.0 
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
      
    // Generar path solo si es necesario (aunque shouldRepaint ya previene llamadas)
    // Usamos el path local normalmente ya que shouldRepaint maneja el ciclo.
    final path = Path();
    if (puntos.isNotEmpty) {
      path.moveTo(puntos[0].dx, puntos[0].dy);
      // Suavizado cuadrático
      for (int i = 1; i < puntos.length - 1; i++) {
        final p0 = puntos[i];
        final p1 = puntos[i + 1];
        path.quadraticBezierTo(p0.dx, p0.dy, (p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
      }
    }
    
    // Dibujar capas
    canvas.drawPath(path, paintSombra);
    canvas.drawPath(path, paintRio);
  }
  
  @override
  bool shouldRepaint(covariant PintorCamino oldDelegate) {
    // Optimización CRÍTICA: Solo repintar si los puntos o el color han cambiado.
    // La comparación de lista (puntos != oldDelegate.puntos) funciona si la referencia cambia.
    // Si la referencia es la misma pero el contenido cambia, shouldRepaint podría fallar,
    // pero en Flutter apps reactivas usualmente se asignan nuevas listas.
    return oldDelegate.color != color || oldDelegate.puntos != puntos;
  }
}

class BotonNodoProgramado extends StatefulWidget {
  final Offset posicion;
  final String tipo; // 'normal', 'checkpoint'
  final int numero;
  final int estado; // 0=Hecho, 1=Actual, 2=Bloqueado
  final VoidCallback alTocar;
  
  const BotonNodoProgramado({
     super.key,
     required this.posicion,
     required this.tipo,
     required this.numero,
     required this.estado,
     required this.alTocar
  });

  @override
  State<BotonNodoProgramado> createState() => _EstadoBotonNodoProgramado();
}

class _EstadoBotonNodoProgramado extends State<BotonNodoProgramado> with TickerProviderStateMixin {
  late AnimationController _controladorInteraccion; 
  late AnimationController _controladorRebote; 
  double _escala = 1.0;
  
  @override
  void initState() {
    super.initState();
    _controladorInteraccion = AnimationController(vsync: this, duration: const Duration(milliseconds: 100));
    _controladorRebote = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    
    if (widget.estado == 1) {
      // Iniciar rebote si es el nivel actual
      _controladorRebote.repeat(reverse: true);
    }
  }
  
  @override
  void didUpdateWidget(BotonNodoProgramado widgetViejo) {
    super.didUpdateWidget(widgetViejo);
    if (widget.estado == 1 && widgetViejo.estado != 1) {
       _controladorRebote.repeat(reverse: true);
    } else if (widget.estado != 1 && widgetViejo.estado == 1) {
       _controladorRebote.stop();
       _controladorRebote.reset();
    }
  }
  
  @override
  void dispose() {
    _controladorInteraccion.dispose();
    _controladorRebote.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Definir Assets según Estado y Tipo
    final bool esPuntoControl = widget.tipo == 'checkpoint';
    String nombreAsset;
    
    // SELECCIÓN DE ASSET SEGÚN ESTADO Y TIPO
    
    if (esPuntoControl) {
       // EXAMEN
       if (widget.estado == 0) { // Completado
          nombreAsset = 'lib/imagenes/BTTO.png';
       } else {
          // Actual (1) o Bloqueado (2) -> Incompleto
          nombreAsset = 'lib/imagenes/BTC.png';
       }
    } else {
       // LECCION NORMAL
       if (widget.estado == 0) { // Completado
          nombreAsset = 'lib/imagenes/BTPA.png';
       } else {
          // Actual (1) o Bloqueado (2) -> Incompleto
          nombreAsset = 'lib/imagenes/BTPI.png'; 
       }
    }
    
    // Opacidad para bloqueados (leve si es necesario, pero mantenemos opaco según preferencia)
    final bool bloqueado = widget.estado == 2;
    
    final double tamano = esPuntoControl ? 150.0 : 130.0; 
    
    return Positioned(
      left: widget.posicion.dx - (tamano/2),
      top: widget.posicion.dy - (tamano/2),
      child: AnimatedBuilder(
        animation: _controladorRebote,
        builder: (context, child) {
           double dy = 0;
           if (widget.estado == 1) {
              // Rebote suave
              final val = Curves.easeInOut.transform(_controladorRebote.value);
              dy = -12.0 * val; 
           }
           return Transform.translate(
              offset: Offset(0, dy),
              child: child,
           );
        },
        child: GestureDetector(
          onTapDown: (_) {
             if (!bloqueado) {
                _controladorInteraccion.forward();
                setState(() => _escala = 0.9);
             }
          },
          onTapUp: (_) {
             if (!bloqueado) {
                _controladorInteraccion.reverse();
                setState(() => _escala = 1.0);
                widget.alTocar();
             }
          },
          onTapCancel: () {
             _controladorInteraccion.reverse();
             setState(() => _escala = 1.0);
          },
          child: AnimatedScale(
            scale: _escala,
            duration: const Duration(milliseconds: 100),
            child: SizedBox(
              width: tamano,
              height: tamano, 
              child: Image.asset(
                 nombreAsset,
                 fit: BoxFit.contain,
                 // MODO OSCURO: Oscurecer ligeramente
                 color: Theme.of(context).brightness == Brightness.dark 
                    ? Colors.black.withValues(alpha: 0.2) 
                    : null,
                 colorBlendMode: Theme.of(context).brightness == Brightness.dark 
                    ? BlendMode.srcATop 
                    : null,
                 opacity: Theme.of(context).brightness == Brightness.dark 
                    ? const AlwaysStoppedAnimation(0.9) 
                    : null,
                 gaplessPlayback: true,
                 errorBuilder: (ctx, err, stack) {
                      // Depuración visual
                      return Container(
                        decoration: BoxDecoration(
                           color: esPuntoControl ? Colors.red : Colors.blue,
                           shape: BoxShape.circle
                        ),
                        child:  Center(child: Text(widget.numero.toString())),
                      );
                   },
                ),
              ),
            ),
          ),
        ),
    );
  }
}


// COMPONENTE: CABECERA DE PROGRESO
class TarjetaCabeceraProgreso extends StatelessWidget {
  final int seccion;
  final int leccion;
  final VoidCallback? alTocar;
  final bool esModoOscuro;
  final bool mostrarFlechaArriba;   // Si true, muestra flecha ARRIBA (usuario está abajo)
  final bool mostrarFlechaAbajo; // Si true, muestra flecha ABAJO (usuario está arriba)

  const TarjetaCabeceraProgreso({
    super.key,
    required this.seccion,
    required this.leccion,
    this.alTocar,
    this.esModoOscuro = false,
    this.mostrarFlechaArriba = false,
    this.mostrarFlechaAbajo = false,
  });

  @override
  Widget build(BuildContext context) {
    // Colores dinámicos
    final colorFondo = esModoOscuro ? ColoresApp.tarjetaColorOscuro : ColoresApp.tarjetaColor;
    final colorBorde = esModoOscuro ? ColoresApp.bordeOscuro : ColoresApp.bordeClaro;
    final colorSeccion = esModoOscuro ? ColoresApp.textoSecundarioOscuro : ColoresApp.textoSecundarioClaro;
    final colorLeccion = esModoOscuro ? ColoresApp.textoPrincipalOscuro : ColoresApp.textoPrincipalClaro;

    // Icono dinámico
    IconData datosIcono = Icons.map;
    Color colorFondoIcono = ColoresApp.exito; // Verde por defecto
    Color colorIcono = Colors.white;

    if (mostrarFlechaArriba) {
      datosIcono = Icons.arrow_upward;
      colorFondoIcono = esModoOscuro ? Colors.grey.shade700 : Colors.grey.shade300;
      colorIcono = esModoOscuro ? Colors.white70 : Colors.black54;
    } else if (mostrarFlechaAbajo) {
      datosIcono = Icons.arrow_downward;
      colorFondoIcono = esModoOscuro ? Colors.grey.shade700 : Colors.grey.shade300;
      colorIcono = esModoOscuro ? Colors.white70 : Colors.black54;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colorFondo,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorBorde, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1), // Adjusted alpha
            offset: const Offset(0, 4),
            blurRadius: 0,
          )
        ],
      ),
      child: Row(
        children: [
          // Icono dinámico (Flecha o Mapa) - TOCABLE
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: alTocar,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorFondoIcono,
                  shape: BoxShape.circle,
                ),
                child: Icon(datosIcono, color: colorIcono, size: 24),
              ),
            ),
          ),
          const SizedBox(width: 16),
          
          // Textos
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SECCIÓN $seccion',
                style: TextStyle(
                  fontFamily: TipografiaApp.fuentePrincipal,
                  color: colorSeccion,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
              Text(
                'Nivel $leccion',
                style: TextStyle(
                  fontFamily: TipografiaApp.fuentePrincipal,
                  color: colorLeccion,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}



