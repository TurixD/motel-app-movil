import 'package:firebase_auth/firebase_auth.dart';

/// Maneja el inicio y cierre de sesion descrito en la pantalla de login
/// de la etapa 2. Cada rol (recepcion, limpieza, mantenimiento) se da de
/// alta como un usuario distinto en Firebase Authentication.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get usuarioActual => _auth.authStateChanges();

  Future<String?> iniciarSesion(String correo, String contrasena) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: correo,
        password: contrasena,
      );
      return null; // sin error
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'No se pudo iniciar sesion';
    }
  }

  Future<void> cerrarSesion() {
    return _auth.signOut();
  }
}
