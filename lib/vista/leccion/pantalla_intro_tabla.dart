import 'package:flutter/material.dart';
import '../../core/tema_app.dart';
import '../../widgets/componentes_ui.dart';

/// Muestra la tabla de multiplicar completa antes de comenzar cada módulo.
/// Se navega a esta pantalla al iniciar la lección 1 de cada módulo.
class PantallaIntroTabla extends StatelessWidget {
  final int numeroTabla; // 1-10
  final VoidCallback alContinuar;

  const PantallaIntroTabla({
    super.key,
    required this.numeroTabla,
    required this.alContinuar,
  });

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    final colorFondo = ColoresApp.fondo(context);
    final colorTexto = ColoresApp.texto(context);
    final colorTarjeta = ColoresApp.tarjeta(context);

    // Generar filas de la tabla
    final filas = List.generate(10, (i) {
      final factor = i + 1;
      final resultado = numeroTabla * factor;
      return '$numeroTabla × $factor = $resultado';
    });

    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: colorTexto),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Tabla del $numeroTabla',
          style: TextStyle(
            color: colorTexto,
            fontWeight: FontWeight.bold,
            fontFamily: TipografiaApp.fuentePrincipal,
          ),
        ),
      ),
      body: Column(
        children: [
          // ── ENCABEZADO ─────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  ColoresApp.azulPrimario,
                  ColoresApp.azulPrimario.withValues(alpha: 0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                Text(
                  '×',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: Colors.white.withValues(alpha: 0.3),
                    fontFamily: TipografiaApp.fuentePrincipal,
                  ),
                ),
                Text(
                  'Tabla del $numeroTabla',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFamily: TipografiaApp.fuentePrincipal ?? 'sans-serif',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Estúdiala antes de empezar',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),

          // ── LISTA DE LA TABLA ──────────────────────────────
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              itemCount: filas.length,
              itemBuilder: (context, index) {
                final factor = index + 1;
                final resultado = numeroTabla * factor;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color: colorTarjeta,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: index % 2 == 0
                          ? ColoresApp.azulPrimario.withValues(alpha: 0.3)
                          : Colors.transparent,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Expresión
                      Text(
                        '$numeroTabla × $factor',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: colorTexto,
                          fontFamily: TipografiaApp.fuentePrincipal,
                        ),
                      ),
                      // "=" + resultado
                      Row(
                        children: [
                          Text(
                            '=',
                            style: TextStyle(
                              fontSize: 22,
                              color: ColoresApp.textoSecundario(context),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 4),
                            decoration: BoxDecoration(
                              color: ColoresApp.azulPrimario
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$resultado',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: ColoresApp.azulPrimario,
                                fontFamily: TipografiaApp.fuentePrincipal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // ── BOTÓN EMPEZAR ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(24),
            child: Boton3D(
              texto: '¡EMPEZAR!',
              icono: Icons.play_arrow_rounded,
              colorFondo: ColoresApp.verdeExito,
              alto: 60,
              alPresionar: alContinuar,
            ),
          ),
        ],
      ),
    );
  }
}

