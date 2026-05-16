import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

/// Servicio para manejar los datos del perfil de usuario de forma persistente
class UserProfileService extends ChangeNotifier {
  static final UserProfileService _instance = UserProfileService._internal();
  
  factory UserProfileService() => _instance;
  
  UserProfileService._internal();

  final AuthService _authService = AuthService();

  // Claves para SharedPreferences
  static const String _keyNombre = 'user_nombre';
  static const String _keyTelefono = 'user_telefono';
  static const String _keyFechaNac = 'user_fecha_nac';
  static const String _keyPhotoPath = 'user_photo_path';
  static const String _keyAnalisisCount = 'user_analisis_count';
  static const String _keyAccountCreatedDate = 'user_account_created';

  String? _nombre;
  String? _telefono;
  String? _fechaNac;
  String? _photoPath;
  int _analisisCount = 0;
  DateTime? _accountCreatedDate;
  bool _isLoaded = false;

  /// Obtiene el nombre del usuario
  /// Prioridad: 1. Nombre guardado localmente, 2. Nombre de Google, 3. Default
  String get nombre => _nombre ?? _authService.userName;

  /// Obtiene el email (siempre viene de la autenticación)
  String get email => _authService.userEmail;

  /// Obtiene la foto del perfil
  /// Prioridad: 1. Foto local, 2. Foto de Google, 3. null
  String? get photoUrl {
    if (_photoPath != null && _photoPath!.isNotEmpty) {
      return _photoPath;
    }
    return _authService.userPhotoUrl;
  }

  /// Indica si la foto es local (archivo) o es una URL
  bool get isLocalPhoto => _photoPath != null && _photoPath!.isNotEmpty;

  /// Obtiene el teléfono
  String get telefono => _telefono ?? '+52 555 123 4567';

  /// Obtiene la fecha de nacimiento
  String get fechaNacimiento => _fechaNac ?? '15/03/1990';

  /// Obtiene el número de análisis realizados
  int get analisisCount => _analisisCount;

  /// Obtiene los días activos desde la creación de la cuenta
  int get diasActivos {
    if (_accountCreatedDate == null) return 0;
    return DateTime.now().difference(_accountCreatedDate!).inDays + 1;
  }

  /// Carga los datos desde SharedPreferences
  Future<void> loadProfile() async {
    if (_isLoaded) return;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      _nombre = prefs.getString(_keyNombre);
      _telefono = prefs.getString(_keyTelefono);
      _fechaNac = prefs.getString(_keyFechaNac);
      _photoPath = prefs.getString(_keyPhotoPath);
      _analisisCount = prefs.getInt(_keyAnalisisCount) ?? 0;
      
      final createdDateStr = prefs.getString(_keyAccountCreatedDate);
      if (createdDateStr != null) {
        _accountCreatedDate = DateTime.tryParse(createdDateStr);
      } else {
        // Si no hay fecha, usar la fecha actual como inicio
        _accountCreatedDate = DateTime.now();
        await prefs.setString(_keyAccountCreatedDate, _accountCreatedDate!.toIso8601String());
      }
      
      _isLoaded = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error al cargar perfil: $e');
    }
  }

  /// Guarda los datos del perfil
  Future<bool> saveProfile({
    required String nombre,
    required String telefono,
    required String fechaNacimiento,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setString(_keyNombre, nombre);
      await prefs.setString(_keyTelefono, telefono);
      await prefs.setString(_keyFechaNac, fechaNacimiento);
      
      _nombre = nombre;
      _telefono = telefono;
      _fechaNac = fechaNacimiento;
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error al guardar perfil: $e');
      return false;
    }
  }

  /// Guarda la foto de perfil local
  Future<bool> saveProfilePhoto(String photoPath) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyPhotoPath, photoPath);
      _photoPath = photoPath;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error al guardar foto: $e');
      return false;
    }
  }

  /// Incrementa el contador de análisis
  Future<void> incrementAnalisis() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _analisisCount++;
      await prefs.setInt(_keyAnalisisCount, _analisisCount);
      notifyListeners();
    } catch (e) {
      debugPrint('Error al incrementar análisis: $e');
    }
  }

  /// Limpia los datos del perfil (para logout)
  Future<void> clearProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyNombre);
      await prefs.remove(_keyTelefono);
      await prefs.remove(_keyFechaNac);
      await prefs.remove(_keyPhotoPath);
      await prefs.remove(_keyAnalisisCount);
      await prefs.remove(_keyAccountCreatedDate);
      
      _nombre = null;
      _telefono = null;
      _fechaNac = null;
      _photoPath = null;
      _analisisCount = 0;
      _accountCreatedDate = null;
      _isLoaded = false;
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error al limpiar perfil: $e');
    }
  }
}
