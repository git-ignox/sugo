import 'package:flutter/material.dart';
import '../core/tema_app.dart';

// LIBRERÍA DE COMPONENTES UI MODERNOS

// COMPONENTE: INSIGNIA TIPO PÍLDORA
class InsigniaPildora extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final Color? color;
  final Color? colorFondo;

  const InsigniaPildora({
    super.key,
    required this.icono,
    required this.etiqueta,
    this.color,
    this.colorFondo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: TokensDiseno.espacioM,
        vertical: TokensDiseno.espacioS,
      ),
      decoration: BoxDecoration(
        color: colorFondo ?? ColoresApp.tarjeta(context),
        borderRadius: BorderRadius.circular(TokensDiseno.radioPildora),
        boxShadow: SombrasApp.suave,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icono,
            size: 20,
            color: color ?? ColoresApp.texto(context),
          ),
          const SizedBox(width: TokensDiseno.espacioS),
          Text(
            etiqueta,
            style: TipografiaApp.etiquetaGrande(context).copyWith(
              color: color ?? ColoresApp.texto(context),
            ),
          ),
        ],
      ),
    );
  }
}

// COMPONENTE: TARJETA SUAVE
class TarjetaSuave extends StatelessWidget {
  final Widget hijo;
  final EdgeInsets? relleno;
  final Color? color;
  final double? radioBorde;

  const TarjetaSuave({
    super.key,
    required this.hijo,
    this.relleno,
    this.color,
    this.radioBorde,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: relleno ?? const EdgeInsets.all(TokensDiseno.espacioL),
      decoration: BoxDecoration(
        color: color ?? ColoresApp.tarjeta(context),
        borderRadius: BorderRadius.circular(radioBorde ?? TokensDiseno.radioL),
        border: Border.all(
          color: ColoresApp.borde(context),
          width: 2,
        ),
        boxShadow: SombrasApp.suave,
      ),
      child: hijo,
    );
  }
}

// COMPONENTE: BARRA DE PROGRESO ANIMADA
class BarraProgresoAnimada extends StatelessWidget {
  final double progreso; // 0.0 a 1.0
  final Color? color;
  final double alto;

  const BarraProgresoAnimada({
    super.key,
    required this.progreso,
    this.color,
    this.alto = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: alto,
      decoration: BoxDecoration(
        color: ColoresApp.borde(context),
        borderRadius: BorderRadius.circular(TokensDiseno.radioPildora),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progreso.clamp(0.0, 1.0),
        child: AnimatedContainer(
          duration: TokensDiseno.animSuave,
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: color ?? ColoresApp.verdeExito,
            borderRadius: BorderRadius.circular(TokensDiseno.radioPildora),
          ),
        ),
      ),
    );
  }
}

// COMPONENTE: BOTÓN 3D CON SOMBRA
class Boton3D extends StatefulWidget {
  final String texto;
  final VoidCallback? alPresionar;
  final Color colorFondo;
  final Color? colorSombra;
  final Color colorTexto;
  final double? ancho;
  final double alto;
  final IconData? icono;
  final bool habilitado;

  const Boton3D({
    super.key,
    required this.texto,
    this.alPresionar,
    this.colorFondo = ColoresApp.verdeExito,
    this.colorSombra,
    this.colorTexto = Colors.white,
    this.ancho,
    this.alto = 56,
    this.icono,
    this.habilitado = true,
  });

  @override
  State<Boton3D> createState() => _EstadoBoton3D();
}

class _EstadoBoton3D extends State<Boton3D> {
  bool _presionado = false;

  @override
  Widget build(BuildContext context) {
    final colorSombra =
        widget.colorSombra ?? widget.colorFondo.withValues(alpha: 0.6);

    return GestureDetector(
      onTapDown:
          widget.habilitado ? (_) => setState(() => _presionado = true) : null,
      onTapUp: widget.habilitado
          ? (_) {
              setState(() => _presionado = false);
              widget.alPresionar?.call();
            }
          : null,
      onTapCancel: () => setState(() => _presionado = false),
      child: AnimatedContainer(
        duration: TokensDiseno.animRapida,
        width: widget.ancho,
        height: widget.alto,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(TokensDiseno.radioM),
          color: colorSombra,
        ),
        child: AnimatedContainer(
          duration: TokensDiseno.animRapida,
          margin: EdgeInsets.only(
            top: _presionado ? 4 : 0,
            bottom: _presionado ? 0 : 4,
          ),
          decoration: BoxDecoration(
            color: widget.habilitado ? widget.colorFondo : ColoresApp.bloqueado,
            borderRadius: BorderRadius.circular(TokensDiseno.radioM),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icono != null) ...[
                Icon(widget.icono, color: widget.colorTexto, size: 24),
                const SizedBox(width: TokensDiseno.espacioS),
              ],
              Text(
                widget.texto.toUpperCase(),
                style: TextStyle(
                  color: widget.colorTexto,
                  fontSize: 16,
                  fontWeight: TipografiaApp.pesoTitulo,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
