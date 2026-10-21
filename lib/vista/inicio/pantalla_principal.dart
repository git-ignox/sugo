import 'package:flutter/material.dart';

import '../../modelo/entidades/perfil_usuario.dart';
import '../../controlador/controlador_perfil.dart';
import '../perfil/pantalla_perfil.dart';
import '../../core/tema_app.dart';
import '../aula/pantalla_aulas_central.dart';
import 'pantalla_inicio.dart';
import '../../widgets/fondo_animado.dart';
import '../arbol_habilidades_demo.dart';

import '../mapa/vista_mapa.dart';
import '../../modelo/entidades/aula_virtual.dart';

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
    final perfil = await controladorPerfil.cargarPerfil();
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
                  await controladorPerfil.cerrarSesion();
                  if (!context.mounted) return;
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/login', (route) => false);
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
          setState(() => indiceActual = 1);
        },
        alSeleccionarCurso: (curso) {
          setState(() {
            cursoSeleccionado = curso;
            indiceActual = 1;
          });
        },
        onPerfilModificado: cargarPerfil,
      ),
      VistaMapa(
        cursoActual: cursoSeleccionado,
        tema: perfilUsuario?.tema ?? 'Clásico',
        nodosProporcionados: [
          NodoNivelAula(id: '1', titulo: 'Nivel 1', iconoCode: Icons.filter_1.codePoint, numeroLeccion: 1),
          NodoNivelAula(id: '2', titulo: 'Nivel 2', parentId: '1', iconoCode: Icons.filter_2.codePoint, numeroLeccion: 2),
          NodoNivelAula(id: '3A', titulo: 'Nivel 3A', parentId: '2', iconoCode: Icons.calculate.codePoint, numeroLeccion: 3),
          NodoNivelAula(id: '3B', titulo: 'Nivel 3B', parentId: '2', iconoCode: Icons.extension.codePoint, numeroLeccion: 4),
          NodoNivelAula(id: '5', titulo: 'Nivel 5', parentId: '3A', iconoCode: Icons.filter_5.codePoint, numeroLeccion: 5),
          NodoNivelAula(id: '6', titulo: 'Examen', parentId: '5', tipo: 'examen', iconoCode: Icons.diamond.codePoint, numeroLeccion: 6),
        ],
      ),
      PantallaAulasCentral(perfilUsuario: perfilUsuario!),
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
                  border: Border.all(
                      color: ColoresApp.textoPrincipalClaro, width: 2),
                ),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.white,
                  child: perfilUsuario != null
                      ? ClipOval(
                          child: Image.asset(
                            PerfilUsuario.imagenesAvatar[
                                perfilUsuario!.idAvatar %
                                    PerfilUsuario.imagenesAvatar.length],
                            fit: BoxFit.cover,
                            width: 36,
                            height: 36,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.person, color: Colors.grey),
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: ColoresApp.azulPrimario.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  cursoSeleccionado,
                  style: const TextStyle(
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
                  color:
                      esOscuro ? Colors.white : ColoresApp.textoPrincipalClaro,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ArbolHabilidadesDemo()),
              );
            },
            icon: const Icon(Icons.account_tree),
            color: Colors.greenAccent,
            tooltip: 'Ver Demo Isométrica',
          ),
          // Botón de Aula quitado de aquí (ahora es pestaña principal)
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
                const Icon(Icons.local_fire_department,
                    color: Colors.orange, size: 20),
                const SizedBox(width: 4),
                Text("${perfilUsuario?.racha ?? 0}",
                    style: const TextStyle(
                        color: Colors.orange, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          FondoFigurasAnimadas(esOscuro: esOscuro),
          if (perfilUsuario?.rol == 'profesor')
            PantallaAulasCentral(perfilUsuario: perfilUsuario!)
          else
            IndexedStack(
              index: indiceActual,
              children: vistas,
            ),
        ],
      ),
      bottomNavigationBar: perfilUsuario?.rol == 'profesor' ? null : Container(
        decoration: BoxDecoration(
          color: esOscuro ? const Color(0xFF181920) : Colors.white,
          border: Border(
              top: BorderSide(
                  color: esOscuro ? Colors.white10 : Colors.black12)),
        ),
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).padding.bottom, top: 0),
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
              icon: Icon(Icons.school_outlined),
              selectedIcon:
                  Icon(Icons.school, color: ColoresApp.azulPrimario),
              label: 'Aulas',
            ),
          ],
        ),
      ),
    );
  }
}

