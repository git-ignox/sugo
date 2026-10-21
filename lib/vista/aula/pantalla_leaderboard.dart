import 'package:flutter/material.dart';
import '../../modelo/entidades/entrada_leaderboard.dart';
import '../../servicios/leaderboard_service.dart';
import '../../servicios/servicio_auth.dart';
import '../../core/tema_app.dart';

/// Pantalla de leaderboard en tiempo real para un aula.
/// Usa un StreamBuilder sobre RTDB → actualización instantánea sin recargar.
class PantallaLeaderboard extends StatefulWidget {
  final String aulaId;
  final String nombreAula;

  const PantallaLeaderboard({
    super.key,
    required this.aulaId,
    required this.nombreAula,
  });

  @override
  State<PantallaLeaderboard> createState() => _PantallaLeaderboardState();
}

class _PantallaLeaderboardState extends State<PantallaLeaderboard> {
  final String? _miUid = servicioAuth.usuarioActual?.uid;

  // Colores para el podio
  static const _colorOro = Color(0xFFFFD700);
  static const _colorPlata = Color(0xFFC0C0C0);
  static const _colorBronce = Color(0xFFCD7F32);

  Color _colorPosicion(int posicion) {
    if (posicion == 0) return _colorOro;
    if (posicion == 1) return _colorPlata;
    if (posicion == 2) return _colorBronce;
    return Colors.grey.shade300;
  }

  String _emojiBadge(int pos) {
    if (pos == 0) return '🥇';
    if (pos == 1) return '🥈';
    if (pos == 2) return '🥉';
    return '${pos + 1}';
  }

  @override
  void dispose() {
    // Marcar como inactivo al salir
    leaderboardService.marcarActivo(widget.aulaId, false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorFondo = ColoresApp.fondo(context);
    final colorTexto = ColoresApp.texto(context);
    final colorSecundario = ColoresApp.textoSecundario(context);

    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: colorTexto),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Leaderboard',
              style: TextStyle(
                fontFamily: TipografiaApp.fuentePrincipal,
                fontWeight: FontWeight.bold,
                color: colorTexto,
                fontSize: 20,
              ),
            ),
            Text(
              widget.nombreAula,
              style: TextStyle(
                fontSize: 13,
                color: colorSecundario,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF58CC02),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'En vivo',
                  style: TextStyle(
                    color: colorSecundario,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<EntradaLeaderboard>>(
        stream: leaderboardService.streamLeaderboard(widget.aulaId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final entradas = snapshot.data ?? [];

          if (entradas.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.leaderboard_outlined,
                      size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'Aún no hay puntajes.',
                    style: TextStyle(color: colorSecundario, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '¡Resuelve ejercicios para aparecer aquí!',
                    style: TextStyle(color: colorSecundario, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          // Encontrar mi posición
          final miPosicion = entradas.indexWhere((e) => e.uid == _miUid);

          return Column(
            children: [
              // Banner de tu posición (si estás en la lista)
              if (miPosicion >= 0)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        ColoresApp.azulPrimario.withAlpha(200),
                        ColoresApp.moradoAcento.withAlpha(200),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Text(
                        _emojiBadge(miPosicion),
                        style: const TextStyle(fontSize: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          miPosicion == 0
                              ? '¡Vas primero! 🔥'
                              : 'Tu posición: #${miPosicion + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Text(
                        '${entradas[miPosicion].puntos} pts',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),

              // Lista de entradas
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  itemCount: entradas.length,
                  itemBuilder: (context, index) {
                    final entrada = entradas[index];
                    final esMio = entrada.uid == _miUid;
                    final colorPos = _colorPosicion(index);

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOut,
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: esMio
                            ? ColoresApp.azulPrimario.withAlpha(25)
                            : ColoresApp.tarjeta(context),
                        borderRadius: BorderRadius.circular(16),
                        border: esMio
                            ? Border.all(
                                color: ColoresApp.azulPrimario, width: 2)
                            : null,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(8),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colorPos.withAlpha(60),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: index < 3
                                ? Text(
                                    _emojiBadge(index),
                                    style: const TextStyle(fontSize: 20),
                                  )
                                : Text(
                                    '${index + 1}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: colorTexto,
                                      fontSize: 16,
                                    ),
                                  ),
                          ),
                        ),
                        title: Row(
                          children: [
                            Text(
                              entrada.nombre,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: colorTexto,
                                fontSize: 16,
                              ),
                            ),
                            if (esMio) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: ColoresApp.azulPrimario,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Tú',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ],
                        ),
                        subtitle: entrada.activo
                            ? Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF58CC02),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'En sesión',
                                    style: TextStyle(
                                      color: colorSecundario,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              )
                            : null,
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${entrada.puntos}',
                              style: TextStyle(
                                fontFamily: TipografiaApp.fuentePrincipal,
                                fontWeight: FontWeight.bold,
                                color: index == 0
                                    ? _colorOro
                                    : colorTexto,
                                fontSize: 22,
                              ),
                            ),
                            Text(
                              'puntos',
                              style: TextStyle(
                                  color: colorSecundario, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
