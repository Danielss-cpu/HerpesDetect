import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

/// Servicio de autenticación con Firebase
class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  
  factory AuthService() => _instance;
  
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Usuario actual
  User? get currentUser => _auth.currentUser;
  
  // Stream de cambios de autenticación
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Verificar si hay usuario logueado
  bool get isLoggedIn => currentUser != null;

  // Obtener nombre del usuario
  String get userName => currentUser?.displayName ?? 'Usuario';

  // Obtener email del usuario
  String get userEmail => currentUser?.email ?? 'usuario@ejemplo.com';

  // Obtener foto del usuario
  String? get userPhotoUrl => currentUser?.photoURL;

  /// Iniciar sesión con Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Trigger el flujo de autenticación
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        // El usuario canceló el inicio de sesión
        return null;
      }

      // Obtener los detalles de autenticación
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Crear credenciales de Firebase
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Iniciar sesión en Firebase con las credenciales
      final userCredential = await _auth.signInWithCredential(credential);
      
      notifyListeners();
      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint('Error de Firebase Auth: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Error al iniciar sesión con Google: $e');
      rethrow;
    }
  }

  /// Registrar con email y contraseña
  Future<UserCredential?> registerWithEmail(String email, String password) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      notifyListeners();
      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint('Error de registro: ${e.message}');
      rethrow;
    }
  }

  /// Iniciar sesión con email y contraseña
  Future<UserCredential?> signInWithEmail(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      notifyListeners();
      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint('Error de login: ${e.message}');
      rethrow;
    }
  }

  /// Cerrar sesión
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      notifyListeners();
    } catch (e) {
      debugPrint('Error al cerrar sesión: $e');
      rethrow;
    }
  }

  /// Restablecer contraseña
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      debugPrint('Error al enviar email de recuperación: ${e.message}');
      rethrow;
    }
  }

  /// Obtener mensaje de error legible
  String getErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'No existe una cuenta con este correo electrónico.';
        case 'wrong-password':
          return 'Contraseña incorrecta.';
        case 'email-already-in-use':
          return 'Ya existe una cuenta con este correo electrónico.';
        case 'weak-password':
          return 'La contraseña es muy débil.';
        case 'invalid-email':
          return 'El correo electrónico no es válido.';
        case 'user-disabled':
          return 'Esta cuenta ha sido deshabilitada.';
        case 'operation-not-allowed':
          return 'Este método de inicio de sesión no está habilitado.';
        case 'too-many-requests':
          return 'Demasiados intentos. Intenta más tarde.';
        default:
          return error.message ?? 'Ha ocurrido un error.';
      }
    }
    return 'Ha ocurrido un error inesperado.';
  }
}
