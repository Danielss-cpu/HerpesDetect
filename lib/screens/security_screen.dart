import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme/app_colors.dart';
import '../services/auth_lock_service.dart';
import '../services/email_otp_service.dart';
import 'lock_pin_screen.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  bool pinEnabled = false;
  bool biometricsEnabled = false;
  bool twoFactorEnabled = false;
  bool _isLoading = true;
  final EmailOtpService _otpService = EmailOtpService();

  @override
  void initState() {
    super.initState();
    _loadStates();
  }

  Future<void> _loadStates() async {
    final pin = await AuthLockService.instance.getPin();
    final bio = await AuthLockService.instance.isBiometricEnabled();
    final twoFa = await _otpService.is2FAEnabled();

    setState(() {
      pinEnabled = pin != null;
      biometricsEnabled = bio;
      twoFactorEnabled = twoFa;
      _isLoading = false;
    });
  }

  Future<void> _togglePin(bool value) async {
    if (value == true) {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const LockPinScreen(isCreatingPin: true),
        ),
      );

      if (result == true && mounted) {
        setState(() => pinEnabled = true);
        _showSnackBar('PIN de acceso guardado', AppColors.success);
      } else {
        setState(() => pinEnabled = false);
      }
    } else {
      await AuthLockService.instance.clearPin();
      setState(() => pinEnabled = false);
      if (mounted) _showSnackBar('PIN de acceso eliminado', AppColors.info);
    }
  }

  Future<void> _toggleBiometric(bool value) async {
    if (value == true) {
      final canUse = await AuthLockService.instance.canUseBiometrics();
      if (!canUse) {
        setState(() => biometricsEnabled = false);
        if (mounted) {
          _showSnackBar('Tu dispositivo no tiene biometría configurada', AppColors.warning);
        }
        return;
      }

      final success = await AuthLockService.instance.authenticateBiometric();

      if (success) {
        setState(() => biometricsEnabled = true);
        await AuthLockService.instance.setBiometricEnabled(true);
        if (mounted) _showSnackBar('Bloqueo biométrico activado', AppColors.success);
      } else {
        setState(() => biometricsEnabled = false);
        await AuthLockService.instance.setBiometricEnabled(false);
        if (mounted) _showSnackBar('No se pudo activar', AppColors.error);
      }
    } else {
      setState(() => biometricsEnabled = false);
      await AuthLockService.instance.setBiometricEnabled(false);
      if (mounted) _showSnackBar('Bloqueo biométrico desactivado', AppColors.info);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _toggleTwoFactor(bool value) async {
    if (value) {
      // Activar 2FA: enviar OTP de prueba para confirmar
      setState(() => _isLoading = true);
      try {
        await _otpService.toggle2FA(true);
        setState(() {
          twoFactorEnabled = true;
          _isLoading = false;
        });
        if (mounted) {
          _showSnackBar(
            'Verificación por email activada ✓',
            AppColors.success,
          );
        }
      } catch (e) {
        setState(() {
          twoFactorEnabled = false;
          _isLoading = false;
        });
        if (mounted) {
          _showSnackBar(
            'Error al activar verificación',
            AppColors.error,
          );
        }
      }
    } else {
      await _otpService.toggle2FA(false);
      setState(() => twoFactorEnabled = false);
      if (mounted) {
        _showSnackBar(
          'Verificación por email desactivada',
          AppColors.info,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.darkGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Seguridad',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Header card
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [AppColors.sectionIndigo, AppColors.sectionIndigo.withValues(alpha: 0.7)],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(
                                    Icons.shield_outlined,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Protección de la app',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'Configura cómo proteger tu acceso',
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.7),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      if (_isLoading)
                        const CircularProgressIndicator(color: AppColors.accent)
                      else ...[
                        // PIN option
                        _SecurityOption(
                          icon: Icons.pin_outlined,
                          title: 'Bloquear con PIN',
                          subtitle: 'Solicitar un PIN al abrir la app',
                          value: pinEnabled,
                          onChanged: _togglePin,
                          color: AppColors.sectionIndigo,
                        ),

                        const SizedBox(height: 14),

                        // Biometric option
                        _SecurityOption(
                          icon: Icons.fingerprint,
                          title: 'Bloqueo biométrico',
                          subtitle: 'Usar huella o rostro',
                          value: biometricsEnabled,
                          onChanged: _toggleBiometric,
                          color: AppColors.sectionEmerald,
                        ),

                        const SizedBox(height: 14),

                        // 2FA Email option
                        _SecurityOption(
                          icon: Icons.email_outlined,
                          title: 'Verificación por email (2FA)',
                          subtitle: 'Código OTP al iniciar sesión',
                          value: twoFactorEnabled,
                          onChanged: _toggleTwoFactor,
                          color: AppColors.sectionAmber,
                        ),

                        const SizedBox(height: 24),

                        // Security info
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.info.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.info.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline, color: AppColors.info),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'La protección se ejecuta localmente en tu dispositivo.',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Security tips
                        _SecurityTip(
                          icon: Icons.verified_user_outlined,
                          text: 'Usa un PIN que no sea fácil de adivinar',
                        ),
                        _SecurityTip(
                          icon: Icons.update,
                          text: 'Cambia tu PIN periódicamente',
                        ),
                        _SecurityTip(
                          icon: Icons.no_accounts_outlined,
                          text: 'No compartas tu PIN con nadie',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecurityOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color color;

  const _SecurityOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: value ? color.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.1),
          width: value ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: value
                  ? LinearGradient(colors: [color, color.withValues(alpha: 0.7)])
                  : null,
              color: value ? null : Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: color,
          ),
        ],
      ),
    );
  }
}

class _SecurityTip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SecurityTip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: AppColors.accent, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
