import 'dart:io';
import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../services/subscription_service.dart';
import '../services/auth_service.dart';
import '../services/user_profile_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool notificationsEnabled = true;
  final SubscriptionService _subscriptionService = SubscriptionService();
  final AuthService _authService = AuthService();
  final UserProfileService _profileService = UserProfileService();

  @override
  void initState() {
    super.initState();
    _subscriptionService.addListener(_onServiceChanged);
    _authService.addListener(_onServiceChanged);
    _profileService.addListener(_onServiceChanged);
    _profileService.loadProfile();
  }

  @override
  void dispose() {
    _subscriptionService.removeListener(_onServiceChanged);
    _authService.removeListener(_onServiceChanged);
    _profileService.removeListener(_onServiceChanged);
    super.dispose();
  }

  void _onServiceChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final userName = _profileService.nombre;
    final userEmail = _profileService.email;
    final userPhotoUrl = _profileService.photoUrl;
    final isLocalPhoto = _profileService.isLocalPhoto;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.darkGradient,
        ),
        child: Stack(
          children: [
            ...AppTheme.premiumBackgroundEffects(),
            SafeArea(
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
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Expanded(
                          child: Text(
                            'Mi Perfil',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Avatar con borde gradiente índigo
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.primaryGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryDark.withValues(alpha: 0.4),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.cardDark,
                        border: Border.all(color: AppColors.backgroundDark, width: 3),
                        image: userPhotoUrl != null
                            ? DecorationImage(
                                image: isLocalPhoto
                                    ? FileImage(File(userPhotoUrl))
                                    : NetworkImage(userPhotoUrl) as ImageProvider,
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: userPhotoUrl == null
                          ? const Icon(
                              Icons.person,
                              size: 45,
                              color: AppColors.primaryDark,
                            )
                          : null,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    userName,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    userEmail,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Plan Badge
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/subscription'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: _subscriptionService.currentPlanGradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: _subscriptionService.currentPlanAccentColor.withValues(alpha: 0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _subscriptionService.currentPlanIcon,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Plan ${_subscriptionService.currentPlanName}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.white.withValues(alpha: 0.7),
                            size: 12,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Contenido principal
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                              border: Border.all(
                                color: AppColors.glassBorder,
                              ),
                            ),
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  _ProfileTile(
                                    icon: Icons.security_outlined,
                                    title: 'Seguridad',
                                    subtitle: 'Privacidad y acceso',
                                    onTap: () => Navigator.pushNamed(context, '/security'),
                                  ),

                                  _ProfileTile(
                                    icon: Icons.help_outline,
                                    title: 'Ayuda y soporte',
                                    subtitle: 'Guías y contacto',
                                    onTap: () => Navigator.pushNamed(context, '/help-support'),
                                  ),

                                  _ProfileTile(
                                    icon: Icons.privacy_tip_outlined,
                                    title: 'Políticas de privacidad',
                                    subtitle: 'Manejo de información',
                                    onTap: () => Navigator.pushNamed(context, '/privacy-policy'),
                                  ),

                                  _ProfileTile(
                                    icon: Icons.workspace_premium,
                                    title: 'Mi Suscripción',
                                    subtitle: 'Planes y beneficios',
                                    onTap: () => Navigator.pushNamed(context, '/subscription'),
                                    isHighlighted: true,
                                  ),

                                  _ProfileTile(
                                    icon: Icons.edit_outlined,
                                    title: 'Editar perfil',
                                    subtitle: 'Nombre, apellidos y correo',
                                    onTap: () => Navigator.pushNamed(context, '/edit-profile'),
                                  ),

                                  // Switch de notificaciones
                                  Container(
                                    margin: const EdgeInsets.only(top: 8),
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.04),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: AppColors.glassBorder,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceDark,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: const Icon(
                                            Icons.notifications_outlined,
                                            color: AppColors.secondaryDark,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Notificaciones',
                                                style: TextStyle(
                                                  color: AppColors.textPrimary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              Text(
                                                'Activar avisos',
                                                style: TextStyle(
                                                  color: AppColors.textMuted,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Switch(
                                          value: notificationsEnabled,
                                          onChanged: (value) {
                                            setState(() => notificationsEnabled = value);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  value
                                                      ? 'Notificaciones activadas'
                                                      : 'Notificaciones desactivadas',
                                                ),
                                                backgroundColor: AppColors.cardDark,
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 24),

                                  // Botón cerrar sesión
                                  Container(
                                    width: double.infinity,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      gradient: AppColors.destructiveGradient,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                      ),
                                      onPressed: () async {
                                        await _profileService.clearProfile();
                                        await _authService.signOut();
                                        if (context.mounted) {
                                          Navigator.pushNamedAndRemoveUntil(
                                            context,
                                            '/login',
                                            (route) => false,
                                          );
                                        }
                                      },
                                      icon: const Icon(Icons.logout, color: Colors.white),
                                      label: const Text(
                                        'Cerrar sesión',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isHighlighted;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: isHighlighted
                ? LinearGradient(
                    colors: [
                      AppColors.primaryDark.withValues(alpha: 0.2),
                      AppColors.primaryDark.withValues(alpha: 0.05),
                    ],
                  )
                : null,
            color: isHighlighted ? null : Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isHighlighted
                  ? AppColors.primaryDark.withValues(alpha: 0.5)
                  : AppColors.glassBorder,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: isHighlighted ? AppColors.primaryGradient : null,
                  color: isHighlighted ? null : AppColors.surfaceDark,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isHighlighted ? Colors.white : AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: isHighlighted
                    ? AppColors.primaryDark
                    : AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
