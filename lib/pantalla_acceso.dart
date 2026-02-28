import 'package:flutter/material.dart';
import 'perfil_usuario.dart';
import 'tema_app.dart';
import 'widgets/componentes_ui.dart';

class PantallaAcceso extends StatefulWidget {
  const PantallaAcceso({super.key});

  @override
  State<PantallaAcceso> createState() => _EstadoPantallaAcceso();
}

class _EstadoPantallaAcceso extends State<PantallaAcceso> {
// PROPIEDADES Y ESTADO
  final _controladorContrasenha = TextEditingController();
  final _claveFormulario = GlobalKey<FormState>();
  bool _cargando = false;
  bool _ocultarContrasenha = true;
  String? _mensajeError;

// CICLO DE VIDA
  void dispose() {
    _controladorContrasenha.dispose();
    super.dispose();
  }

// LÓGICA DE ACCESO
  Future<void> _manejarInicioSesion() async {
    if (!_claveFormulario.currentState!.validate()) return;

    setState(() {
      _cargando = true;
      _mensajeError = null;
    });

    final contrasenha = _controladorContrasenha.text;
    final esValido = await ServicioPerfilUsuario.verificarContrasenha(contrasenha);

    if (!mounted) return;

    if (esValido) {
      await ServicioPerfilUsuario.establecerLogueado(true);
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/main');
    } else {
      setState(() {
        _mensajeError = 'Contraseña incorrecta';
        _cargando = false;
      });
    }
  }

  Future<void> _manejarOlvidoContrasenha() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('¿Olvidaste tu contraseña?'),
        content: const Text(
          'Esto eliminará todos tus datos y tendrás que crear un nuevo perfil. ¿Estás seguro?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCELAR'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ELIMINAR TODO', style: TextStyle(color: ColoresApp.rojoSuave)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await ServicioPerfilUsuario.borrarTodo();
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/setup');
    }
  }

// INTERFAZ DE USUARIO
  @override
  Widget build(BuildContext context) {
    final tamano = MediaQuery.of(context).size;
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _claveFormulario,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // LOGO E ICONO
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: ColoresApp.azulPrimario, // Usando azulPrimario como accionPrincipal
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: ColoresApp.azulPrimario.withOpacity(0.5),
                          offset: const Offset(0, 5),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.lock_open,
                      size: 64,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // TÍTULO Y MENSAJE
                  Text(
                    '¡Hola de nuevo!',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontFamily: TipografiaApp.fuentePrincipal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ingresa tu contraseña para jugar',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: esOscuro ? ColoresApp.textoClaro : ColoresApp.textoMedio,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // CAMPO DE CONTRASEÑA
                  Container(
                    constraints: BoxConstraints(maxWidth: tamano.width > 600 ? 400 : double.infinity),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _controladorContrasenha,
                          obscureText: _ocultarContrasenha,
                          style: TextStyle(
                            fontFamily: TipografiaApp.fuentePrincipal,
                            color: esOscuro ? Colors.white : Colors.black,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Contraseña',
                            labelStyle: TextStyle(
                              color: esOscuro ? ColoresApp.textoClaro : ColoresApp.textoMedio,
                            ),
                            prefixIcon: Icon(Icons.lock, color: esOscuro ? Colors.white54 : Colors.grey),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _ocultarContrasenha ? Icons.visibility_off : Icons.visibility,
                                color: esOscuro ? Colors.white54 : Colors.grey,
                              ),
                              onPressed: () {
                                setState(() {
                                  _ocultarContrasenha = !_ocultarContrasenha;
                                });
                              },
                            ),
                            filled: true,
                            fillColor: esOscuro ? const Color(0xFF2C2D35) : Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: esOscuro ? Colors.white10 : Colors.black12,
                                width: 2,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(color: ColoresApp.azulPrimario, width: 2),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(color: ColoresApp.rojoSuave, width: 2),
                            ),
                          ),
                          validator: (valor) {
                            if (valor == null || valor.isEmpty) {
                              return 'Necesitas tu contraseña';
                            }
                            return null;
                          },
                          onFieldSubmitted: (_) => _manejarInicioSesion(),
                        ),
                        
                        // MENSAJES DE ERROR
                        if (_mensajeError != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: ColoresApp.rojoSuave.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: ColoresApp.rojoSuave, width: 2),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.close_rounded, color: ColoresApp.rojoSuave, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  _mensajeError!,
                                  style: const TextStyle(
                                    color: ColoresApp.rojoSuave, 
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        
                        const SizedBox(height: 24),

                        // BOTÓN DE ENTRADA
                        if (_cargando)
                          const CircularProgressIndicator()
                        else
                          Boton3D(
                            texto: 'ENTRAR',
                            alPresionar: _manejarInicioSesion,
                            colorFondo: ColoresApp.azulPrimario,
                            colorSombra: ColoresApp.azulPrimario.withOpacity(0.6), // Assuming shadow is derived or fix explicitly
                            icono: Icons.arrow_forward_rounded,
                            ancho: double.infinity,
                          ),
                        
                        const SizedBox(height: 24),

                        // RECUPERACIÓN DE CUENTA
                        TextButton(
                          onPressed: _manejarOlvidoContrasenha,
                          child: Text(
                            '¿Olvidaste tu contraseña?',
                            style: TextStyle(
                              color: esOscuro ? ColoresApp.textoClaro : ColoresApp.textoMedio,
                              fontSize: 16,
                              fontFamily: TipografiaApp.fuentePrincipal,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

