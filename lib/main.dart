import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';

import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';

import 'screens/home_screen.dart';
import 'screens/visual_analysis_screen.dart';
import 'screens/medications_screen.dart';
import 'screens/treatments_screen.dart';
import 'screens/history_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/pre_analysis_form_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/education_library_screen.dart';
import 'screens/medical_glossary_screen.dart';
import 'screens/security_screen.dart';
import 'screens/help_support_screen.dart';
import 'screens/privacy_policy_screen.dart';
import 'screens/subscription_screen.dart';
import 'screens/otp_verification_screen.dart';

import 'dart:async';
import 'package:flutter/foundation.dart';

void main() {
  runZonedGuarded(() async {
    debugPrint('=== INICIANDO 앱 ===');
    WidgetsFlutterBinding.ensureInitialized();
    debugPrint('1. WidgetsFlutterBinding inicializado');
    
    // Inicializar Firebase
    try {
      debugPrint('2. Inicializando Firebase...');
      await Firebase.initializeApp();
      debugPrint('   Firebase inicializado correctamente');
    } catch (e) {
      debugPrint('   Error inicializando Firebase: $e');
    }
    
    // Configurar estilo de barra de estado
    try {
      debugPrint('3. Configurando UI Overlay...');
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: Color(0xFF0B1437),
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      );
      debugPrint('   UI Overlay configurado');
    } catch (e) {
      debugPrint('   Error configurando UI Overlay: $e');
    }
    
    debugPrint('4. Ejecutando runApp...');
    runApp(const HerpesDetectApp());
  }, (error, stack) {
    debugPrint('=== ERROR GLOBAL DE FLUTTER ===');
    debugPrint(error.toString());
    debugPrint(stack.toString());
  });
}

class HerpesDetectApp extends StatelessWidget {
  const HerpesDetectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HerpesDetect',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/onboarding': (_) => const OnboardingScreen(),
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/pre-analysis': (_) => const PreAnalysisFormScreen(),
        '/home': (_) => const HomeScreen(),
        '/visual-analysis': (_) => const VisualAnalysisScreen(),
        '/medications': (_) => const MedicationsScreen(),
        '/treatments': (_) => const TreatmentsScreen(),
        '/history': (_) => const HistoryScreen(),
        '/progress': (_) => const ProgressScreen(),
        '/profile': (_) => const ProfileScreen(),
        '/edit-profile': (_) => const EditProfileScreen(),
        '/education': (_) => const EducationLibraryScreen(),
        '/glossary': (_) => const MedicalGlossaryScreen(),
        '/security': (_) => const SecurityScreen(),
        '/help-support': (_) => const HelpSupportScreen(),
        '/privacy-policy': (_) => const PrivacyPolicyScreen(),
        '/subscription': (_) => const SubscriptionScreen(),
        '/otp-verification': (_) => const OtpVerificationScreen(),
      },
    );
  }
}
