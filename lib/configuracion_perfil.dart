import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'perfil_usuario.dart';
import 'tema_app.dart';
import 'widgets/componentes_ui.dart';

class ConfiguracionPerfil extends StatefulWidget {
  final PerfilUsuario? perfilExistente;
  final bool esEdicion;

  const ConfiguracionPerfil({
    super.key,
    this.perfilExistente,
    this.esEdicion = false,
  });

  @override
  State<ConfiguracionPerfil> createState() => _EstadoConfiguracionPerfil();
}

class _EstadoConfiguracionPerfil extends State<ConfiguracionPerfil> {
  final _claveFormulario = GlobalKey<FormState>();
  final _controladorNombre = TextEditingController();
  final _controladorEdad = TextEditingController();
  
  // Estado del Año Escolar
  int _gradoEscolarSeleccionado = 1;
  final List<int> _gradosEscolares = List.generate(12, (indice) => indice + 1);

  // Estado del Avatar
  int _idAvatarSeleccionado = 0;
  
  // Estado del Tema
  String _temaSeleccionado = 'Clásico';
  final List<String> _temasDisponibles = ['Clásico', 'Océano', 'Bosque', 'Universo'];

  final _controladorContrasenha = TextEditingController();
  final _controladorConfirmarContrasenha = TextEditingController();

  bool _cargando = false;
  bool _ocultarContrasenha = true;
  bool _ocultarConfirmarContrasenha = true;

  @override
  void initState() {
    super.initState();
    if (widget.perfilExistente != null) {
      _controladorNombre.text = widget.perfilExistente!.nombreCompleto;
      _controladorEdad.text = widget.perfilExistente!.edad.toString();
      _gradoEscolarSeleccionado = widget.perfilExistente!.gradoEscolar;
      _idAvatarSeleccionado = widget.perfilExistente!.idAvatar;
      _temaSeleccionado = widget.perfilExistente!.tema;
    }
  }

  @override
  void dispose() {
    _controladorNombre.dispose();
    _controladorEdad.dispose();
    _controladorContrasenha.dispose();
    _controladorConfirmarContrasenha.dispose();
    super.dispose();
  }

  Future<void> _manejarGuardado() async {
    if (!_claveFormulario.currentState!.validate()) return;

    setState(() {
      _cargando = true;
    });

    final nombre = _controladorNombre.text.trim();
    final edad = int.parse(_controladorEdad.text.trim());
    final contrasenha = _controladorContrasenha.text;

    PerfilUsuario perfil;
    
    if (widget.esEdicion && widget.perfilExistente != null) {
      final contrasenhaHash = contrasenha.isEmpty
          ? widget.perfilExistente!.contrasenhaHash
          : ServicioPerfilUsuario.hashearContrasenha(contrasenha);
      
      perfil = widget.perfilExistente!.copiarCon(
        nombreCompleto: nombre,
        edad: edad,
        gradoEscolar: _gradoEscolarSeleccionado,
        idAvatar: _idAvatarSeleccionado,
        tema: _temaSeleccionado,
        contrasenhaHash: contrasenhaHash,
      );
    } else {
      final contrasenhaHash = ServicioPerfilUsuario.hashearContrasenha(contrasenha);
      perfil = PerfilUsuario(
        nombreCompleto: nombre,
        edad: edad,
        gradoEscolar: _gradoEscolarSeleccionado,
        idAvatar: _idAvatarSeleccionado,
        tema: _temaSeleccionado,
        contrasenhaHash: contrasenhaHash,
      );
    }

    final exito = await ServicioPerfilUsuario.guardarPerfil(perfil);
    await ServicioPerfilUsuario.establecerLogueado(true);

    if (!mounted) return;

    if (exito) {
      if (widget.esEdicion) {
        Navigator.of(context).pop(true);
      } else {
        Navigator.of(context).pushReplacementNamed('/main');
      }
    } else {
      setState(() {
        _cargando = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al guardar el perfil'),
          backgroundColor: ColoresApp.rojoSuave,
        ),
      );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final tamano = MediaQuery.of(context).size;
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: widget.esEdicion
          ? AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Text('Editar Perfil', style: Theme.of(context).textTheme.titleLarge),
            )
          : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _claveFormulario,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!widget.esEdicion) ...[
                    // Logo/Icono
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: ColoresApp.azulPrimario,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: ColoresApp.azulPrimario.withOpacity(0.5),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person_add,
                        size: 50,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Título
                    Text(
                      'Crear tu Perfil',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontFamily: TipografiaApp.fuentePrincipal,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Completa tu información para comenzar',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: esOscuro ? ColoresApp.textoClaro : ColoresApp.textoMedio,
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],

                  // Contenedor de campos del formulario
                  Container(
                    constraints: BoxConstraints(maxWidth: tamano.width > 600 ? 500 : double.infinity),
                    padding: widget.esEdicion ? EdgeInsets.zero : const EdgeInsets.all(0),
                    child: widget.esEdicion 
                         ? _construirContenidoDesplazable(esOscuro) // Contenido directo si se edita (ya dentro de scroller)
                         : TarjetaSuave(hijo: _construirContenidoDesplazable(esOscuro)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirContenidoDesplazable(bool esOscuro) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        
        // SELECTOR DE AVATAR
        Center(
          child: Column(
            children: [
              Text("Elige tu Avatar", style: TextStyle(
                color: esOscuro ? Colors.white70 : Colors.grey[700], 
                fontSize: 16,
                fontFamily: TipografiaApp.fuentePrincipal,
              )),
              const SizedBox(height: 12),
              _construirSelectorAvatar(),
            ],
          ),
        ),
        const SizedBox(height: 24),
        
        // SELECTOR DE TEMA
        Center(
          child: Column(
            children: [
              Text("Elige tu Tema", style: TextStyle(
                color: esOscuro ? Colors.white70 : Colors.grey[700], 
                fontSize: 16,
                fontFamily: TipografiaApp.fuentePrincipal,
              )),
              const SizedBox(height: 12),
              _construirSelectorTema(),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Nombre Completo
        _construirCampoTexto(
          controlador: _controladorNombre,
          etiqueta: 'Nombre Completo',
          icono: Icons.person,
          validador: (valor) {
            if (valor == null || valor.trim().isEmpty) {
              return 'Por favor ingresa tu nombre';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Edad
        _construirCampoTexto(
          controlador: _controladorEdad,
          etiqueta: 'Edad',
          icono: Icons.cake,
          tipoTeclado: TextInputType.number,
          formateadoresEntrada: [FilteringTextInputFormatter.digitsOnly],
          validador: (valor) {
            if (valor == null || valor.trim().isEmpty) {
              return 'Por favor ingresa tu edad';
            }
            final edad = int.tryParse(valor);
            if (edad == null || edad < 1 || edad > 120) {
              return 'Ingresa una edad válida';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Dropdown de Año Escolar
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text("Año de Escolaridad", style: TextStyle(
               color: esOscuro ? Colors.white70 : Colors.grey[700], 
               fontSize: 16,
               fontFamily: TipografiaApp.fuentePrincipal,
             )),
             const SizedBox(height: 8),
             Container(
               padding: const EdgeInsets.symmetric(horizontal: 12),
               decoration: BoxDecoration(
                 color: esOscuro ? const Color(0xFF2C2D35) : Colors.white,
                 borderRadius: BorderRadius.circular(12),
                 border: Border.all(
                   color: esOscuro ? Colors.white10 : Colors.black12,
                   width: 2,
                 ),
               ),
               child: DropdownButtonHideUnderline(
                 child: DropdownButton<int>(
                   value: _gradoEscolarSeleccionado,
                   isExpanded: true,
                   dropdownColor: esOscuro ? const Color(0xFF2C2D35) : Colors.white,
                   icon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
                   items: _gradosEscolares.map((int grado) {
                     return DropdownMenuItem<int>(
                       value: grado,
                       child: Text(
                         '$grado° Grado',
                         style: TextStyle(
                           color: esOscuro ? Colors.white : const Color(0xFF4A444C),
                           fontFamily: TipografiaApp.fuentePrincipal,
                         ),
                       ),
                     );
                   }).toList(),
                   onChanged: (int? nuevoValor) {
                     if (nuevoValor != null) {
                       setState(() {
                         _gradoEscolarSeleccionado = nuevoValor;
                       });
                     }
                   },
                 ),
               ),
             ),
          ],
        ),
        const SizedBox(height: 24),

        // Sección de Contraseña
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: ColoresApp.azulPrimario,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.lock, size: 18, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Text(
              widget.esEdicion ? 'Cambiar Contraseña (opcional)' : 'Crear Contraseña',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: esOscuro ? Colors.white : const Color(0xFF4A444C),
                fontFamily: TipografiaApp.fuentePrincipal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Contraseña
        _construirCampoTexto(
          controlador: _controladorContrasenha,
          etiqueta: 'Contraseña',
          icono: Icons.lock,
          ocultarTexto: _ocultarContrasenha,
          iconoSufijo: IconButton(
            icon: Icon(
              _ocultarContrasenha ? Icons.visibility_off : Icons.visibility,
              color: Colors.grey,
            ),
            onPressed: () {
              setState(() {
                _ocultarContrasenha = !_ocultarContrasenha;
              });
            },
          ),
          validador: (valor) {
            if (widget.esEdicion && (valor == null || valor.isEmpty)) {
              return null;
            }
            if (valor == null || valor.isEmpty) {
              return 'Por favor ingresa una contraseña';
            }
            if (valor.length < 4) {
              return 'La contraseña debe tener al menos 4 caracteres';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Confirmar Contraseña
        _construirCampoTexto(
          controlador: _controladorConfirmarContrasenha,
          etiqueta: 'Confirmar Contraseña',
          icono: Icons.lock_outline,
          ocultarTexto: _ocultarConfirmarContrasenha,
          iconoSufijo: IconButton(
            icon: Icon(
              _ocultarConfirmarContrasenha ? Icons.visibility_off : Icons.visibility,
              color: Colors.grey,
            ),
            onPressed: () {
              setState(() {
                _ocultarConfirmarContrasenha = !_ocultarConfirmarContrasenha;
              });
            },
          ),
          validador: (valor) {
            if (widget.esEdicion && _controladorContrasenha.text.isEmpty) {
              return null;
            }
            if (valor != _controladorContrasenha.text) {
              return 'Las contraseñas no coinciden';
            }
            return null;
          },
        ),
        const SizedBox(height: 32),

        // Botón Guardar
        if (_cargando)
           const Center(child: CircularProgressIndicator())
        else
           Boton3D(
              texto: widget.esEdicion ? 'GUARDAR CAMBIOS' : 'CREAR PERFIL',
              alPresionar: _manejarGuardado,
              colorFondo: ColoresApp.verdeExito,
              colorSombra: ColoresApp.verdeExito.withValues(alpha: 0.6), // Using withValues for logical consistency if possible, or opacity
              icono: widget.esEdicion ? Icons.save : Icons.check_circle,
              ancho: double.infinity,
           ),
      ],
    );
  }

  Widget _construirSelectorAvatar() {
    return SizedBox(
      height: 90, 
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: PerfilUsuario.imagenesAvatar.length,
        separatorBuilder: (c, i) => const SizedBox(width: 16),
        itemBuilder: (context, indice) {
          final seleccionado = _idAvatarSeleccionado == indice;
          return GestureDetector(
            onTap: () {
              setState(() {
                _idAvatarSeleccionado = indice;
              });
            },
            child: Container(
              width: 80, 
              height: 80,
              padding: const EdgeInsets.all(4), 
              decoration: BoxDecoration(
                color: seleccionado ? ColoresApp.verdeExito : Colors.transparent, 
                shape: BoxShape.circle,
                border: Border.all(
                  color: seleccionado ? ColoresApp.verdeExito : Colors.grey.shade300, 
                  width: seleccionado ? 3 : 2
                ),
                boxShadow: seleccionado 
                   ? [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))]
                   : [],
              ),
              child: ClipOval(
                child: Image.asset(
                  PerfilUsuario.imagenesAvatar[indice],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.person, color: Colors.grey);
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _construirCampoTexto({
    required TextEditingController controlador,
    required String etiqueta,
    required IconData icono,
    String? pista,
    bool ocultarTexto = false,
    Widget? iconoSufijo,
    TextInputType? tipoTeclado,
    List<TextInputFormatter>? formateadoresEntrada,
    String? Function(String?)? validador,
  }) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = esOscuro ? Colors.white : const Color(0xFF4A444C);
    final colorBorde = esOscuro ? Colors.white10 : Colors.black12;

    return TextFormField(
      controller: controlador,
      obscureText: ocultarTexto,
      keyboardType: tipoTeclado,
      inputFormatters: formateadoresEntrada,
      style: TextStyle(color: colorTexto, fontFamily: TipografiaApp.fuentePrincipal),
      decoration: InputDecoration(
        labelText: etiqueta,
        hintText: pista,
        labelStyle: TextStyle(color: esOscuro ? ColoresApp.textoClaro : ColoresApp.textoMedio),
        hintStyle: const TextStyle(color: Colors.grey),
        prefixIcon: Icon(icono, color: Colors.grey),
        suffixIcon: iconoSufijo,
        filled: true,
        fillColor: esOscuro ? const Color(0xFF2C2D35) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorBorde),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorBorde),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ColoresApp.azulPrimario, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ColoresApp.rojoSuave, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ColoresApp.rojoSuave, width: 2),
        ),
      ),
      validator: validador,
    );
  }

  Widget _construirSelectorTema() {
    return SizedBox(
      height: 60,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        shrinkWrap: true,
        itemCount: _temasDisponibles.length,
        separatorBuilder: (c, i) => const SizedBox(width: 12),
        itemBuilder: (context, indice) {
           final tema = _temasDisponibles[indice];
           final seleccionado = _temaSeleccionado == tema;
           
           // Obtener color de previsualización
           final vistaPreviaColor = ColoresApp.paletas[tema]?['fondoClaro'] ?? Colors.grey;
           
           return GestureDetector(
             onTap: () => setState(() => _temaSeleccionado = tema),
             child: Container(
               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
               decoration: BoxDecoration(
                 color: seleccionado ? vistaPreviaColor : Colors.transparent,
                 borderRadius: BorderRadius.circular(20),
                 border: Border.all(
                   color: seleccionado ? ColoresApp.azulPrimario : Colors.grey.shade300,
                   width: seleccionado ? 2 : 1
                 ),
               ),
               alignment: Alignment.center,
               child: Text(
                 tema,
                 style: TextStyle(
                   color: seleccionado ? Colors.black87 : Colors.grey,
                   fontWeight: seleccionado ? FontWeight.bold : FontWeight.normal,
                   fontFamily: TipografiaApp.fuentePrincipal,
                 ),
               ),
             ),
           );
        },
      ),
    );
  }
}

