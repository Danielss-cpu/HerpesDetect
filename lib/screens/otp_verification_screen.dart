import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui';
import '../theme/app_colors.dart';
import '../services/email_otp_service.dart';
import '../services/auth_service.dart';

/// Pantalla de verificación de código OTP para 2FA
class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen>
    with TickerProviderStateMixin {
  final EmailOtpService _otpService = EmailOtpService();
  final AuthService _authService = AuthService();
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  bool _isLoading = false;
  bool _isSending = false;
  bool _otpSent = false;
  String? _errorMessage;
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;
  Timer? _expirationTimer;
  int _expirationSeconds = 300; // 5 minutos

  late AnimationController _fadeController;
  late AnimationController _shakeController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );

    _fadeController.forward();
    _sendOtp();
  }

  @override
  void dispose() {
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    _fadeController.dispose();
    _shakeController.dispose();
    _cooldownTimer?.cancel();
    _expirationTimer?.cancel();
    super.dispose();
  }

  /// Enviar OTP al correo del usuario
  Future<void> _sendOtp() async {
    setState(() {
      _isSending = true;
      _errorMessage = null;
    });

    try {
      await _otpService.sendOtp();
      if (mounted) {
        setState(() {
          _otpSent = true;
          _isSending = false;
          _expirationSeconds = 300;
        });
        _startExpirationTimer();
        _startCooldownTimer();
        _clearFields();
      }
    } on OtpException catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.message;
          _isSending = false;
        });
        // Revisar cooldown restante
        final remaining = await _otpService.getCooldownRemaining();
        if (remaining > 0) {
          setState(() => _cooldownSeconds = remaining);
          _startCooldownTimer();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error al enviar el código. Intenta de nuevo.';
          _isSending = false;
        });
      }
    }
  }

  /// Timer de expiración del OTP
  void _startExpirationTimer() {
    _expirationTimer?.cancel();
    _expirationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_expirationSeconds > 0) {
            _expirationSeconds--;
          } else {
            timer.cancel();
          }
        });
      } else {
        timer.cancel();
      }
    });
  }

  /// Timer de cooldown para reenvío
  void _startCooldownTimer() {
    _cooldownSeconds = 60;
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_cooldownSeconds > 0) {
            _cooldownSeconds--;
          } else {
            timer.cancel();
          }
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _clearFields() {
    for (var c in _controllers) {
      c.clear();
    }
    if (_focusNodes.isNotEmpty) {
      _focusNodes[0].requestFocus();
    }
  }

  /// Verificar el código ingresado
  Future<void> _verifyOtp() async {
    final code = _controllers.map((c) => c.text).join();
    if (code.length != 6) {
      setState(() => _errorMessage = 'Ingresa los 6 dígitos del código.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final isValid = await _otpService.verifyOtp(code);
      if (isValid && mounted) {
        // Verificación exitosa: ir al Home
        Navigator.pushReplacementNamed(context, '/home');
      }
    } on OtpException catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.message;
          _isLoading = false;
        });
        _shakeController.forward(from: 0);
        _clearFields();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error al verificar el código.';
          _isLoading = false;
        });
      }
    }
  }

  /// Manejar input en los campos OTP
  void _onChanged(String value, int index) {
    if (value.length == 1 && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }

    // Auto-verificar cuando se llenen los 6 dígitos
    final code = _controllers.map((c) => c.text).join();
    if (code.length == 6) {
      _verifyOtp();
    }
  }

  /// Manejar tecla de borrar
  void _onKeyEvent(KeyEvent event, int index) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _focusNodes[index - 1].requestFocus();
      _controllers[index - 1].clear();
    }
  }

  /// Cancelar verificación y cerrar sesión
  Future<void> _cancelAndSignOut() async {
    await _authService.signOut();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final email = _authService.userEmail;
    // Ofuscar el email: d****e@gmail.com
    final maskedEmail = _maskEmail(email);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Ícono animado de seguridad
                    _buildSecurityIcon(),
                    const SizedBox(height: 32),

                    // Título
                    const Text(
                      'Verificación de Seguridad',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Subtítulo
                    Text(
                      _otpSent
                          ? 'Hemos enviado un código de 6 dígitos a'
                          : 'Enviando código de verificación...',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 15,
                      ),
                    ),
                    if (_otpSent) ...[
                      const SizedBox(height: 4),
                      Text(
                        maskedEmail,
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],

                    const SizedBox(height: 36),

                    // Campos OTP
                    AnimatedBuilder(
                      animation: _shakeAnimation,
                      builder: (context, child) {
                        final dx = _shakeAnimation.value *
                            10 *
                            ((_shakeController.value * 4).floor().isEven
                                ? 1
                                : -1);
                        return Transform.translate(
                          offset: Offset(dx, 0),
                          child: child,
                        );
                      },
                      child: _buildOtpFields(),
                    ),

                    const SizedBox(height: 16),

                    // Timer de expiración
                    if (_otpSent && _expirationSeconds > 0)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            color: _expirationSeconds < 60
                                ? AppColors.warning
                                : AppColors.textMuted,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Expira en ${_formatTime(_expirationSeconds)}',
                            style: TextStyle(
                              color: _expirationSeconds < 60
                                  ? AppColors.warning
                                  : AppColors.textMuted,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),

                    if (_expirationSeconds == 0)
                      const Text(
                        'El código ha expirado. Solicita uno nuevo.',
                        style: TextStyle(color: AppColors.error, fontSize: 14),
                      ),

                    // Error
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline,
                                color: AppColors.error, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(
                                    color: AppColors.error, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 28),

                    // Botón verificar
                    _buildVerifyButton(),

                    const SizedBox(height: 16),

                    // Reenviar código
                    _buildResendButton(),

                    const SizedBox(height: 24),

                    // Cancelar
                    TextButton(
                      onPressed: _cancelAndSignOut,
                      child: const Text(
                        'Cancelar e iniciar con otra cuenta',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSecurityIcon() {
    return Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.accentGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.3),
            blurRadius: 24,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Icon(
        Icons.shield_outlined,
        color: Colors.white,
        size: 42,
      ),
    );
  }

  Widget _buildOtpFields() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(6, (i) {
        return Container(
          width: 48,
          height: 58,
          margin: EdgeInsets.only(
            left: i == 3 ? 16 : (i == 0 ? 0 : 6),
            right: i == 5 ? 0 : 6,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.glassBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _controllers[i].text.isNotEmpty
                        ? AppColors.accent.withValues(alpha: 0.6)
                        : AppColors.glassBorder,
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: KeyboardListener(
                  focusNode: FocusNode(),
                  onKeyEvent: (event) => _onKeyEvent(event, i),
                  child: TextField(
                    controller: _controllers[i],
                    focusNode: _focusNodes[i],
                    textAlign: TextAlign.center,
                    maxLength: 1,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: const InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (v) => _onChanged(v, i),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildVerifyButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: _isLoading ? null : AppColors.accentGradient,
          color: _isLoading ? AppColors.cardDark : null,
          borderRadius: BorderRadius.circular(16),
          boxShadow: _isLoading
              ? null
              : [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: ElevatedButton(
          onPressed: _isLoading ? null : _verifyOtp,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.textPrimary,
                  ),
                )
              : const Text(
                  'Verificar Código',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildResendButton() {
    final canResend = _cooldownSeconds == 0 && !_isSending;

    return TextButton.icon(
      onPressed: canResend ? _sendOtp : null,
      icon: _isSending
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.accent,
              ),
            )
          : Icon(
              Icons.refresh,
              color: canResend ? AppColors.accent : AppColors.textMuted,
              size: 20,
            ),
      label: Text(
        _isSending
            ? 'Enviando...'
            : canResend
                ? 'Reenviar código'
                : 'Reenviar en ${_cooldownSeconds}s',
        style: TextStyle(
          color: canResend ? AppColors.accent : AppColors.textMuted,
          fontSize: 14,
        ),
      ),
    );
  }

  String _maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final name = parts[0];
    final domain = parts[1];
    if (name.length <= 2) return email;
    return '${name[0]}${'*' * (name.length - 2)}${name[name.length - 1]}@$domain';
  }
}
