import 'dart:math';
import 'package:flutter/material.dart';
import '../../modelo/entidades/aula_virtual.dart';
import '../../modelo/entidades/perfil_usuario.dart';
import '../../modelo/repositorios/impl_firebase/aulas_firestore.dart';
import '../../core/tema_app.dart';

class PestanaTorneos extends StatefulWidget {
  final AulaVirtual aula;
  final PerfilUsuario perfilUsuario;

  const PestanaTorneos({super.key, required this.aula, required this.perfilUsuario});

  @override
  State<PestanaTorneos> createState() => _PestanaTorneosState();
}

class _PestanaTorneosState extends State<PestanaTorneos> {
  final _ctrlNombre = TextEditingController();
  final _ctrlDescripcion = TextEditingController();
  String _modalidad = 'individual';

  @override
  void dispose() {
    _ctrlNombre.dispose();
    _ctrlDescripcion.dispose();
    super.dispose();
  }

  void _mostrarDialogoCrearTorneo() {
    _ctrlNombre.clear();
    _ctrlDescripcion.clear();
    _modalidad = 'individual';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: ColoresApp.fondoOscuro,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Row(
                children: [
                  Icon(Icons.emoji_events, color: Colors.amber),
                  SizedBox(width: 8),
                  Text('Nuevo Torneo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _ctrlNombre,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Nombre del Torneo',
                        labelStyle: const TextStyle(color: Colors.white70),
                        hintText: 'Ej: Desafío de Cálculo Relámpago',
                        hintStyle: const TextStyle(color: Colors.white30),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white24)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: ColoresApp.azulPrimario)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _ctrlDescripcion,
                      style: const TextStyle(color: Colors.white),
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Descripción / Instrucciones',
                        labelStyle: const TextStyle(color: Colors.white70),
                        hintText: 'Ej: ¡Compite resolviendo ejercicios y acumula puntos!',
                        hintStyle: const TextStyle(color: Colors.white30),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white24)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: ColoresApp.azulPrimario)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _modalidad,
                      dropdownColor: ColoresApp.azulOscuro,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Modalidad de Participación',
                        labelStyle: const TextStyle(color: Colors.white70),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white24)),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'individual',
                          child: Text('Individual (Cada alumno suma sus puntos)'),
                        ),
                        DropdownMenuItem(
                          value: 'parejas',
                          child: Text('Parejas al Azar (Equipos colaborativos)'),
                        ),
                      ],
                      onChanged: (val) {
                        setDialogState(() {
                          _modalidad = val ?? 'individual';
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    final nombre = _ctrlNombre.text.trim();
                    final descripcion = _ctrlDescripcion.text.trim();
                    if (nombre.isEmpty) return;

                    Navigator.pop(ctx);

                    final nuevoTorneo = TorneoAula(
                      id: 'torneo_${DateTime.now().millisecondsSinceEpoch}',
                      nombre: nombre,
                      descripcion: descripcion,
                      activo: true,
                      estado: 'activo',
                      modalidad: _modalidad,
                      equipos: _generarEquipos(),
                      puntajes: {},
                      ganadores: [],
                      fechaCreacion: DateTime.now(),
                    );

                    // 1. Guardar en Firestore
                    await aulasFirestore.guardarTorneo(widget.aula.id, nuevoTorneo);

                    // 2. Publicar aviso oficial en el Muro
                    await aulasFirestore.publicarAvisoTorneo(
                      widget.aula.id,
                      nuevoTorneo,
                      'torneo_creado',
                      widget.perfilUsuario.nombreCompleto,
                    );

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('🏆 Torneo creado y publicado en el Muro con éxito.'),
                          backgroundColor: ColoresApp.verdeExito,
                        ),
                      );
                    }
                  },
                  child: const Text('Comenzar y Publicar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Map<String, List<String>> _generarEquipos() {
    if (_modalidad == 'individual') {
      return {};
    }

    final estudiantes = List<String>.from(widget.aula.estudiantesIds);
    if (estudiantes.isEmpty) {
      return {
        'Equipo 1': [widget.perfilUsuario.nombreCompleto],
      };
    }

    estudiantes.shuffle(Random());
    final Map<String, List<String>> equipos = {};
    int equipoContador = 1;

    for (int i = 0; i < estudiantes.length; i += 2) {
      if (i + 1 < estudiantes.length) {
        equipos['Equipo $equipoContador'] = [estudiantes[i], estudiantes[i + 1]];
      } else {
        equipos['Equipo $equipoContador'] = [estudiantes[i]];
      }
      equipoContador++;
    }
    return equipos;
  }

  Future<void> _cambiarEstadoTorneo(TorneoAula torneo, String nuevoEstado) async {
    final bool estaActivo = nuevoEstado == 'activo';
    List<String> ganadores = List.from(torneo.ganadores);

    if (nuevoEstado == 'finalizado') {
      // Calcular ganadores según el puntaje más alto
      if (torneo.puntajes.isNotEmpty) {
        final sorted = torneo.puntajes.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final maxPuntos = sorted.first.value;
        ganadores = sorted.where((e) => e.value == maxPuntos).map((e) => '${e.key} ($maxPuntos pts)').toList();
      } else {
        ganadores = ['Sin participantes'];
      }
    }

    final torneoActualizado = torneo.copyWith(
      activo: estaActivo,
      estado: nuevoEstado,
      ganadores: ganadores,
      fechaCreacion: torneo.fechaCreacion,
    );

    await aulasFirestore.guardarTorneo(widget.aula.id, torneoActualizado);

    if (nuevoEstado == 'finalizado') {
      await aulasFirestore.publicarAvisoTorneo(
        widget.aula.id,
        torneoActualizado,
        'torneo_finalizado',
        widget.perfilUsuario.nombreCompleto,
      );
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(nuevoEstado == 'finalizado'
              ? '🏁 Torneo finalizado y ganadores anunciados en el Muro.'
              : 'Estado del torneo actualizado a $nuevoEstado.'),
          backgroundColor: ColoresApp.azulPrimario,
        ),
      );
    }
  }

  Future<void> _participarRondaRapida(TorneoAula torneo) async {
    // Generar 3 preguntas aleatorias de suma o multiplicación rápida
    final random = Random();
    int puntosGanados = 0;

    for (int ronda = 1; ronda <= 3; ronda++) {
      if (!mounted) return;
      final a = random.nextInt(9) + 2;
      final b = random.nextInt(9) + 2;
      final resEsperado = a + b;

      final TextEditingController ctrlResp = TextEditingController();

      final acerto = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) {
          return AlertDialog(
            backgroundColor: ColoresApp.fondoOscuro,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text(
              'Ronda del Torneo ($ronda/3)',
              style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '¿Cuánto es $a + $b?',
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: ctrlResp,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  style: const TextStyle(color: Colors.white, fontSize: 22),
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    hintText: 'Tu respuesta',
                    hintStyle: const TextStyle(color: Colors.white30),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Rendirse', style: TextStyle(color: Colors.white38)),
              ),
              ElevatedButton(
                onPressed: () {
                  final valor = int.tryParse(ctrlResp.text.trim());
                  Navigator.pop(ctx, valor == resEsperado);
                },
                child: const Text('Responder'),
              ),
            ],
          );
        },
      );

      if (acerto == true) {
        puntosGanados += 100;
      }
    }

    if (puntosGanados > 0 && mounted) {
      // Determinar a quién sumar los puntos
      String participanteKey = widget.perfilUsuario.nombreCompleto;

      if (torneo.modalidad == 'parejas') {
        // Buscar a qué equipo pertenece
        for (var entry in torneo.equipos.entries) {
          if (entry.value.contains(widget.perfilUsuario.nombreCompleto) ||
              entry.value.contains(widget.perfilUsuario.rol)) {
            participanteKey = entry.key;
            break;
          }
        }
      }

      final nuevosPuntajes = Map<String, int>.from(torneo.puntajes);
      nuevosPuntajes[participanteKey] = (nuevosPuntajes[participanteKey] ?? 0) + puntosGanados;

      final torneoActualizado = torneo.copyWith(puntajes: nuevosPuntajes);
      await aulasFirestore.guardarTorneo(widget.aula.id, torneoActualizado);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🎉 ¡Sumaste $puntosGanados puntos al torneo para $participanteKey!'),
            backgroundColor: ColoresApp.verdeExito,
          ),
        );
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No sumaste puntos en esta ronda. ¡Inténtalo de nuevo!'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final esProfesor = widget.perfilUsuario.rol == 'profesor';

    return Column(
      children: [
        if (esProfesor)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              onPressed: _mostrarDialogoCrearTorneo,
              icon: const Icon(Icons.add_circle_outline, size: 24),
              label: const Text('CREAR Y PUBLICAR TORNEO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber.shade700,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
              ),
            ),
          ),
        Expanded(
          child: StreamBuilder<List<TorneoAula>>(
            stream: aulasFirestore.obtenerTorneos(widget.aula.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final torneos = snapshot.data ?? [];
              if (torneos.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.emoji_events_outlined, size: 70, color: Colors.amber.withValues(alpha: 0.6)),
                        const SizedBox(height: 16),
                        const Text(
                          'No hay torneos registrados.',
                          style: TextStyle(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          esProfesor
                              ? 'Toca el botón arriba para crear un torneo relámpago para tus alumnos.'
                              : 'Espera a que tu profesor inicie un torneo para competir.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white54, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: torneos.length,
                itemBuilder: (context, index) {
                  final torneo = torneos[index];
                  final estaActivo = torneo.activo && torneo.estado == 'activo';
                  final estaFinalizado = torneo.estado == 'finalizado';

                  return Card(
                    color: estaActivo
                        ? ColoresApp.azulOscuro.withValues(alpha: 0.8)
                        : Colors.white.withValues(alpha: 0.05),
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(
                        color: estaActivo ? Colors.amber.withValues(alpha: 0.6) : Colors.white12,
                        width: estaActivo ? 2 : 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: estaActivo ? Colors.amber.withValues(alpha: 0.2) : Colors.white10,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  estaFinalizado ? Icons.workspace_premium : Icons.emoji_events,
                                  color: estaActivo ? Colors.amber : Colors.white54,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      torneo.nombre,
                                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                    ),
                                    if (torneo.descripcion.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(torneo.descripcion, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                                    ],
                                  ],
                                ),
                              ),
                              _chipEstado(torneo.estado),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: ColoresApp.azulPrimario.withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Modalidad: ${torneo.modalidad.toUpperCase()}',
                                  style: const TextStyle(color: ColoresApp.azulPrimario, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Tabla de posiciones en vivo
                          if (torneo.puntajes.isNotEmpty) ...[
                            const Text(
                              'TABLA DE POSICIONES:',
                              style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                            ),
                            const SizedBox(height: 6),
                            ..._construirPodioPuntajes(torneo.puntajes),
                            const SizedBox(height: 10),
                          ],

                          // Si finalizó y hay ganadores
                          if (estaFinalizado && torneo.ganadores.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.amber.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.military_tech, color: Colors.amber, size: 24),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Ganador(es): ${torneo.ganadores.join(", ")}',
                                      style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],

                          // Parejas asignadas
                          if (torneo.modalidad == 'parejas' && torneo.equipos.isNotEmpty) ...[
                            Theme(
                              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                              child: ExpansionTile(
                                tilePadding: EdgeInsets.zero,
                                title: Text(
                                  'Ver Equipos Asignados (${torneo.equipos.length})',
                                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                                ),
                                children: torneo.equipos.entries.map((e) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.group, size: 16, color: Colors.amber),
                                        const SizedBox(width: 8),
                                        Text('${e.key}: ', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                                        Expanded(
                                          child: Text(e.value.join(" y "), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],

                          const SizedBox(height: 12),

                          // Botones de acción
                          Row(
                            children: [
                              if (estaActivo)
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => _participarRondaRapida(torneo),
                                    icon: const Icon(Icons.play_arrow),
                                    label: const Text('Jugar Ronda (+Pts)'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: ColoresApp.verdeExito,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                  ),
                                ),
                              if (esProfesor) ...[
                                const SizedBox(width: 8),
                                PopupMenuButton<String>(
                                  icon: const Icon(Icons.more_vert, color: Colors.white70),
                                  color: ColoresApp.azulOscuro,
                                  onSelected: (val) {
                                    if (val == 'finalizar') {
                                      _cambiarEstadoTorneo(torneo, 'finalizado');
                                    } else if (val == 'pausar') {
                                      _cambiarEstadoTorneo(torneo, torneo.estado == 'pausado' ? 'activo' : 'pausado');
                                    }
                                  },
                                  itemBuilder: (ctx) => [
                                    if (!estaFinalizado)
                                      PopupMenuItem(
                                        value: 'pausar',
                                        child: Row(
                                          children: [
                                            Icon(torneo.estado == 'pausado' ? Icons.play_arrow : Icons.pause, color: Colors.orange, size: 20),
                                            const SizedBox(width: 8),
                                            Text(torneo.estado == 'pausado' ? 'Reanudar' : 'Pausar', style: const TextStyle(color: Colors.white)),
                                          ],
                                        ),
                                      ),
                                    if (!estaFinalizado)
                                      const PopupMenuItem(
                                        value: 'finalizar',
                                        child: Row(
                                          children: [
                                            Icon(Icons.flag, color: Colors.redAccent, size: 20),
                                            SizedBox(width: 8),
                                            Text('Finalizar y Proclamar', style: TextStyle(color: Colors.white)),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _chipEstado(String estado) {
    Color col;
    String label;
    switch (estado) {
      case 'activo':
        col = ColoresApp.verdeExito;
        label = 'EN VIVO';
        break;
      case 'pausado':
        col = Colors.orange;
        label = 'PAUSADO';
        break;
      case 'finalizado':
      default:
        col = Colors.grey;
        label = 'FINALIZADO';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: col.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: col, width: 1.5),
      ),
      child: Text(label, style: TextStyle(color: col, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  List<Widget> _construirPodioPuntajes(Map<String, int> puntajes) {
    final list = puntajes.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return list.take(3).map((e) {
      final index = list.indexOf(e);
      final medalla = index == 0 ? '🥇' : (index == 1 ? '🥈' : '🥉');
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$medalla ${e.key}', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
            Text('${e.value} pts', style: const TextStyle(color: Colors.amber, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    }).toList();
  }
}
