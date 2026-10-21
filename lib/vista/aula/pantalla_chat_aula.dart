import 'package:flutter/material.dart';
import '../../modelo/entidades/aula_virtual.dart';
import '../../modelo/entidades/mensaje_aula.dart';
import '../../modelo/entidades/perfil_usuario.dart';
import '../../modelo/repositorios/impl_firebase/aulas_firestore.dart';
import '../../core/tema_app.dart';

class PantallaChatAula extends StatelessWidget {
  final AulaVirtual aula;
  final PerfilUsuario perfilUsuario;

  const PantallaChatAula({super.key, required this.aula, required this.perfilUsuario});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(aula.nombre),
        backgroundColor: ColoresApp.azulPrimario,
      ),
      body: ChatAulaIntegrado(aula: aula, perfilUsuario: perfilUsuario),
    );
  }
}

// Widget extraído para poder embeberlo tanto en una nueva ruta (Profesor) como directamente en la central (Estudiante)
class ChatAulaIntegrado extends StatefulWidget {
  final AulaVirtual aula;
  final PerfilUsuario perfilUsuario;

  const ChatAulaIntegrado({super.key, required this.aula, required this.perfilUsuario});

  @override
  State<ChatAulaIntegrado> createState() => _ChatAulaIntegradoState();
}

class _ChatAulaIntegradoState extends State<ChatAulaIntegrado> {
  final _controladorMensaje = TextEditingController();

  void _enviar() {
    final texto = _controladorMensaje.text.trim();
    if (texto.isEmpty) return;
    
    aulasFirestore.enviarMensaje(
      widget.aula.id, 
      texto, 
      widget.perfilUsuario.nombreCompleto
    );
    _controladorMensaje.clear();
  }

  void _mostrarDialogoAvisoOficial() {
    final ctrlTitulo = TextEditingController();
    final ctrlContenido = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: ColoresApp.fondoOscuro,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Row(
            children: [
              Icon(Icons.campaign, color: Colors.amber),
              SizedBox(width: 8),
              Text('Publicar Aviso Oficial', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrlTitulo,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Título del Comunicado',
                  labelStyle: const TextStyle(color: Colors.white70),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrlContenido,
                style: const TextStyle(color: Colors.white),
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Mensaje para todos los alumnos',
                  labelStyle: const TextStyle(color: Colors.white70),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              onPressed: () async {
                final titulo = ctrlTitulo.text.trim();
                final contenido = ctrlContenido.text.trim();
                if (titulo.isEmpty || contenido.isEmpty) return;
                Navigator.pop(ctx);
                await aulasFirestore.publicarAviso(
                  widget.aula.id,
                  titulo,
                  contenido,
                  widget.perfilUsuario.nombreCompleto,
                );
              },
              child: const Text('Publicar en el Muro'),
            ),
          ],
        );
      },
    );
  }

  String _formatearTiempoRelativo(DateTime fecha) {
    final diff = DateTime.now().difference(fecha);
    if (diff.inSeconds < 60) return 'hace un momento';
    if (diff.inMinutes < 60) return 'hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'hace ${diff.inHours} h';
    return 'hace ${diff.inDays} d';
  }

  @override
  void dispose() {
    _controladorMensaje.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final esProfesor = widget.perfilUsuario.rol == 'profesor';

    return Column(
      children: [
        // Botón rápido para profesor de publicar comunicado oficial
        if (esProfesor)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.black26,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.feed_outlined, color: Colors.white70, size: 20),
                    SizedBox(width: 8),
                    Text('Muro de Comunicados y Torneos', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                ),
                TextButton.icon(
                  onPressed: _mostrarDialogoAvisoOficial,
                  icon: const Icon(Icons.campaign, color: Colors.amber, size: 18),
                  label: const Text('Crear Aviso', style: TextStyle(color: Colors.amber, fontSize: 13, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        Expanded(
          child: StreamBuilder<List<MensajeAula>>(
            stream: aulasFirestore.obtenerMensajesAula(widget.aula.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final mensajes = snapshot.data ?? [];
              if (mensajes.isEmpty) {
                return const Center(
                  child: Text('Aún no hay avisos ni actividad en este muro.', style: TextStyle(color: Colors.grey)),
                );
              }
              return ListView.builder(
                reverse: true, // Para que los mensajes nuevos salgan abajo
                padding: const EdgeInsets.all(16),
                itemCount: mensajes.length,
                itemBuilder: (context, index) {
                  final msj = mensajes[index];
                  return _construirElementoMuro(msj);
                },
              );
            },
          ),
        ),
        // Área para escribir mensaje
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8).copyWith(bottom: MediaQuery.of(context).padding.bottom + 8),
          color: Colors.black12,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controladorMensaje,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: esProfesor ? 'Escribe un aviso para tus alumnos...' : 'Preguntar algo al aula...',
                    hintStyle: const TextStyle(color: Colors.white54),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.1),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onSubmitted: (_) => _enviar(),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: ColoresApp.verdeExito,
                child: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white),
                  onPressed: _enviar,
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  Widget _construirElementoMuro(MensajeAula msj) {
    switch (msj.tipo) {
      case 'torneo_creado':
        return _tarjetaTorneoCreado(msj);
      case 'torneo_finalizado':
        return _tarjetaTorneoFinalizado(msj);
      case 'aviso':
        return _tarjetaAvisoOficial(msj);
      default:
        return _burbujaMensajeEstandar(msj);
    }
  }

  Widget _tarjetaTorneoCreado(MensajeAula msj) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1C10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.shade700, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.emoji_events, color: Colors.amber, size: 24),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '🏆 ¡NUEVO TORNEO PUBLICADO!',
                        style: TextStyle(color: Colors.amber, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                      ),
                      Text(
                        _formatearTiempoRelativo(msj.fecha),
                        style: const TextStyle(color: Colors.white38, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: ColoresApp.verdeExito,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('EN VIVO', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (msj.titulo != null && msj.titulo!.isNotEmpty) ...[
              Text(
                msj.titulo!,
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
            ],
            Text(
              msj.contenido,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            if (msj.datosExtra != null && msj.datosExtra!['modalidad'] != null) ...[
              const SizedBox(height: 8),
              Text(
                'Modalidad: ${(msj.datosExtra!['modalidad'] as String).toUpperCase()}',
                style: const TextStyle(color: Colors.amberAccent, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Publicado por: ${msj.autorNombre}',
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                ),
                const Text(
                  'Pestaña Torneos para competir ➔',
                  style: TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaTorneoFinalizado(MensajeAula msj) {
    final ganadores = msj.datosExtra?['ganadores'] as List<dynamic>? ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1428),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.purpleAccent, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.purple.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.workspace_premium, color: Colors.purpleAccent, size: 24),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '🎖️ RESULTADOS OFICIALES DEL TORNEO',
                        style: TextStyle(color: Colors.purpleAccent, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        _formatearTiempoRelativo(msj.fecha),
                        style: const TextStyle(color: Colors.white38, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (msj.titulo != null)
              Text(
                msj.titulo!,
                style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
              ),
            const SizedBox(height: 4),
            Text(msj.contenido, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            if (ganadores.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Text('🥇 Podio:', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        ganadores.join(', '),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _tarjetaAvisoOficial(MensajeAula msj) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: ColoresApp.azulOscuro.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColoresApp.azulPrimario, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.campaign, color: Colors.amber, size: 22),
                const SizedBox(width: 8),
                const Text(
                  'COMUNICADO OFICIAL DEL PROFESOR',
                  style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
                const Spacer(),
                Text(
                  _formatearTiempoRelativo(msj.fecha),
                  style: const TextStyle(color: Colors.white38, fontSize: 10),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (msj.titulo != null && msj.titulo!.isNotEmpty) ...[
              Text(
                msj.titulo!,
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
            ],
            Text(
              msj.contenido,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '— Prof. ${msj.autorNombre}',
                style: const TextStyle(color: Colors.white54, fontSize: 11, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _burbujaMensajeEstandar(MensajeAula msj) {
    final esMio = msj.autorNombre == widget.perfilUsuario.nombreCompleto;
    return Align(
      alignment: esMio ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: esMio ? ColoresApp.azulPrimario : Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16).copyWith(
            bottomRight: esMio ? const Radius.circular(0) : const Radius.circular(16),
            bottomLeft: !esMio ? const Radius.circular(0) : const Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!esMio)
              Text(
                msj.autorNombre,
                style: const TextStyle(fontWeight: FontWeight.bold, color: ColoresApp.verdeExito, fontSize: 12),
              ),
            const SizedBox(height: 4),
            Text(
              msj.contenido,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                _formatearTiempoRelativo(msj.fecha),
                style: const TextStyle(color: Colors.white38, fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
