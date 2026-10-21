import 'package:flutter/material.dart';
import '../../modelo/entidades/aula_virtual.dart';
import '../../modelo/entidades/perfil_usuario.dart';
import '../../modelo/repositorios/impl_firebase/aulas_firestore.dart';
import '../../core/tema_app.dart';

class PestanaEstudiantesRanking extends StatefulWidget {
  final AulaVirtual aula;
  final PerfilUsuario perfilUsuario;

  const PestanaEstudiantesRanking({super.key, required this.aula, required this.perfilUsuario});

  @override
  State<PestanaEstudiantesRanking> createState() => _PestanaEstudiantesRankingState();
}

class _PestanaEstudiantesRankingState extends State<PestanaEstudiantesRanking> {
  bool _ordenarPorXP = true; // false = ordenar por Niveles
  List<Map<String, dynamic>> _ranking = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarRanking();
  }

  @override
  void didUpdateWidget(PestanaEstudiantesRanking oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.aula.estudiantesIds != widget.aula.estudiantesIds) {
      _cargarRanking();
    }
  }

  Future<void> _cargarRanking() async {
    if (!mounted) return;
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final datos = await aulasFirestore.obtenerRankingAulaPorUids(widget.aula.estudiantesIds);
      if (!mounted) return;
      setState(() {
        _ranking = datos;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: ColoresApp.azulOscuro.withValues(alpha: 0.5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Ordenar por: ', style: TextStyle(color: Colors.white70, fontSize: 16)),
              const SizedBox(width: 16),
              ToggleButtons(
                isSelected: [_ordenarPorXP, !_ordenarPorXP],
                onPressed: (index) {
                  setState(() {
                    _ordenarPorXP = index == 0;
                  });
                },
                fillColor: ColoresApp.verdeExito.withValues(alpha: 0.2),
                selectedColor: ColoresApp.verdeExito,
                color: Colors.white54,
                borderRadius: BorderRadius.circular(8),
                children: const [
                  Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('XP', style: TextStyle(fontWeight: FontWeight.bold))),
                  Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Niveles', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white54),
                tooltip: 'Actualizar',
                onPressed: _cargarRanking,
              ),
            ],
          ),
        ),
        Expanded(
          child: _cargando
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(child: Text('Error: $_error', style: const TextStyle(color: Colors.red)))
                  : _ranking.isEmpty
                      ? const Center(
                          child: Text('Aún no hay estudiantes inscritos.', style: TextStyle(color: Colors.white70)),
                        )
                      : _construirLista(),
        ),
      ],
    );
  }

  Widget _construirLista() {
    // Ordenar según el toggle seleccionado
    final rankingOrdenado = List<Map<String, dynamic>>.from(_ranking);
    rankingOrdenado.sort((a, b) {
      if (_ordenarPorXP) {
        return (b['xpTotal'] as int).compareTo(a['xpTotal'] as int);
      } else {
        return (b['nivelesCompletados'] as int).compareTo(a['nivelesCompletados'] as int);
      }
    });

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: rankingOrdenado.length,
      itemBuilder: (context, index) {
        final est = rankingOrdenado[index];
        final String avatarPath = PerfilUsuario.imagenesAvatar[
            (est['idAvatar'] as int).clamp(0, PerfilUsuario.imagenesAvatar.length - 1)];

        return Card(
          color: Colors.white.withValues(alpha: 0.05),
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            leading: CircleAvatar(
              radius: 24,
              backgroundImage: AssetImage(avatarPath),
              backgroundColor: Colors.transparent,
            ),
            title: Text(
              est['nombre'] ?? 'Desconocido',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              _ordenarPorXP 
                  ? '${est['xpTotal']} Puntos (XP)' 
                  : '${est['nivelesCompletados']} Niveles Completados',
              style: const TextStyle(color: ColoresApp.verdeExito),
            ),
            trailing: CircleAvatar(
              backgroundColor: index == 0 
                  ? Colors.amber 
                  : (index == 1 ? Colors.grey.shade400 : (index == 2 ? Colors.brown.shade300 : ColoresApp.azulPrimario)),
              child: Text(
                '#${index + 1}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        );
      },
    );
  }
}
