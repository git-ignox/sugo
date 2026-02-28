import 'package:flutter/material.dart';
import '../tema_app.dart';
import '../widgets/boton_isometrico.dart';
import '../widgets/componentes_ui.dart';
import '../juego/escalada/escalada_juego.dart';

// SECCIÓN: MENÚ DE ARCADE (SOLO ESCALADA)
class PantallaJuego extends StatelessWidget {
  const PantallaJuego({super.key});

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: ColoresApp.fondo(context),
      body: Stack(
        children: [
          // FONDO DECORATIVO CON DEGRADADO
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    ColoresApp.azulPrimario.withValues(alpha: 0.1),
                    ColoresApp.fondo(context),
                  ],
                ),
              ),
            ),
          ),

          // CONTENIDO PRINCIPAL
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: TokensDiseno.espacioXL),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // ILUSTRACIÓN O ICONO GRANDE
                    Hero(
                      tag: 'juego_escalada_icon',
                      child: Container(
                        padding: const EdgeInsets.all(TokensDiseno.espacioXL),
                        decoration: BoxDecoration(
                          color: ColoresApp.amarilloAtencion.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: ColoresApp.amarilloAtencion.withValues(alpha: 0.2),
                              blurRadius: 40,
                              spreadRadius: 10,
                            )
                          ],
                        ),
                        child: const Icon(
                          Icons.terrain_rounded,
                          size: 100,
                          color: ColoresApp.amarilloAtencion,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: TokensDiseno.espacioXXL),

                    // TÍTULO DEL JUEGO
                    Text(
                      'ESCALADA\nMATEMÁTICA',
                      textAlign: TextAlign.center,
                      style: TipografiaApp.tituloGrande(context).copyWith(
                        fontSize: 36,
                        height: 1.1,
                        letterSpacing: -1,
                        color: esOscuro ? Colors.white : ColoresApp.textoPrincipalClaro,
                      ),
                    ),
                    
                    const SizedBox(height: TokensDiseno.espacioM),

                    // DESCRIPCIÓN CORTA
                    Text(
                      '¡Pon a prueba tu agilidad mental\nmientras conquistas la cima!',
                      textAlign: TextAlign.center,
                      style: TipografiaApp.cuerpoMedio(context).copyWith(
                        color: esOscuro ? Colors.white70 : Colors.black54,
                      ),
                    ),

                    const SizedBox(height: TokensDiseno.espacioXXL),

                    // BOTÓN DE PLAY (3D)
                    Boton3D(
                      texto: 'JUGAR AHORA',
                      icono: Icons.play_arrow_rounded,
                      colorFondo: ColoresApp.azulPrimario,
                      ancho: 240,
                      alto: 64,
                      alPresionar: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const EscaladaJuego()),
                        );
                      },
                    ),

                    const SizedBox(height: TokensDiseno.espacioXL),
                    
                    // ESTADÍSTICA RÁPIDA (Opcional)
                    const _InsigniaMejorPuntuacion(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// COMPONENTE: INSIGNIA DE MEJOR PUNTUACIÓN
class _InsigniaMejorPuntuacion extends StatelessWidget {
  const _InsigniaMejorPuntuacion();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(TokensDiseno.radioPildora),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.emoji_events_outlined, size: 18, color: ColoresApp.amarilloAtencion),
          const SizedBox(width: 8),
          Text(
            'MEJOR MARCA: 1,240m',
            style: TipografiaApp.etiquetaPequena(context).copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
