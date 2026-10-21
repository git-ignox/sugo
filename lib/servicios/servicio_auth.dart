import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class ServicioAuth {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String? rolTemporal;

  // Obtener usuario actual
  User? get usuarioActual => _auth.currentUser;

  // Flujo de estado de autenticación
  Stream<User?> get estadoAuth => _auth.authStateChanges();

  // Iniciar sesión anónimamente
  Future<User?> iniciarSesionAnonima() async {
    try {
      // Si ya hay alguien logueado (aunque sea anónimo), retornarlo
      if (_auth.currentUser != null) {
        return _auth.currentUser;
      }
      
      UserCredential resultado = await _auth.signInAnonymously();
      return resultado.user;
    } catch (e) {
      print('Error en inicio de sesión anónimo: ${e.toString()}');
      return null;
    }
  }

  // Registro con Email y Contraseña
  Future<User?> registroConEmailPassword(String email, String password) async {
    try {
      UserCredential resultado = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return resultado.user;
    } catch (e) {
      print('Error en registro con email: ${e.toString()}');
      return null;
    }
  }

  // Iniciar sesión con Email y Contraseña
  Future<User?> iniciarSesionConEmailPassword(String email, String password) async {
    try {
      UserCredential resultado = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return resultado.user;
    } catch (e) {
      print('Error en inicio de sesión con email: ${e.toString()}');
      return null;
    }
  }

  // Iniciar sesión con Google
  Future<User?> iniciarSesionConGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return null; // El usuario canceló

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential resultado = await _auth.signInWithCredential(credential);
      return resultado.user;
    } catch (e) {
      print('Error en inicio de sesión con Google: ${e.toString()}');
      return null;
    }
  }

  // Cerrar sesión
  Future<void> cerrarSesion() async {
    try {
      await GoogleSignIn().signOut();
      await _auth.signOut();
    } catch (e) {
      print('Error al cerrar sesión: ${e.toString()}');
    }
  }
}

// Singleton global
final servicioAuth = ServicioAuth();
