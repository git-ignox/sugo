import 'package:flutter/material.dart';
import '../../modelo/entidades/ejercicio.dart';
import '../../core/tema_app.dart';

class FormularioEjercicio extends StatefulWidget {
  final Ejercicio ejercicioInicial;
  final ValueChanged<Ejercicio> onGuardar;
  final VoidCallback onCancelar;

  const FormularioEjercicio({
    super.key,
    required this.ejercicioInicial,
    required this.onGuardar,
    required this.onCancelar,
  });

  @override
  State<FormularioEjercicio> createState() => _FormularioEjercicioState();
}

class _FormularioEjercicioState extends State<FormularioEjercicio> {
  late TipoEjercicio _tipoActual;
  
  // Aritmética
  late TextEditingController _ctrlA;
  late TextEditingController _ctrlB;
  late TextEditingController _ctrlResultado;
  String _operacion = '+';

  // Razonamiento
  late TextEditingController _ctrlEnunciado;
  late TextEditingController _ctrlRespuestaTexto;

  // Comunes
  late TextEditingController _ctrlTiempo;

  String? _errorMensaje;

  @override
  void initState() {
    super.initState();
    _tipoActual = widget.ejercicioInicial.tipo;
    
    _ctrlA = TextEditingController(text: widget.ejercicioInicial.a.toString());
    _ctrlB = TextEditingController(text: widget.ejercicioInicial.b.toString());
    _ctrlResultado = TextEditingController(text: widget.ejercicioInicial.resultado.toString());
    _operacion = widget.ejercicioInicial.operacion.isNotEmpty ? widget.ejercicioInicial.operacion : '+';

    _ctrlEnunciado = TextEditingController(text: widget.ejercicioInicial.enunciado ?? '');
    _ctrlRespuestaTexto = TextEditingController(text: widget.ejercicioInicial.respuestaTexto ?? '');
    
    _ctrlTiempo = TextEditingController(text: widget.ejercicioInicial.tiempoLimiteSegundos.toString());
  }

  @override
  void dispose() {
    _ctrlA.dispose();
    _ctrlB.dispose();
    _ctrlResultado.dispose();
    _ctrlEnunciado.dispose();
    _ctrlRespuestaTexto.dispose();
    _ctrlTiempo.dispose();
    super.dispose();
  }

  void _intentarGuardar() {
    // Parseo de valores comunes
    final int tiempo = int.tryParse(_ctrlTiempo.text) ?? 0;

    // Construcción del objeto en su estado actual (antes de limpiar)
    Ejercicio borrador = Ejercicio(
      id: widget.ejercicioInicial.id,
      a: int.tryParse(_ctrlA.text) ?? 0,
      b: int.tryParse(_ctrlB.text) ?? 0,
      resultado: int.tryParse(_ctrlResultado.text) ?? 0,
      operacion: _operacion,
      tipo: _tipoActual,
      enunciado: _ctrlEnunciado.text,
      respuestaTexto: _ctrlRespuestaTexto.text,
      tiempoLimiteSegundos: tiempo,
    );

    if (borrador.esValido()) {
      setState(() => _errorMensaje = null);
      // Limpiar los campos que no pertenecen a este tipo antes de guardar
      widget.onGuardar(borrador.limpiarSegunTipo());
    } else {
      setState(() {
        if (_tipoActual == TipoEjercicio.razonamientoMatematico || _tipoActual == TipoEjercicio.respuestaAbierta) {
          _errorMensaje = 'El enunciado y la respuesta no pueden estar vacíos.';
        } else {
          _errorMensaje = 'Revisa que los operandos y la operación sean válidos.';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final esRazonamiento = _tipoActual == TipoEjercicio.razonamientoMatematico || 
                           _tipoActual == TipoEjercicio.respuestaAbierta;

    return Container(
      decoration: BoxDecoration(
        color: ColoresApp.fondoOscuro,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColoresApp.azulPrimario.withValues(alpha: 0.5), width: 2),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Editar Ejercicio', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white54),
                onPressed: widget.onCancelar,
              )
            ],
          ),
          const SizedBox(height: 16),
          
          // Selector de Tipo
          DropdownButtonFormField<TipoEjercicio>(
            initialValue: _tipoActual,
            dropdownColor: ColoresApp.fondoOscuro,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Tipo de Ejercicio',
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
            ),
            items: TipoEjercicio.values.map((t) => DropdownMenuItem(
              value: t,
              child: Text(t.name),
            )).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _tipoActual = val);
            },
          ),
          const SizedBox(height: 24),

          // Renderizado Condicional del Formulario
          if (esRazonamiento) ...[
            _buildSeccionRazonamiento(),
          ] else ...[
            _buildSeccionAritmetica(),
          ],

          const SizedBox(height: 24),
          
          // Configuraciones Comunes
          TextField(
            controller: _ctrlTiempo,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Tiempo Límite (segundos, 0 = infinito)',
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
            ),
          ),

          if (_errorMensaje != null) ...[
            const SizedBox(height: 16),
            Text(_errorMensaje!, style: const TextStyle(color: ColoresApp.rojoSuave)),
          ],

          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ColoresApp.verdeExito,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            onPressed: _intentarGuardar,
            child: const Text('GUARDAR EJERCICIO', style: TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget _buildSeccionAritmetica() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _ctrlA,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(labelText: 'A', labelStyle: TextStyle(color: Colors.white70)),
          ),
        ),
        const SizedBox(width: 8),
        DropdownButton<String>(
          value: _operacion,
          dropdownColor: ColoresApp.fondoOscuro,
          style: const TextStyle(color: Colors.white, fontSize: 20),
          items: ['+', '-', '*', '/'].map((op) => DropdownMenuItem(value: op, child: Text(op))).toList(),
          onChanged: (val) {
            if (val != null) setState(() => _operacion = val);
          },
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: _ctrlB,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(labelText: 'B', labelStyle: TextStyle(color: Colors.white70)),
          ),
        ),
        const SizedBox(width: 8),
        const Text('=', style: TextStyle(color: Colors.white, fontSize: 20)),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: _ctrlResultado,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(labelText: 'Resultado', labelStyle: TextStyle(color: Colors.white70)),
          ),
        ),
      ],
    );
  }

  Widget _buildSeccionRazonamiento() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _ctrlEnunciado,
          maxLines: 3,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'Enunciado del Problema',
            labelStyle: TextStyle(color: Colors.white70),
            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _ctrlRespuestaTexto,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'Respuesta Esperada (Texto exacto)',
            labelStyle: TextStyle(color: Colors.white70),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
          ),
        ),
      ],
    );
  }
}
