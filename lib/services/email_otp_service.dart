import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Servicio de 2FA por email OTP
/// Genera, envía y verifica códigos OTP usando Firestore + EmailJS
class EmailOtpService {
  static final EmailOtpService _instance = EmailOtpService._internal();
  factory EmailOtpService() => _instance;
  EmailOtpService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ══════════════════════════════════════════════════════════════════════════
  // CONFIGURACIÓN DE EmailJS
  // ══════════════════════════════════════════════════════════════════════════
  // TODO: Reemplazar con tus IDs de EmailJS
  static const String _emailJsServiceId = 'service_eieq974';
  static const String _emailJsTemplateId = 'template_zb7bijd';
  static const String _emailJsPublicKey = 'vSoZbnD2sLtjo7TnV';
  static const String _emailJsApiUrl = 'https://api.emailjs.com/api/v1.0/email/send';

  // ══════════════════════════════════════════════════════════════════════════
  // CONFIGURACIÓN DEL OTP
  // ══════════════════════════════════════════════════════════════════════════
  static const int _otpLength = 6;
  static const int _otpExpirationMinutes = 5;
  static const int _maxAttempts = 5;
  static const int _cooldownSeconds = 60;

  // Clave local para guardar preferencia de 2FA
  static const String _pref2FAEnabled = 'two_factor_enabled';

  // ══════════════════════════════════════════════════════════════════════════
  // GENERAR OTP
  // ══════════════════════════════════════════════════════════════════════════

  /// Genera un código OTP numérico de 6 dígitos
  String _generateOtp() {
    final random = Random.secure();
    String otp = '';
    for (int i = 0; i < _otpLength; i++) {
      otp += random.nextInt(10).toString();
    }
    return otp;
  }

  /// Genera el hash SHA-256 de un string
  String _hashOtp(String otp) {
    final bytes = utf8.encode(otp);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // ══════════════════════════════════════════════════════════════════════════
  // ENVIAR OTP
  // ══════════════════════════════════════════════════════════════════════════

  /// Envía un OTP al email del usuario actual
  /// Retorna true si se envió exitosamente
  Future<bool> sendOtp() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final email = user.email;
    if (email == null || email.isEmpty) return false;

    // Verificar cooldown
    final canSend = await _checkCooldown(user.uid);
    if (!canSend) {
      throw OtpException('Espera antes de solicitar otro código.');
    }

    // Generar OTP
    final otp = _generateOtp();
    final otpHash = _hashOtp(otp);
    final now = Timestamp.now();
    final expiresAt = Timestamp.fromDate(
      DateTime.now().add(const Duration(minutes: _otpExpirationMinutes)),
    );

    // Guardar en Firestore
    await _firestore.collection('otp_verifications').doc(user.uid).set({
      'otpHash': otpHash,
      'expiresAt': expiresAt,
      'attempts': 0,
      'lastSentAt': now,
      'email': email,
    });

    // Enviar email con EmailJS
    final sent = await _sendEmailWithEmailJS(
      toEmail: email,
      userName: user.displayName ?? 'Usuario',
      otpCode: otp,
    );

    if (!sent) {
      throw OtpException('No se pudo enviar el correo. Intenta de nuevo.');
    }

    return true;
  }

  /// Verifica el cooldown entre envíos
  Future<bool> _checkCooldown(String userId) async {
    try {
      final doc = await _firestore
          .collection('otp_verifications')
          .doc(userId)
          .get();

      if (!doc.exists) return true;

      final data = doc.data();
      if (data == null || data['lastSentAt'] == null) return true;

      final lastSent = (data['lastSentAt'] as Timestamp).toDate();
      final diff = DateTime.now().difference(lastSent).inSeconds;
      return diff >= _cooldownSeconds;
    } catch (e) {
      return true;
    }
  }

  /// Obtiene los segundos restantes del cooldown
  Future<int> getCooldownRemaining() async {
    final user = _auth.currentUser;
    if (user == null) return 0;

    try {
      final doc = await _firestore
          .collection('otp_verifications')
          .doc(user.uid)
          .get();

      if (!doc.exists) return 0;

      final data = doc.data();
      if (data == null || data['lastSentAt'] == null) return 0;

      final lastSent = (data['lastSentAt'] as Timestamp).toDate();
      final diff = DateTime.now().difference(lastSent).inSeconds;
      final remaining = _cooldownSeconds - diff;
      return remaining > 0 ? remaining : 0;
    } catch (e) {
      return 0;
    }
  }

  /// Envía el email usando la API de EmailJS con reintentos
  Future<bool> _sendEmailWithEmailJS({
    required String toEmail,
    required String userName,
    required String otpCode,
  }) async {
    debugPrint('=== ENVIANDO OTP ===');
    debugPrint('To: $toEmail');
    debugPrint('Service: $_emailJsServiceId');
    debugPrint('Template: $_emailJsTemplateId');

    final body = jsonEncode({
      'service_id': _emailJsServiceId,
      'template_id': _emailJsTemplateId,
      'user_id': _emailJsPublicKey,
      'template_params': {
        'to_email': toEmail,
        'to_name': userName,
        'user_name': userName,
        'otp_code': otpCode,
        'expiration_minutes': _otpExpirationMinutes.toString(),
        'app_name': 'HerpesDetect',
        'message': 'Tu código de verificación es: $otpCode',
      },
    });

    // Intentar con distintas configuraciones de headers
    final headerVariants = [
      {
        'Content-Type': 'application/json',
        'origin': 'http://localhost',
      },
      {
        'Content-Type': 'application/json',
      },
      {
        'Content-Type': 'application/json',
        'origin': 'https://herpes-detect.web.app',
      },
    ];

    for (int attempt = 0; attempt < headerVariants.length; attempt++) {
      try {
        debugPrint('--- Intento ${attempt + 1}/${headerVariants.length} ---');
        debugPrint('Headers: ${headerVariants[attempt]}');

        final response = await http.post(
          Uri.parse(_emailJsApiUrl),
          headers: headerVariants[attempt],
          body: body,
        ).timeout(const Duration(seconds: 15));

        debugPrint('Response status: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');

        if (response.statusCode == 200) {
          debugPrint('✅ OTP enviado exitosamente a $toEmail (intento ${attempt + 1})');
          return true;
        } else {
          debugPrint('❌ Intento ${attempt + 1} falló: ${response.statusCode} - ${response.body}');
          // Si es error 429 (rate limit) o 403 (forbidden), esperar antes de reintentar
          if (response.statusCode == 429 || response.statusCode == 403) {
            await Future.delayed(Duration(seconds: 2 * (attempt + 1)));
          }
        }
      } catch (e) {
        debugPrint('❌ Excepción en intento ${attempt + 1}: $e');
        if (attempt < headerVariants.length - 1) {
          await Future.delayed(const Duration(seconds: 1));
        }
      }
    }

    debugPrint('❌ Todos los intentos de envío fallaron');
    return false;
  }

  // ══════════════════════════════════════════════════════════════════════════
  // VERIFICAR OTP
  // ══════════════════════════════════════════════════════════════════════════

  /// Verifica si el código OTP ingresado es correcto
  /// Retorna true si el código es válido
  Future<bool> verifyOtp(String inputCode) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final docRef = _firestore.collection('otp_verifications').doc(user.uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      throw OtpException('No hay código pendiente. Solicita uno nuevo.');
    }

    final data = doc.data()!;

    // Verificar intentos
    final attempts = (data['attempts'] ?? 0) as int;
    if (attempts >= _maxAttempts) {
      throw OtpException(
        'Demasiados intentos fallidos. Solicita un nuevo código.',
      );
    }

    // Verificar expiración
    final expiresAt = (data['expiresAt'] as Timestamp).toDate();
    if (DateTime.now().isAfter(expiresAt)) {
      throw OtpException('El código ha expirado. Solicita uno nuevo.');
    }

    // Comparar hash
    final inputHash = _hashOtp(inputCode);
    final storedHash = data['otpHash'] as String;

    if (inputHash == storedHash) {
      // OTP correcto: marcar como verificado
      await _firestore.collection('users_2fa').doc(user.uid).set({
        'twoFactorVerifiedAt': Timestamp.now(),
        'email': user.email,
      }, SetOptions(merge: true));

      // Limpiar el OTP usado
      await docRef.delete();

      return true;
    } else {
      // OTP incorrecto: incrementar intentos
      await docRef.update({'attempts': FieldValue.increment(1)});

      final remaining = _maxAttempts - attempts - 1;
      if (remaining <= 0) {
        throw OtpException(
          'Demasiados intentos fallidos. Solicita un nuevo código.',
        );
      }
      throw OtpException(
        'Código incorrecto. Te quedan $remaining intentos.',
      );
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // GESTIÓN DE 2FA
  // ══════════════════════════════════════════════════════════════════════════

  /// Verifica si el usuario tiene 2FA habilitado
  Future<bool> is2FAEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_pref2FAEnabled) ?? false;
  }

  /// Habilita o deshabilita 2FA
  Future<void> toggle2FA(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pref2FAEnabled, enabled);

    // También guardar en Firestore para persistencia
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('users_2fa').doc(user.uid).set({
        'twoFactorEnabled': enabled,
        'email': user.email,
        'updatedAt': Timestamp.now(),
      }, SetOptions(merge: true));
    }
  }

  /// Verifica si el usuario necesita pasar por 2FA
  /// Retorna true si necesita verificación
  Future<bool> needsVerification() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    // 1. Verificar si 2FA está habilitado (Local + Cloud)
    bool enabled = await is2FAEnabled();
    
    // Si localmente dice falso, verificar en Firestore para estar seguros (caso nueva instalación)
    if (!enabled) {
      try {
        final doc = await _firestore.collection('users_2fa').doc(user.uid).get();
        if (doc.exists) {
          enabled = doc.data()?['twoFactorEnabled'] ?? false;
          // Sincronizar localmente si es verdadero
          if (enabled) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool(_pref2FAEnabled, true);
          }
        }
      } catch (e) {
        debugPrint('Error al sincronizar estado 2FA: $e');
        // En duda, asumimos false para no bloquear, o true para seguridad.
        // Por usabilidad, mantendremos false si falla la red.
      }
    }

    if (!enabled) return false;

    // Si está habilitado, siempre pedir verificación en login manual.
    // (Anteriormente se verificaba una ventana de 24h, pero esto causaba
    // inconsistencias en pruebas y logins manuales).
    return true;
  }

  /// Carga el estado de 2FA desde Firestore (sync con local)
  Future<void> sync2FAState() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final doc = await _firestore
          .collection('users_2fa')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        final data = doc.data();
        final enabled = data?['twoFactorEnabled'] ?? false;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_pref2FAEnabled, enabled);
      }
    } catch (e) {
      debugPrint('Error al sincronizar estado 2FA: $e');
    }
  }
}

/// Excepción personalizada para errores de OTP
class OtpException implements Exception {
  final String message;
  OtpException(this.message);

  @override
  String toString() => message;
}
