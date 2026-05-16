import 'package:flutter/material.dart';
import '../services/auth_lock_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'lock_pin_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initFlow();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOutBack),
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _fadeController.forward();
  }

  Future<void> _initFlow() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final savedPin = await AuthLockService.instance.getPin();
    final biometricEnabled =
        await AuthLockService.instance.isBiometricEnabled();

    if (savedPin != null) {
      final unlocked = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => const LockPinScreen(isCreatingPin: false),
        ),
      );

      if (unlocked == true) {
        _goToOnboarding();
      }
      return;
    }

    if (biometricEnabled) {
      final canUse = await AuthLockService.instance.canUseBiometrics();

      if (!canUse) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Biometría no disponible en el dispositivo.',
              ),
              backgroundColor: AppColors.warning,
            ),
          );
        }
        _goToOnboarding();
        return;
      }

      final success = await AuthLockService.instance.authenticateBiometric();

      if (success) {
        _goToOnboarding();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'No se pudo autenticar. Intenta de nuevo.',
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
      return;
    }

    _goToOnboarding();
  }

  void _goToOnboarding() {
    Navigator.pushReplacementNamed(context, '/onboarding');
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.splashGradient,
        ),
        child: Stack(
          children: [
            // Destellos radiales premium
            ...AppTheme.premiumBackgroundEffects(),
            SafeArea(
              child: Center(
                child: AnimatedBuilder(
                  animation: _fadeController,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _fadeAnimation.value,
                      child: Transform.scale(
                        scale: _scaleAnimation.value,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Logo con glow teal
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.1),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primaryDark.withValues(alpha: 0.4),
                                    blurRadius: 40,
                                    spreadRadius: 10,
                                  ),
                                ],
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: AppColors.primaryGradient,
                                ),
                                child: const Icon(
                                  Icons.health_and_safety,
                                  size: 60,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 32),
                            
                            // Título con ShaderMask
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [Colors.white, AppColors.secondaryDark],
                              ).createShader(bounds),
                              child: const Text(
                                'HerpesDetect',
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 12),
                            
                            Text(
                              'Detección temprana de lesiones',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white.withValues(alpha: 0.85),
                                letterSpacing: 0.5,
                              ),
                            ),
                            
                            const SizedBox(height: 60),
                            
                            // Indicador de carga animado
                            AnimatedBuilder(
                              animation: _pulseAnimation,
                              builder: (context, child) {
                                return Transform.scale(
                                  scale: _pulseAnimation.value,
                                  child: Container(
                                    width: 60,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(2),
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.primaryDark.withValues(alpha: 0.3),
                                          AppColors.secondaryDark,
                                          AppColors.primaryDark.withValues(alpha: 0.3),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            
                            const SizedBox(height: 16),
                            
                            Text(
                              'Cargando...',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
