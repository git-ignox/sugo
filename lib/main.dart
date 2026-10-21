import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/firebase_options.dart';

import 'controlador/controlador_perfil.dart';
import 'vista/inicio/pantalla_acceso.dart';
import 'vista/perfil/configuracion_perfil.dart';
import 'core/tema_app.dart';
import 'servicios/servicio_auth.dart';
import 'vista/inicio/pantalla_principal.dart';
import 'widgets/pantalla_carga_animada.dart';
import 'modelo/repositorios/impl_local/datos_estaticos.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicialización de Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  await DatosEstaticos.inicializar();
  runApp(const MiApp());
}

// APLICACIÓN Y ESTADO
class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sugo',
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: ColoresApp.azulPrimario,
        scaffoldBackgroundColor: ColoresApp.fondoClaro,
        fontFamily: TipografiaApp.fuente,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: ColoresApp.azulPrimario,
        scaffoldBackgroundColor: ColoresApp.fondoOscuro,
        fontFamily: TipografiaApp.fuente,
      ),
      themeMode: ThemeMode.system,
      home: const VerificadorSesion(),
      routes: {
        '/main': (context) => const PantallaPrincipal(),
        '/login': (context) => const PantallaAcceso(),
        '/setup': (context) => const ConfiguracionPerfil(),
      },
    );
  }
}

// NÚCLEO: VERIFICADOR DE SESIÓN
// Usa el stream de Firebase Auth para saber cuándo ya hay un usuario disponible.
// Solo entonces consulta Firestore. Así evitamos la carga larga al abrir la app.
class VerificadorSesion extends StatefulWidget {
  const VerificadorSesion({super.key});

  @override
  State<VerificadorSesion> createState() => _VerificadorSesionState();
}

class _VerificadorSesionState extends State<VerificadorSesion> {
  bool _animacionCompletada = false;

  @override
  Widget build(BuildContext context) {
    // 1) Siempre mostramos la animación de carga primero
    if (!_animacionCompletada) {
      return PantallaCargaAnimada(
        alTerminar: () {
          if (mounted) setState(() => _animacionCompletada = true);
        },
      );
    }

    // 2) Esperamos al stream de Firebase Auth
    //    - null  = Firebase aún está inicializando (spinner)
    //    - User  = hay usuario (anónimo o real) → verificar perfil en Firestore
    //    - emits null after signOut → redirigir a intro
    return StreamBuilder(
      stream: servicioAuth.estadoAuth,
      builder: (context, snapshot) {
        // Firebase todavía no respondió
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final firebaseUser = snapshot.data;

        // Sin usuario Firebase → mostrar acceso (login/registro)
        if (firebaseUser == null) {
          return const PantallaAcceso();
        }

        // Hay usuario Firebase → verificar si tiene perfil completo en Firestore
        return FutureBuilder<bool>(
          future: controladorPerfil.existeUsuario(),
          builder: (context, snapPerfil) {
            // Mientras consulta Firestore
            if (snapPerfil.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final tienePerfil = snapPerfil.data ?? false;

            if (tienePerfil) {
              // Perfil completo → ir al inicio
              return const PantallaPrincipal();
            } else {
              // Firebase Auth tiene usuario pero aún no creó perfil → configurar
              return const ConfiguracionPerfil();
            }
          },
        );
      },
    );
  }
}



