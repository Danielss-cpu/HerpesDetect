import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthLockService {
  AuthLockService._internal();
  static final AuthLockService instance = AuthLockService._internal();

  final LocalAuthentication _auth = LocalAuthentication();

  // ---------------------------
  // BIOMÉTRICOS
  // ---------------------------

  /// Verifica si el dispositivo soporta biometría y tiene algo configurado
  Future<bool> canUseBiometrics() async {
    try {
      final isDeviceSupported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;

      return isDeviceSupported && canCheck;
    } catch (e) {
      return false;
    }
  }

  /// Lanza la autenticación biométrica
  Future<bool> authenticateBiometric() async {
    try {
      final didAuthenticate = await _auth.authenticate(
        localizedReason: 'Usa tu huella o rostro para acceder a HerpesDetect',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );
      return didAuthenticate;
    } on PlatformException catch (e) {
      print('Error en biometría: $e');
      return false;
    } catch (e) {
      print('Error desconocido en biometría: $e');
      return false;
    }
  }

  // ---------------------------
  // PIN (almacenado localmente)
  // ---------------------------

  Future<void> savePin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_pin', pin);
  }

  Future<String?> getPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('app_pin');
  }

  Future<void> clearPin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('app_pin');
  }

  // ---------------------------
  // FLAG: bloqueo biométrico activado
  // ---------------------------

  Future<void> setBiometricEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', enabled);
  }

  Future<bool> isBiometricEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('biometric_enabled') ?? false;
  }
}
