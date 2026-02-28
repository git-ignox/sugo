import 'package:flutter/material.dart';
import 'tema_app.dart';
import 'widgets/componentes_ui.dart';
import 'perfil_usuario.dart';

// SECCIÓN: DASHBOARD PRINCIPAL
class PantallaInicio extends StatelessWidget {
  final PerfilUsuario perfil;
  final VoidCallback alContinuar;
  final void Function(String curso) alSeleccionarCurso;
  
  const PantallaInicio({
    super.key,
    required this.perfil,
    required this.alContinuar,
    required this.alSeleccionarCurso,
  });

// INTERFAZ DE USUARIO
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColoresApp.fondo(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(TokensDiseno.espacioL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ESTADÍSTICAS
              _construirBarraEstadisticas(context),
              
              SizedBox(height: TokensDiseno.espacioXL),
              
              // ACCESO RÁPIDO
              _construirTarjetaContinuar(context),
              
              SizedBox(height: TokensDiseno.espacioXXL),
              
              // CURSOS DISPONIBLES
              Text(
                'Tus Cursos',
                style: TipografiaApp.tituloGrande(context),
              ),
              SizedBox(height: TokensDiseno.espacioL),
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
          etiqueta: '${perfil.nivelMaximoDesbloqueado}',
          color: ColoresApp.verdeExito,
        ),
      ],
    );
  }

  Widget _construirTarjetaContinuar(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(TokensDiseno.espacioXL),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [ColoresApp.verdeExito, const Color(0xFF46A302)],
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
          SizedBox(height: TokensDiseno.espacioM),
          Text(
            'Seguimos donde lo dejaste',
            style: TipografiaApp.tituloGrande(context).copyWith(
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: TokensDiseno.espacioS),
          Text(
            'Nivel ${perfil.nivelMaximoDesbloqueado}',
            style: TipografiaApp.cuerpoMedio(context).copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          SizedBox(height: TokensDiseno.espacioL),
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

  Widget _construirCuadriculaCursos(BuildContext context) {
    final cursos = [
      {'nombre': 'Suma', 'icono': Icons.add, 'color': ColoresApp.azulPrimario},
      {'nombre': 'Resta', 'icono': Icons.remove, 'color': ColoresApp.rojoSuave},
      {'nombre': 'Multiplicación', 'icono': Icons.close, 'color': ColoresApp.moradoAcento},
      {'nombre': 'División', 'icono': Icons.horizontal_rule, 'color': ColoresApp.amarilloAtencion},
    ];
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.9, 
        crossAxisSpacing: TokensDiseno.espacioM,
        mainAxisSpacing: TokensDiseno.espacioM,
      ),
      itemCount: cursos.length,
      itemBuilder: (context, indice) {
        final curso = cursos[indice];
        final nombreCurso = curso['nombre'] as String;
        final colorCurso = curso['color'] as Color;
        
        return GestureDetector(
          onTap: () => alSeleccionarCurso(nombreCurso),
          child: TarjetaSuave(
            relleno: EdgeInsets.all(TokensDiseno.espacioL),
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
                SizedBox(height: TokensDiseno.espacioM),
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
}

