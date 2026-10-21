import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../modelo/entidades/perfil_usuario.dart';
import '../../modelo/entidades/aula_virtual.dart';
import '../../modelo/repositorios/impl_firebase/aulas_firestore.dart';
import '../../core/tema_app.dart';
import '../../servicios/servicio_auth.dart';
import 'pantalla_chat_aula.dart';
import 'pantalla_dashboard_aula.dart';

class PantallaAulasCentral extends StatefulWidget {
  final PerfilUsuario perfilUsuario;

  const PantallaAulasCentral({super.key, required this.perfilUsuario});

  @override
  State<PantallaAulasCentral> createState() => _PantallaAulasCentralState();
}

class _PantallaAulasCentralState extends State<PantallaAulasCentral> {
  final _controladorTexto = TextEditingController();

  /// Retorna el UID de Firebase Auth, con fallback al nombre si no hay sesión.
  String get _idUsuario =>
      servicioAuth.usuarioActual?.uid ?? widget.perfilUsuario.nombreCompleto;

  @override
  void dispose() {
    _controladorTexto.dispose();
    super.dispose();
  }

  void _mostrarDialogoCrearAula() {
    _controladorTexto.clear();
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Crear Nueva Aula'),
          content: TextField(
            controller: _controladorTexto,
            decoration: const InputDecoration(hintText: 'Nombre de la clase (ej: 4to B)'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('CANCELAR')),
            ElevatedButton(
              onPressed: () async {
                final nombre = _controladorTexto.text.trim();
                if (nombre.isNotEmpty) {
                  Navigator.pop(dialogContext);
                  // El profesor se identifica por su UID
                  final resultado = await aulasFirestore.crearAula(nombre, _idUsuario);
                  if (resultado == 'LIMITE_ALCANZADO') {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('⚠️ Has alcanzado el límite máximo de 10 clases.'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    }
                  } else if (resultado != 'EXITO') {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $resultado', maxLines: 2, overflow: TextOverflow.ellipsis)),
                      );
                    }
                  }
                }
              },
              child: const Text('CREAR'),
            ),
          ],
        );
      },
    );
  }

  void _mostrarDialogoUnirseAula() {
    _controladorTexto.clear();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Unirse a un Aula'),
          content: TextField(
            controller: _controladorTexto,
            decoration: const InputDecoration(hintText: 'Código de 6 letras/números'),
            textCapitalization: TextCapitalization.characters,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR')),
            ElevatedButton(
              onPressed: () async {
                final codigo = _controladorTexto.text.trim();
                if (codigo.isNotEmpty) {
                  Navigator.pop(context);
                  // Usar UID real de Firebase Auth como identificador del estudiante
                  final idEstudiante = _idUsuario;
                  final resultado = await aulasFirestore.unirseAula(codigo, idEstudiante);
                  if (resultado == 'CODIGO_INVALIDO') {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Código no válido o no existe.'), backgroundColor: Colors.red),
                      );
                    }
                  } else if (resultado == 'ERROR') {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Error al unirse al aula.')),
                      );
                    }
                  }
                }
              },
              child: const Text('UNIRSE'),
            ),
          ],
        );
      },
    );
  }

  Widget _construirVistaProfesor() {
    return StreamBuilder<List<AulaVirtual>>(
      stream: aulasFirestore.obtenerAulasProfesor(_idUsuario),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final aulas = snapshot.data ?? [];
        if (aulas.isEmpty) {
          return const Center(
            child: Text(
              'No tienes aulas.\nToca el + para crear una.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 18),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(top: 80, bottom: 80, left: 16, right: 16),
          itemCount: aulas.length,
          itemBuilder: (context, index) {
            final aula = aulas[index];
            return Card(
              color: Colors.white.withValues(alpha: 0.1),
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                title: Text(aula.nombre, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text('Estudiantes: ${aula.estudiantesIds.length}', style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: ColoresApp.azulPrimario, borderRadius: BorderRadius.circular(8)),
                          child: Text('Código: ${aula.codigo}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy, color: Colors.white70, size: 20),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: aula.codigo));
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Código copiado')));
                          },
                        )
                      ],
                    ),
                  ],
                ),
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => PantallaDashboardAula(aula: aula, perfilUsuario: widget.perfilUsuario),
                  ));
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _construirVistaEstudiante() {
    return StreamBuilder<AulaVirtual?>(
      // Usar UID real del estudiante para buscar en Firestore
      stream: aulasFirestore.obtenerAulaEstudiante(_idUsuario),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final aula = snapshot.data;
        if (aula == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.school, size: 80, color: Colors.white54),
                const SizedBox(height: 16),
                const Text(
                  'No estás inscrito en ninguna clase.',
                  style: TextStyle(color: Colors.white70, fontSize: 18),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _mostrarDialogoUnirseAula,
                  icon: const Icon(Icons.add),
                  label: const Text('Ingresar Código'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColoresApp.verdeExito,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                )
              ],
            ),
          );
        }
        
        // Si el estudiante tiene aula, mostramos directamente la vista del chat (avisos)
        // pero embebida para que sienta que esta es su área.
        return Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 60, left: 16, right: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ColoresApp.azulPrimario.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.class_, color: Colors.white, size: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(aula.nombre, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        Text('Prof. ${aula.idProfesor}', style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.exit_to_app, color: Colors.white),
                    tooltip: 'Cambiar de Aula',
                    onPressed: _mostrarDialogoUnirseAula,
                  )
                ],
              ),
            ),
            Expanded(
              child: ChatAulaIntegrado(aula: aula, perfilUsuario: widget.perfilUsuario),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final esProfesor = widget.perfilUsuario.rol == 'profesor';

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: esProfesor
          ? FloatingActionButton(
              onPressed: _mostrarDialogoCrearAula,
              backgroundColor: ColoresApp.azulPrimario,
              child: const Icon(Icons.add),
            )
          : null, // El estudiante se une con un botón en el centro si no tiene aula
      body: esProfesor ? _construirVistaProfesor() : _construirVistaEstudiante(),
    );
  }
}
