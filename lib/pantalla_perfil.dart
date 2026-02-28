import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'perfil_usuario.dart';
import 'configuracion_perfil.dart';
import 'tema_app.dart';
import 'widgets/componentes_ui.dart';

class PantallaPerfil extends StatefulWidget {
  final PerfilUsuario perfilUsuario;
  final Function() alCerrarSesion;
  final Function() alActualizarPerfil;

  const PantallaPerfil({
    super.key,
    required this.perfilUsuario,
    required this.alCerrarSesion,
    required this.alActualizarPerfil,
  });

  @override
  State<PantallaPerfil> createState() => _EstadoPantallaPerfil();
}

class _EstadoPantallaPerfil extends State<PantallaPerfil> {
// PROPIEDADES Y ESTADO
  late PerfilUsuario _perfil;

// CICLO DE VIDA
  void initState() {
    super.initState();
    _perfil = widget.perfilUsuario;
  }

// LÓGICA DE PERFIL
  Future<void> _manejarEdicion() async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConfiguracionPerfil(
          perfilExistente: _perfil,
          esEdicion: true,
        ),
      ),
    );

    if (resultado == true) {
      // Recargar perfil
      final actualizado = await ServicioPerfilUsuario.cargarPerfil();
      if (actualizado != null) {
        setState(() {
          _perfil = actualizado;
        });
        widget.alActualizarPerfil();
      }
    }
  }

// INTERFAZ DE USUARIO
  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    
    final String imagenAvatar = PerfilUsuario.imagenesAvatar[_perfil.idAvatar % PerfilUsuario.imagenesAvatar.length];

    return ClipRRect(
      borderRadius: BorderRadius.circular(32), // Redondeo de alta varianza
      child: Scaffold(
        // Fondo manejado por Tema
        appBar: AppBar(
          title: Text("Mi Perfil", style: Theme.of(context).textTheme.titleLarge),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: ColoresApp.rojoSuave),
              onPressed: widget.alCerrarSesion,
              tooltip: "Cerrar Sesión",
            )
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: [
              // AVATAR DEL USUARIO
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white, // Fondo neutro para imagen
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      imagenAvatar,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.person, size: 60, color: Colors.grey);
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // NOMBRE Y TÍTULO
              Text(
                _perfil.nombreCompleto,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontFamily: TipografiaApp.fuentePrincipal,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                "Estudiante de ${_perfil.gradoEscolar}° Grado",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: esOscuro ? ColoresApp.textoClaro : ColoresApp.textoMedio,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // ESTADÍSTICAS BÁSICAS
              TarjetaSuave(
                hijo: Column(
                  children: [
                     _construirFilaEstadistica(Icons.cake, "Edad", "${_perfil.edad} años", context),
                     Padding(
                       padding: const EdgeInsets.symmetric(vertical: 12),
                       child: Divider(height: 1, color: esOscuro ? Colors.white10 : Colors.black12),
                     ),
                     _construirFilaEstadistica(Icons.school, "Curso", "${_perfil.gradoEscolar}° Grado", context),
                     Padding(
                       padding: const EdgeInsets.symmetric(vertical: 12),
                       child: Divider(height: 1, color: esOscuro ? Colors.white10 : Colors.black12),
                     ),
                     _construirFilaEstadistica(Icons.star, "Nivel Actual", "Nivel ${_perfil.nivelMaximoDesbloqueado}", context, colorValor: ColoresApp.verdeExito),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),

              // HISTORIAL DE ACTIVIDAD
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Actividad Reciente",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontFamily: TipografiaApp.fuentePrincipal,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _construirCalendarioSemanal(context),
              
              const SizedBox(height: 40),
              
              // ACCIONES DEL PERFIL
              Boton3D(
                texto: "EDITAR PERFIL",
                alPresionar: _manejarEdicion,
                colorFondo: ColoresApp.azulPrimario,
                colorSombra: ColoresApp.azulPrimario.withValues(alpha: 0.6), 
                icono: Icons.edit,
              ),
            ],
          ),
        ),
      ),
    );
  }

// COMPONENTES DE LA PANTALLA
  Widget _construirCalendarioSemanal(BuildContext context) {
    // Últimos 7 días
    final hoy = DateTime.now();
    final dias = List.generate(7, (i) => hoy.subtract(Duration(days: 6 - i)));
    final letrasDias = ['L', 'M', 'M', 'J', 'V', 'S', 'D']; // Lunes=1..Domingo=7
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: dias.map((fecha) {
        // Buscar sesión en este día
        final sesionesDia = _perfil.historialSesiones.where((s) => 
           s.fecha.year == fecha.year && 
           s.fecha.month == fecha.month && 
           s.fecha.day == fecha.day
        ).toList();
        
        bool diaJugado = sesionesDia.isNotEmpty;
        double promedio = 0;
        if (diaJugado) {
          promedio = sesionesDia.map((s) => s.calificacion).reduce((a, b) => a + b) / sesionesDia.length;
        }

        // Determinar color
        Color colorDia = Colors.grey.withOpacity(0.2);
        if (diaJugado) {
          if (promedio >= 8) colorDia = ColoresApp.verdeExito;
          else if (promedio >= 5) colorDia = ColoresApp.amarilloAtencion;
          else colorDia = ColoresApp.rojoSuave;
        }

        return Column(
          children: [
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: colorDia,
                shape: BoxShape.circle,
                border: diaJugado ? Border.all(color: Colors.white, width: 2) : null,
              ),
              child: Center(
                child: Text(
                  letrasDias[fecha.weekday - 1], // weekday 1=Mon .. 7=Sun
                  style: TextStyle(
                     color: diaJugado ? Colors.white : Colors.grey,
                     fontWeight: FontWeight.bold,
                     fontSize: 12
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
               "${fecha.day}", 
               style: const TextStyle(fontSize: 10, color: Colors.grey)
            )
          ],
        );
      }).toList(),
    );
  }

  Widget _construirFilaEstadistica(IconData icono, String etiqueta, String valor, BuildContext context, {Color? colorValor}) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = esOscuro ? Colors.white : const Color(0xFF4A444C);
    
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: (colorValor ?? colorTexto).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icono, color: colorValor ?? colorTexto, size: 24),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              etiqueta,
              style: TextStyle(
                fontSize: 14,
                color: esOscuro ? ColoresApp.textoClaro : ColoresApp.textoMedio,
                fontFamily: TipografiaApp.fuentePrincipal,
              ),
            ),
            Text(
              valor,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorValor ?? colorTexto,
                fontFamily: TipografiaApp.fuentePrincipal,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

