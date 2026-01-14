import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Stream para detectar cambios en el estado de autenticación
  Stream<User?> get user => _auth.authStateChanges();

  // Iniciar sesión con Email y Contraseña
  Future<UserCredential?> signInWithEmail(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      rethrow;
    }
  }

  // Registro con Email y Contraseña
  Future<UserCredential?> registerWithEmail(String email, String password, String nombre) async {
    try {
      UserCredential res = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      // Actualizar el nombre del perfil en Firebase
      await res.user?.updateDisplayName(nombre);
      return res;
    } catch (e) {
      rethrow;
    }
  }

  // Iniciar sesión con Google (Gmail)
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await _auth.signInWithCredential(credential);
    } catch (e) {
      // Detección específica de errores comunes en Release fuera de la tienda
      if (e.toString().contains('sign_in_failed') || e.toString().contains('10') || e.toString().contains('12500')) {
        print("⚠️ ERROR CRÍTICO: Google Sign-In falló. Probablemente falta configurar la huella SHA-1 en Firebase Console.");
        throw 'Error de configuración (SHA-1). Contacte al desarrollador.';
      }
      rethrow;
    }
  }

  // Cerrar Sesión
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e) {
      print("Error al cerrar sesión: $e");
    }
  }

  // Recuperar contraseña
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      rethrow;
    }
  }
}
