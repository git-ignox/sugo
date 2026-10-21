import 'package:flutter/material.dart';
import '../../core/tema_app.dart';
import '../../widgets/componentes_ui.dart';
import '../../modelo/entidades/perfil_usuario.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../leccion/pantalla_examen.dart';
import '../leccion/pantalla_leccion.dart';
// SECCIÓN: DASHBOARD PRINCIPAL
class PantallaInicio extends StatelessWidget {
  final PerfilUsuario perfil;
  final VoidCallback alContinuar;
  final void Function(String curso) alSeleccionarCurso;
  final VoidCallback? onPerfilModificado;

  const PantallaInicio({
    super.key,
    required this.perfil,
    required this.alContinuar,
    required this.alSeleccionarCurso,
    this.onPerfilModificado,
  });

// INTERFAZ DE USUARIO
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColoresApp.fondo(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(TokensDiseno.espacioL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ESTADÍSTICAS
              _construirBarraEstadisticas(context),

              // Se eliminó la tarjeta global de examen de nivel

              const SizedBox(height: TokensDiseno.espacioXL),

              // ACCESO RÁPIDO
              _construirTarjetaContinuar(context),

              if (perfil.erroresHistorial.isNotEmpty) ...[
                const SizedBox(height: TokensDiseno.espacioXL),
                _construirTarjetaRepasoIA(context),
              ],

              const SizedBox(height: TokensDiseno.espacioXXL),

              // CURSOS DISPONIBLES
              Text(
                'Tus Cursos',
                style: TipografiaApp.tituloGrande(context),
              ),
              const SizedBox(height: TokensDiseno.espacioL),
              _construirCuadriculaCursos(context),
            ],
          ),
        ),
      ),
    );
  }

// COMPONENTES DE LA PANTALLA
  Widget _construirBarraEstadisticas(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        InsigniaPildora(
          icono: Icons.local_fire_department,
          etiqueta: '${perfil.racha}',
          color: Colors.orange,
        ),
        InsigniaPildora(
          icono: Icons.diamond,
          etiqueta: '${perfil.gemas}',
          color: ColoresApp.azulPrimario,
        ),
        InsigniaPildora(
          icono: Icons.show_chart,
          etiqueta: '${perfil.nivelesMaximosPorCurso['Suma'] ?? 1}',
          color: ColoresApp.verdeExito,
        ),
      ],
    );
  }

  // La tarjeta global _construirTarjetaExamenNivel fue eliminada

  Widget _construirTarjetaContinuar(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(TokensDiseno.espacioXL),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [ColoresApp.verdeExito, Color(0xFF46A302)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(TokensDiseno.radioL),
        boxShadow: SombrasApp.medio,
      ),
      child: Column(
        children: [
          const Icon(
            Icons.play_circle_filled,
            size: 64,
            color: Colors.white,
          ),
          const SizedBox(height: TokensDiseno.espacioM),
          Text(
            'Seguimos donde lo dejaste',
            style: TipografiaApp.tituloGrande(context).copyWith(
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: TokensDiseno.espacioS),
          Text(
            'Nivel ${perfil.nivelesMaximosPorCurso['Suma'] ?? 1}',
            style: TipografiaApp.cuerpoMedio(context).copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: TokensDiseno.espacioL),
          Boton3D(
            texto: '¡CONTINUAR!',
            alPresionar: alContinuar,
            colorFondo: Colors.white,
            colorSombra: Colors.white.withValues(alpha: 0.5),
            colorTexto: ColoresApp.verdeExito,
            icono: Icons.arrow_forward,
            ancho: double.infinity,
          ),
        ],
      ),
    );
  }

  Widget _construirTarjetaRepasoIA(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(TokensDiseno.espacioXL),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [ColoresApp.azulPrimario, Colors.blueAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(TokensDiseno.radioL),
            boxShadow: SombrasApp.medio,
          ),
          child: Column(
            children: [
              const Icon(
                Icons.psychology,
                size: 64,
                color: Colors.white,
              ),
              const SizedBox(height: TokensDiseno.espacioM),
              Text(
                'Lecciones de Repaso',
                style: TipografiaApp.tituloGrande(context).copyWith(
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: TokensDiseno.espacioS),
              Text(
                'Basado en tus errores recientes guiado por IA',
                style: TipografiaApp.cuerpoMedio(context).copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: TokensDiseno.espacioL),
              Boton3D(
                texto: 'REPASAR ERRORES',
                alPresionar: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PantallaLeccion(
                        numeroLeccion: 0,
                        modoOscuro: Theme.of(context).brightness == Brightness.dark,
                        modoRepaso: true, // Habilita el modo IA
                        cursoActual: 'Repaso Personalizado',
                      ),
                    ),
                  ).then((_) {
                    if (onPerfilModificado != null) onPerfilModificado!();
                  });
                },
                colorFondo: Colors.white,
                colorSombra: Colors.white.withValues(alpha: 0.5),
                colorTexto: ColoresApp.azulPrimario,
                icono: Icons.auto_awesome,
                ancho: double.infinity,
              ),
            ],
          ),
        ),
        const SizedBox(height: TokensDiseno.espacioL),
        _construirGraficaErrores(context),
      ],
    );
  }

  Widget _construirGraficaErrores(BuildContext context) {
    final errores = perfil.erroresHistorial;
    if (errores.isEmpty) return const SizedBox();

    // Agrupar por fecha ("yyyy-MM-dd")
    final Map<String, int> conteoPorFecha = {};
    final dateFormat = DateFormat('yyyy-MM-dd');

    for (var error in errores) {
      final String fecha = dateFormat.format(error.fecha);
      conteoPorFecha[fecha] = (conteoPorFecha[fecha] ?? 0) + 1;
    }

    final ordenadas = conteoPorFecha.keys.toList()..sort();
    final List<FlSpot> spots = [];
    int x = 0;

    // Solo mostrar los últimos 7 días con errores
    final int inicioSpot = ordenadas.length > 7 ? ordenadas.length - 7 : 0;
    
    double maxY = 0;

    for (int i = inicioSpot; i < ordenadas.length; i++) {
        final double y = conteoPorFecha[ordenadas[i]]!.toDouble();
        if (y > maxY) maxY = y;
        spots.add(FlSpot(x.toDouble(), y));
        x++;
    }

    return TarjetaSuave(
      relleno: const EdgeInsets.all(TokensDiseno.espacioL),
      hijo: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bar_chart, color: ColoresApp.textoSecundario(context)),
              const SizedBox(width: 8),
              Text('Tendencia de Errores', style: TipografiaApp.tituloGrande(context)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  bottomTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false), // Deshabilitado para no sobrecargar
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: maxY > 5 ? (maxY / 5) : 1,
                      getTitlesWidget: (value, meta) {
                        return Text(value.toInt().toString(), 
                          style: TextStyle(color: ColoresApp.textoSecundario(context), fontSize: 10));
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (spots.length - 1).toDouble() > 0 ? (spots.length - 1).toDouble() : 1.0,
                minY: 0,
                maxY: maxY + (maxY * 0.2), // Dar margen arriba
                lineBarsData: [
                  LineChartBarData(
                    spots: spots.isEmpty ? [const FlSpot(0,0)] : spots,
                    isCurved: true,
                    color: ColoresApp.rojoSuave,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: ColoresApp.rojoSuave.withValues(alpha: 0.2),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Historial de los últimos días.',
            style: TextStyle(fontSize: 12, color: ColoresApp.textoSecundario(context)),
          ),
        ],
      )
    );
  }

  Widget _construirCuadriculaCursos(BuildContext context) {
    final cursos = [
      {'nombre': 'Suma', 'icono': Icons.add, 'color': ColoresApp.azulPrimario},
      {'nombre': 'Resta', 'icono': Icons.remove, 'color': ColoresApp.rojoSuave},
      {
        'nombre': 'Multiplicación',
        'icono': Icons.close,
        'color': ColoresApp.moradoAcento
      },
      {
        'nombre': 'División',
        'icono': Icons.horizontal_rule,
        'color': ColoresApp.amarilloAtencion
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85, // Ajustado para evitar overflow en 'Multiplicación' y 'División'
        crossAxisSpacing: TokensDiseno.espacioM,
        mainAxisSpacing: TokensDiseno.espacioM,
      ),
      itemCount: cursos.length,
      itemBuilder: (context, indice) {
        final curso = cursos[indice];
        final nombreCurso = curso['nombre'] as String;
        final colorCurso = curso['color'] as Color;

        return GestureDetector(
          onTap: () {
            final examenHecho = perfil.examenesRealizadosPorCurso[nombreCurso] ?? false;
            // Fracciones doesn't have a placement test yet since it depends on division. We can decide to show it or not. For now, let's keep it for all.
            if (!examenHecho) {
              _mostrarDialogoExamen(context, nombreCurso);
            } else {
              alSeleccionarCurso(nombreCurso);
            }
          },
          child: TarjetaSuave(
            relleno: const EdgeInsets.all(TokensDiseno.espacioL),
            hijo: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: colorCurso.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(TokensDiseno.radioM),
                  ),
                  child: Icon(
                    curso['icono'] as IconData,
                    size: 32,
                    color: colorCurso,
                  ),
                ),
                const SizedBox(height: TokensDiseno.espacioM),
                Text(
                  nombreCurso,
                  style: TipografiaApp.etiquetaGrande(context),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _mostrarDialogoExamen(BuildContext context, String nombreCurso) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ColoresApp.tarjeta(context),
        title: Text(
          "Examen de Nivel - $nombreCurso",
          style: TextStyle(
            color: ColoresApp.texto(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          "¿Deseas realizar una evaluación rápida para descubrir tu nivel en $nombreCurso y saltar lecciones, o prefieres empezar desde cero?",
          style: TextStyle(color: ColoresApp.textoSecundario(context)),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              alSeleccionarCurso(nombreCurso);
            },
            child: Text("DESDE CERO", style: TextStyle(color: ColoresApp.textoSecundario(context))),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final completado = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PantallaExamenNivel(
                    curso: nombreCurso,
                    modoOscuro: Theme.of(context).brightness == Brightness.dark,
                  ),
                ),
              );
              if (completado == true && onPerfilModificado != null) {
                onPerfilModificado!();
                alSeleccionarCurso(nombreCurso);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ColoresApp.moradoAcento,
              foregroundColor: Colors.white,
            ),
            child: const Text("TOMAR EXAMEN"),
          ),
        ],
      ),
    );
  }
}


