import 'package:flutter/material.dart';
import '../../modelo/entidades/aula_virtual.dart';
import '../../modelo/entidades/perfil_usuario.dart';
import '../../core/tema_app.dart';
import 'pantalla_chat_aula.dart';
import 'pestana_estudiantes_ranking.dart';
import 'pestana_constructor_niveles.dart';
import 'pestana_torneos.dart';
import 'pestana_analisis_errores.dart';

class PantallaDashboardAula extends StatefulWidget {
  final AulaVirtual aula;
  final PerfilUsuario perfilUsuario;

  const PantallaDashboardAula({super.key, required this.aula, required this.perfilUsuario});

  @override
  State<PantallaDashboardAula> createState() => _PantallaDashboardAulaState();
}

class _PantallaDashboardAulaState extends State<PantallaDashboardAula> {
  int _indiceActual = 0;

  late final List<Widget> _pestanas;

  @override
  void initState() {
    super.initState();
    _pestanas = [
      ChatAulaIntegrado(aula: widget.aula, perfilUsuario: widget.perfilUsuario),
      PestanaEstudiantesRanking(aula: widget.aula, perfilUsuario: widget.perfilUsuario),
      PestanaConstructorNiveles(aula: widget.aula, perfilUsuario: widget.perfilUsuario),
      PestanaTorneos(aula: widget.aula, perfilUsuario: widget.perfilUsuario),
      PestanaAnalisisErrores(aula: widget.aula, perfilUsuario: widget.perfilUsuario),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _indiceActual = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColoresApp.fondoOscuro,
      appBar: AppBar(
        title: Text(widget.aula.nombre),
        backgroundColor: ColoresApp.azulPrimario,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(
              child: Text(
                'Código: ${widget.aula.codigo}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _indiceActual,
        children: _pestanas,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.black87,
        selectedItemColor: ColoresApp.verdeExito,
        unselectedItemColor: Colors.white54,
        currentIndex: _indiceActual,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.forum),
            label: 'Muro',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard),
            label: 'Ranking',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_tree),
            label: 'Constructor',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events),
            label: 'Torneos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_fire_department),
            label: 'Análisis',
          ),
        ],
      ),
    );
  }
}
