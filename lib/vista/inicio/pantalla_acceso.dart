import 'dart:ui';
import 'package:flutter/material.dart';
import '../../controlador/controlador_perfil.dart';
import '../../modelo/entidades/perfil_usuario.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/tema_app.dart';
import '../../widgets/componentes_ui.dart';
import '../../widgets/fondo_animado.dart';
import '../../servicios/servicio_auth.dart';

class PantallaAcceso extends StatefulWidget {
  final bool esRegistroInicial;

  const PantallaAcceso({super.key, this.esRegistroInicial = false});

  @override
  State<PantallaAcceso> createState() => _EstadoPantallaAcceso();
}

class _EstadoPantallaAcceso extends State<PantallaAcceso> {
  final _controladorNombre = TextEditingController();
  final _controladorEmail = TextEditingController();
  final _controladorContrasenha = TextEditingController();
  final _claveFormulario = GlobalKey<FormState>();
  
  bool _cargando = false;
  bool _ocultarContrasenha = true;
  String? _mensajeError;
  late bool _esRegistro; // Toggle entre Iniciar Sesión y Crear Cuenta
  String _rolSeleccionado = 'estudiante';

  @override
  void initState() {
    super.initState();
    _esRegistro = widget.esRegistroInicial;
  }

  @override
  void dispose() {
    _controladorNombre.dispose();
    _controladorEmail.dispose();
    _controladorContrasenha.dispose();
    super.dispose();
  }

  Future<void> _crearPerfilBasico(User user, String nombre) async {
    final perfil = PerfilUsuario(
      nombreCompleto: nombre.isNotEmpty ? nombre : (user.displayName ?? 'Usuario Nuevo'),
      edad: 10,
      gradoEscolar: 1,
      idAvatar: 0,
      rol: _rolSeleccionado,
      contrasenhaHash: ControladorPerfil.hashearContrasenha('auth_managed'),
    );
    await controladorPerfil.guardarPerfil(perfil);
  }

  Future<void> _manejarAccion() async {
    if (!_claveFormulario.currentState!.validate()) return;

    setState(() {
      _cargando = true;
      _mensajeError = null;
    });

    final email = _controladorEmail.text.trim();
    final contrasenha = _controladorContrasenha.text;
    
    final user = _esRegistro 
        ? await servicioAuth.registroConEmailPassword(email, contrasenha)
        : await servicioAuth.iniciarSesionConEmailPassword(email, contrasenha);

    if (!mounted) return;

    if (user != null) {
      final tienePerfil = await controladorPerfil.existeUsuario();
      if (!tienePerfil && _esRegistro) {
        await _crearPerfilBasico(user, _controladorNombre.text.trim());
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/main');
    } else {
      setState(() {
        _mensajeError = _esRegistro 
            ? 'Error al crear la cuenta. Verifica tus datos o usa otro correo.'
            : 'Correo o contraseña incorrectos.';
        _cargando = false;
      });
    }
  }

  Future<void> _manejarInicioSesionGoogle() async {
    setState(() {
      _cargando = true;
      _mensajeError = null;
    });

    final user = await servicioAuth.iniciarSesionConGoogle();

    if (!mounted) return;

    if (user != null) {
      final tienePerfil = await controladorPerfil.existeUsuario();
      if (!tienePerfil) {
        await _crearPerfilBasico(user, user.displayName ?? '');
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/main');
    } else {
      setState(() {
        _mensajeError = 'Error al autenticar con Google';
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
          'Esto eliminará todos tus datos locales y tendrás que crear un nuevo perfil. ¿Estás seguro?',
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
      await controladorPerfil.borrarTodo();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // FONDO DINÁMICO
          FondoFigurasAnimadas(esOscuro: esOscuro),
          
          // CONTENIDO PRINCIPAL
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
                child: Form(
                  key: _claveFormulario,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // LOGO CABECERA
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: ColoresApp.azulPrimario,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: ColoresApp.azulPrimario.withValues(alpha: 0.6),
                              blurRadius: 20,
                              spreadRadius: 2,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Icon(
                          _esRegistro ? Icons.person_add_rounded : Icons.rocket_launch_rounded,
                          size: 56,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 32),
                      
                      // GLASSMORPHISM CONTAINER
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
                          child: Container(
                            constraints: const BoxConstraints(maxWidth: 400),
                            padding: const EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              color: esOscuro 
                                  ? Colors.black.withValues(alpha: 0.4) 
                                  : Colors.white.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: esOscuro 
                                    ? Colors.white.withValues(alpha: 0.1) 
                                    : Colors.white.withValues(alpha: 0.5),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 30,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // TABS: INICIAR SESIÓN / REGISTRARSE
                                Container(
                                  decoration: BoxDecoration(
                                    color: esOscuro ? Colors.black26 : Colors.black.withValues(alpha: 0.05),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () => setState(() {
                                            _esRegistro = false;
                                            _mensajeError = null;
                                          }),
                                          child: AnimatedContainer(
                                            duration: const Duration(milliseconds: 300),
                                            padding: const EdgeInsets.symmetric(vertical: 12),
                                            decoration: BoxDecoration(
                                              color: !_esRegistro ? ColoresApp.azulPrimario : Colors.transparent,
                                              borderRadius: BorderRadius.circular(16),
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              'Entrar',
                                              style: TextStyle(
                                                color: !_esRegistro ? Colors.white : (esOscuro ? Colors.white70 : Colors.black54),
                                                fontWeight: FontWeight.bold,
                                                fontFamily: TipografiaApp.fuentePrincipal,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () => setState(() {
                                            _esRegistro = true;
                                            _mensajeError = null;
                                          }),
                                          child: AnimatedContainer(
                                            duration: const Duration(milliseconds: 300),
                                            padding: const EdgeInsets.symmetric(vertical: 12),
                                            decoration: BoxDecoration(
                                              color: _esRegistro ? ColoresApp.azulPrimario : Colors.transparent,
                                              borderRadius: BorderRadius.circular(16),
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              'Registrarse',
                                              style: TextStyle(
                                                color: _esRegistro ? Colors.white : (esOscuro ? Colors.white70 : Colors.black54),
                                                fontWeight: FontWeight.bold,
                                                fontFamily: TipografiaApp.fuentePrincipal,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 32),

                                // SELECTOR DE ROL (Solo Registro)
                                if (_esRegistro) ...[
                                  Text("Selecciona tu rol:", style: TextStyle(color: esOscuro ? Colors.white70 : Colors.black87, fontWeight: FontWeight.bold, fontFamily: TipografiaApp.fuentePrincipal)),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () => setState(() => _rolSeleccionado = 'estudiante'),
                                          child: AnimatedContainer(
                                            duration: const Duration(milliseconds: 300),
                                            padding: const EdgeInsets.symmetric(vertical: 12),
                                            decoration: BoxDecoration(
                                              color: _rolSeleccionado == 'estudiante' ? ColoresApp.verdeExito : Colors.transparent,
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: _rolSeleccionado == 'estudiante' ? ColoresApp.verdeExito : (esOscuro ? Colors.white24 : Colors.black12)),
                                            ),
                                            child: Center(child: Text("Estudiante", style: TextStyle(color: _rolSeleccionado == 'estudiante' ? Colors.white : (esOscuro ? Colors.white70 : Colors.black87), fontWeight: FontWeight.bold, fontFamily: TipografiaApp.fuentePrincipal))),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () => setState(() => _rolSeleccionado = 'profesor'),
                                          child: AnimatedContainer(
                                            duration: const Duration(milliseconds: 300),
                                            padding: const EdgeInsets.symmetric(vertical: 12),
                                            decoration: BoxDecoration(
                                              color: _rolSeleccionado == 'profesor' ? ColoresApp.azulPrimario : Colors.transparent,
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: _rolSeleccionado == 'profesor' ? ColoresApp.azulPrimario : (esOscuro ? Colors.white24 : Colors.black12)),
                                            ),
                                            child: Center(child: Text("Profesor", style: TextStyle(color: _rolSeleccionado == 'profesor' ? Colors.white : (esOscuro ? Colors.white70 : Colors.black87), fontWeight: FontWeight.bold, fontFamily: TipografiaApp.fuentePrincipal))),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 24),
                                ],

                                // INPUT: NOMBRE (Solo Registro)
                                if (_esRegistro) ...[
                                  TextFormField(
                                    controller: _controladorNombre,
                                    keyboardType: TextInputType.name,
                                    style: TextStyle(color: esOscuro ? Colors.white : Colors.black87),
                                    decoration: _construirInputDecoration(
                                      'Nombre Completo', 
                                      Icons.person_outline, 
                                      esOscuro,
                                    ),
                                    validator: (valor) {
                                      if (valor == null || valor.isEmpty) return 'Ingresa tu nombre';
                                      return null;
                                    },
                                    textInputAction: TextInputAction.next,
                                  ),
                                  const SizedBox(height: 16),
                                ],

                                // INPUT: EMAIL
                                TextFormField(
                                  controller: _controladorEmail,
                                  keyboardType: TextInputType.emailAddress,
                                  style: TextStyle(color: esOscuro ? Colors.white : Colors.black87),
                                  decoration: _construirInputDecoration(
                                    'Correo Electrónico', 
                                    Icons.email_outlined, 
                                    esOscuro,
                                  ),
                                  validator: (valor) {
                                    if (valor == null || valor.isEmpty) return 'Ingresa tu correo';
                                    if (!valor.contains('@')) return 'Correo no válido';
                                    return null;
                                  },
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 16),

                                // INPUT: CONTRASEÑA
                                TextFormField(
                                  controller: _controladorContrasenha,
                                  obscureText: _ocultarContrasenha,
                                  style: TextStyle(color: esOscuro ? Colors.white : Colors.black87),
                                  decoration: _construirInputDecoration(
                                    'Contraseña', 
                                    Icons.lock_outline, 
                                    esOscuro,
                                  ).copyWith(
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _ocultarContrasenha ? Icons.visibility_off : Icons.visibility,
                                        color: esOscuro ? Colors.white54 : Colors.black54,
                                      ),
                                      onPressed: () => setState(() => _ocultarContrasenha = !_ocultarContrasenha),
                                    ),
                                  ),
                                  validator: (valor) {
                                    if (valor == null || valor.isEmpty) return 'Ingresa tu contraseña';
                                    if (_esRegistro && valor.length < 6) return 'Mínimo 6 caracteres';
                                    return null;
                                  },
                                  onFieldSubmitted: (_) => _manejarAccion(),
                                ),
                                
                                // ERROR MENSAJE ANIMADO
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                  child: _mensajeError != null
                                    ? Padding(
                                        padding: const EdgeInsets.only(top: 16),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                          decoration: BoxDecoration(
                                            color: ColoresApp.rojoSuave.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: ColoresApp.rojoSuave.withValues(alpha: 0.5)),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(Icons.error_outline, color: ColoresApp.rojoSuave, size: 20),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  _mensajeError!,
                                                  style: const TextStyle(color: ColoresApp.rojoSuave, fontSize: 13, fontWeight: FontWeight.bold),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      )
                                    : const SizedBox(width: double.infinity),
                                ),

                                const SizedBox(height: 32),

                                // BOTÓN ACCIÓN PRINCIPAL
                                if (_cargando)
                                  const Center(child: CircularProgressIndicator())
                                else
                                  Boton3D(
                                    texto: _esRegistro ? 'CREAR CUENTA' : 'ENTRAR',
                                    alPresionar: _manejarAccion,
                                    colorFondo: ColoresApp.azulPrimario,
                                    colorSombra: ColoresApp.azulPrimario.withValues(alpha: 0.6),
                                    icono: Icons.arrow_forward_rounded,
                                    ancho: double.infinity,
                                  ),

                                const SizedBox(height: 24),
                                
                                // DIVISOR OR
                                Row(
                                  children: [
                                    Expanded(child: Divider(color: esOscuro ? Colors.white24 : Colors.black12, thickness: 1)),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      child: Text(
                                        'O',
                                        style: TextStyle(
                                          color: esOscuro ? Colors.white54 : Colors.black54,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Expanded(child: Divider(color: esOscuro ? Colors.white24 : Colors.black12, thickness: 1)),
                                  ],
                                ),
                                const SizedBox(height: 24),

                                // BOTÓN GOOGLE
                                if (!_cargando)
                                  Container(
                                    width: double.infinity,
                                    height: 54,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.1),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(16),
                                        onTap: _manejarInicioSesionGoogle,
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            // Icono G simulado con diseño limpio
                                            Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade100,
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(Icons.g_mobiledata_rounded, size: 36, color: Colors.black87),
                                            ),
                                            const SizedBox(width: 12),
                                            const Text(
                                              'Continuar con Google',
                                              style: TextStyle(
                                                color: Colors.black87,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                fontFamily: TipografiaApp.fuentePrincipal,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                
                                const SizedBox(height: 24),
                                
                                // OLVIDO CONTRASEÑA
                                if (!_esRegistro)
                                  TextButton(
                                    onPressed: _manejarOlvidoContrasenha,
                                    child: Text(
                                      '¿Olvidaste tu contraseña?',
                                      style: TextStyle(
                                        color: esOscuro ? Colors.white54 : Colors.black54,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _construirInputDecoration(String etiqueta, IconData icono, bool esOscuro) {
    return InputDecoration(
      labelText: etiqueta,
      labelStyle: TextStyle(color: esOscuro ? Colors.white54 : Colors.black54),
      prefixIcon: Icon(icono, color: esOscuro ? Colors.white70 : Colors.black54),
      filled: true,
      fillColor: esOscuro ? Colors.black.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: esOscuro ? Colors.white10 : Colors.black12),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: ColoresApp.azulPrimario, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: ColoresApp.rojoSuave.withValues(alpha: 0.5), width: 1.5),
      ),
    );
  }
}


