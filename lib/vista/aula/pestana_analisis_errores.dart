import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../modelo/entidades/aula_virtual.dart';
import '../../modelo/entidades/perfil_usuario.dart';
import '../../core/tema_app.dart';

class PestanaAnalisisErrores extends StatefulWidget {
  final AulaVirtual aula;
  final PerfilUsuario perfilUsuario;

  const PestanaAnalisisErrores({super.key, required this.aula, required this.perfilUsuario});

  @override
  State<PestanaAnalisisErrores> createState() => _PestanaAnalisisErroresState();
}

class _PestanaAnalisisErroresState extends State<PestanaAnalisisErrores> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  bool _cargando = true;
  String? _error;
  
  // Mapa de idOperacion -> cantidad total de errores en el aula
  Map<String, int> _erroresTotales = {};
  // Mapa de idOperacion -> lista de nombres de alumnos con esa dificultad
  Map<String, List<String>> _alumnosPorDificultad = {};
  // Operación seleccionada para ver detalles
  String? _operacionSeleccionada;

  @override
  void initState() {
    super.initState();
    _cargarAnalisisErrores();
  }

  @override
  void didUpdateWidget(PestanaAnalisisErrores oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.aula.estudiantesIds != widget.aula.estudiantesIds) {
      _cargarAnalisisErrores();
    }
  }

  Future<void> _cargarAnalisisErrores() async {
    if (!mounted) return;
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final Map<String, int> totales = {};
      final Map<String, List<String>> alumnosDif = {};

      final uids = widget.aula.estudiantesIds;

      for (final uid in uids) {
        // 1. Obtener nombre del estudiante
        String nombreEstudiante = 'Estudiante';
        try {
          final docUser = await _db.collection('usuarios').doc(uid).get();
          if (docUser.exists) {
            nombreEstudiante = docUser.data()?['nombreCompleto'] ?? 'Estudiante';
          }
        } catch (_) {}

        // 2. Obtener debilidades registradas en Firestore
        try {
          final debilidadesSnap = await _db
              .collection('usuarios')
              .doc(uid)
              .collection('debilidades')
              .get();

          for (final doc in debilidadesSnap.docs) {
            final data = doc.data();
            final idOp = data['idOperacion'] as String? ?? doc.id;
            final cant = (data['cantidadErrores'] as num?)?.toInt() ?? 1;
            totales[idOp] = (totales[idOp] ?? 0) + cant;

            alumnosDif.putIfAbsent(idOp, () => []);
            if (!alumnosDif[idOp]!.contains(nombreEstudiante)) {
              alumnosDif[idOp]!.add(nombreEstudiante);
            }
          }
        } catch (_) {}

        // 3. Revisar también el historial de errores del perfil si existe
        try {
          final docUser = await _db.collection('usuarios').doc(uid).get();
          if (docUser.exists) {
            final data = docUser.data() ?? {};
            final erroresHist = data['erroresHistorial'] as List<dynamic>? ?? [];
            for (final err in erroresHist) {
              if (err is Map) {
                final op = err['operacion']?.toString() ?? '+';
                final tipo = err['tipoError']?.toString() ?? 'Error General';
                final key = '${op}_$tipo';
                totales[key] = (totales[key] ?? 0) + 1;
                alumnosDif.putIfAbsent(key, () => []);
                if (!alumnosDif[key]!.contains(nombreEstudiante)) {
                  alumnosDif[key]!.add(nombreEstudiante);
                }
              }
            }
          }
        } catch (_) {}
      }

      if (!mounted) return;
      setState(() {
        _erroresTotales = totales;
        _alumnosPorDificultad = alumnosDif;
        if (totales.isNotEmpty && _operacionSeleccionada == null) {
          final ordenadas = totales.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
          _operacionSeleccionada = ordenadas.first.key;
        }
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

  Color _obtenerColorCalor(int cantidad, int maximo) {
    if (maximo == 0) return ColoresApp.verdeExito;
    final ratio = (cantidad / maximo).clamp(0.0, 1.0);
    if (ratio < 0.25) {
      return const Color(0xFF4CAF50); // Verde (Bajo)
    } else if (ratio < 0.50) {
      return const Color(0xFFFFEB3B); // Amarillo (Leve)
    } else if (ratio < 0.75) {
      return const Color(0xFFFF9800); // Naranja (Moderado)
    } else {
      return const Color(0xFFF44336); // Rojo (Crítico)
    }
  }

  String _formatearNombreOperacion(String key) {
    return key
        .replaceAll('_', ' ')
        .replaceAll('+', 'Suma')
        .replaceAll('-', 'Resta')
        .replaceAll('x', 'Multiplicación')
        .replaceAll('/', 'División');
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
              const SizedBox(height: 12),
              Text('Error al cargar análisis: $_error', style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _cargarAnalisisErrores,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (_erroresTotales.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.verified, size: 80, color: ColoresApp.verdeExito.withValues(alpha: 0.9)),
              const SizedBox(height: 16),
              const Text(
                '¡Excelente progreso en la clase!',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'No se han registrado dificultades ni errores recurrentes en los alumnos inscritos aún.',
                style: TextStyle(color: Colors.white70, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: _cargarAnalisisErrores,
                icon: const Icon(Icons.refresh, color: Colors.white70),
                label: const Text('Actualizar Análisis', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    final ordenados = _erroresTotales.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxErrores = ordenados.first.value;
    final totalFallos = ordenados.fold<int>(0, (acumulado, e) => acumulado + e.value);

    return Column(
      children: [
        // Encabezado del Mapa de Calor
        Container(
          padding: const EdgeInsets.all(16),
          color: ColoresApp.azulOscuro.withValues(alpha: 0.7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.local_fire_department, color: Colors.amber, size: 24),
                      SizedBox(width: 8),
                      Text(
                        'Mapa de Calor de Dificultades',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.white70, size: 20),
                    tooltip: 'Recargar',
                    onPressed: _cargarAnalisisErrores,
                  )
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Alumnos analizados: ${widget.aula.estudiantesIds.length}  |  Fallos registrados: $totalFallos',
                style: const TextStyle(color: Colors.white60, fontSize: 13),
              ),
              const SizedBox(height: 12),
              // Barra de leyenda del calor
              Row(
                children: [
                  _itemLeyenda(const Color(0xFF4CAF50), 'Dominado (0-25%)'),
                  const SizedBox(width: 12),
                  _itemLeyenda(const Color(0xFFFFEB3B), 'Leve (25-50%)'),
                  const SizedBox(width: 12),
                  _itemLeyenda(const Color(0xFFFF9800), 'Moderado'),
                  const SizedBox(width: 12),
                  _itemLeyenda(const Color(0xFFF44336), 'Crítico (75%+)'),
                ],
              )
            ],
          ),
        ),

        // Matriz de calor (Grid de celdas temáticas)
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'MATRIZ DE DIFICULTADES POR TEMA',
                style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: ordenados.map((entry) {
                  final colorCalor = _obtenerColorCalor(entry.value, maxErrores);
                  final esSeleccionada = entry.key == _operacionSeleccionada;

                  return InkWell(
                    onTap: () {
                      setState(() {
                        _operacionSeleccionada = entry.key;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 165,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorCalor.withValues(alpha: esSeleccionada ? 0.35 : 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: esSeleccionada ? Colors.white : colorCalor,
                          width: esSeleccionada ? 2.5 : 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: colorCalor,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${entry.value} errores',
                                  style: TextStyle(
                                    color: colorCalor.computeLuminance() > 0.5 ? Colors.black : Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.circle,
                                size: 10,
                                color: colorCalor,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _formatearNombreOperacion(entry.key),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              // Detalle de la dificultad seleccionada
              if (_operacionSeleccionada != null) ...[
                const Divider(color: Colors.white24),
                const SizedBox(height: 12),
                Text(
                  'DETALLE DE ATENCIÓN: ${_formatearNombreOperacion(_operacionSeleccionada!)}',
                  style: const TextStyle(color: Colors.amber, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
                const SizedBox(height: 12),
                Card(
                  color: Colors.white.withValues(alpha: 0.05),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.people_outline, color: ColoresApp.azulPrimario, size: 22),
                            const SizedBox(width: 8),
                            Text(
                              'Alumnos con dificultades en este tema (${_alumnosPorDificultad[_operacionSeleccionada]?.length ?? 0}):',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: (_alumnosPorDificultad[_operacionSeleccionada] ?? []).map((alumno) {
                            return Chip(
                              avatar: const Icon(Icons.person, size: 16, color: Colors.white70),
                              label: Text(alumno, style: const TextStyle(color: Colors.white, fontSize: 12)),
                              backgroundColor: Colors.white.withValues(alpha: 0.12),
                              side: const BorderSide(color: Colors.white24),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: ColoresApp.amarilloAtencion.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: ColoresApp.amarilloAtencion.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.lightbulb_outline, color: ColoresApp.amarilloAtencion, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Sugerencia pedagógica: Asigna una lección de refuerzo en el Constructor para ${_formatearNombreOperacion(_operacionSeleccionada!)}.',
                                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _itemLeyenda(Color color, String texto) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(texto, style: const TextStyle(color: Colors.white60, fontSize: 11)),
      ],
    );
  }
}
