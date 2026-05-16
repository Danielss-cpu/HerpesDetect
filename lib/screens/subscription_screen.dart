import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme/app_colors.dart';
import '../services/subscription_service.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen>
    with SingleTickerProviderStateMixin {
  late int _selectedPlan;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final SubscriptionService _subscriptionService = SubscriptionService();

  final List<SubscriptionPlan> _plans = [
    SubscriptionPlan(
      name: 'Básico',
      price: 0,
      priceLabel: 'Gratis',
      period: '',
      icon: Icons.star_outline,
      features: [
        'Hasta 3 análisis mensuales',
        'Historial básico (15 días)',
        'Soporte por email',
        'Guías educativas básicas',
      ],
      gradient: AppColors.planFreeGradient,
      accentColor: AppColors.planFreeAccent,
    ),
    SubscriptionPlan(
      name: 'Plus',
      price: 149,
      priceLabel: '\$149',
      period: 'MXN/mes',
      icon: Icons.workspace_premium,
      isPopular: true,
      features: [
        'Hasta 15 análisis mensuales',
        'Historial completo ilimitado',
        'Soporte prioritario 24/7',
        'Recordatorios personalizados',
        'Reportes detallados',
        'Biblioteca educativa completa',
      ],
      gradient: AppColors.planPlusGradient,
      accentColor: AppColors.accent,
    ),
    SubscriptionPlan(
      name: 'Pro',
      price: 249,
      priceLabel: '\$249',
      period: 'MXN/mes',
      icon: Icons.diamond_outlined,
      features: [
        'Análisis ilimitados',
        'Historial completo + exportar',
        'Soporte con especialistas 24/7',
        'Seguimiento médico avanzado',
        'Acceso anticipado a funciones',
        'Consultas con profesionales',
        'API para integraciones',
        'Sin publicidad',
      ],
      gradient: AppColors.planProGradient,
      accentColor: AppColors.planProAccent,
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Iniciar con el siguiente plan disponible seleccionado, o el actual si es Pro
    _selectedPlan = _subscriptionService.currentPlanIndex < 2 
        ? _subscriptionService.currentPlanIndex + 1 
        : 2;
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();

    // Escuchar cambios en el servicio
    _subscriptionService.addListener(_onSubscriptionChanged);
  }

  void _onSubscriptionChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _subscriptionService.removeListener(_onSubscriptionChanged);
    _animationController.dispose();
    super.dispose();
  }

  void _selectPlan(int index) {
    setState(() => _selectedPlan = index);
  }

  void _subscribeToPlan() {
    final plan = _plans[_selectedPlan];
    final currentPlanIndex = _subscriptionService.currentPlanIndex;

    // Si es el plan actual, no hacer nada
    if (_selectedPlan == currentPlanIndex) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Ya tienes este plan activo'),
          backgroundColor: AppColors.info,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    // Si es un downgrade, no permitir
    if (_selectedPlan < currentPlanIndex) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('No puedes cambiar a un plan inferior'),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    // Mostrar diálogo de confirmación para upgrade
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.rocket_launch, color: plan.accentColor),
            const SizedBox(width: 12),
            const Text(
              '¡Mejorar plan!',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¿Deseas mejorar al plan ${plan.name}?',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 16),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: plan.accentColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: plan.accentColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(plan.icon, color: plan.accentColor),
                  const SizedBox(width: 12),
                  Text(
                    '${plan.priceLabel} ${plan.period}',
                    style: TextStyle(
                      color: plan.accentColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancelar',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: plan.gradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextButton(
              onPressed: () {
                Navigator.pop(context);
                // Simular la compra actualizando el servicio
                _subscriptionService.upgradeToPlanByIndex(_selectedPlan);
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Icons.check_circle, color: Colors.white),
                        const SizedBox(width: 10),
                        Text('¡Ahora tienes el plan ${plan.name}!'),
                      ],
                    ),
                    backgroundColor: AppColors.success,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
              child: const Text(
                'Confirmar',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.darkGradient,
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                // Header
                _buildHeader(),

                const SizedBox(height: 8),

                // Current plan indicator
                _buildCurrentPlanBadge(),

                const SizedBox(height: 16),

                // Título y subtítulo
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const Text(
                        'Mejora tu plan',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Desbloquea más funciones y mejora tu experiencia',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Plans Cards
                Expanded(
                  child: _buildPlansCarousel(),
                ),

                // Subscribe Button
                _buildSubscribeButton(),

                const SizedBox(height: 16),

                // Terms text
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Al suscribirte aceptas nuestros términos y condiciones. Puedes cancelar en cualquier momento.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 11,
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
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
              'Suscripciones',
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
    );
  }

  Widget _buildCurrentPlanBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: _subscriptionService.currentPlanGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _subscriptionService.currentPlanIcon,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            'Tu plan actual: ${_subscriptionService.currentPlanName}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlansCarousel() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _plans.length,
      itemBuilder: (context, index) {
        final plan = _plans[index];
        final isSelected = _selectedPlan == index;
        final isCurrentPlan = _subscriptionService.isPlanCurrent(index);
        final canUpgrade = _subscriptionService.canUpgradeTo(index);
        
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.9, end: isSelected ? 1.0 : 0.9),
          duration: const Duration(milliseconds: 300),
          builder: (context, scale, child) {
            return Transform.scale(
              scale: scale,
              child: _buildPlanCard(plan, index, isSelected, isCurrentPlan, canUpgrade),
            );
          },
        );
      },
    );
  }

  Widget _buildPlanCard(SubscriptionPlan plan, int index, bool isSelected, bool isCurrentPlan, bool canUpgrade) {
    return GestureDetector(
      onTap: () => _selectPlan(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 280,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                gradient: isSelected || isCurrentPlan
                    ? plan.gradient
                    : LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.15),
                          Colors.white.withValues(alpha: 0.05),
                        ],
                      ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isCurrentPlan
                      ? AppColors.success.withValues(alpha: 0.8)
                      : isSelected
                          ? plan.accentColor.withValues(alpha: 0.8)
                          : Colors.white.withValues(alpha: 0.2),
                  width: isCurrentPlan || isSelected ? 2 : 1,
                ),
                boxShadow: isSelected || isCurrentPlan
                    ? [
                        BoxShadow(
                          color: isCurrentPlan 
                              ? AppColors.success.withValues(alpha: 0.3)
                              : plan.accentColor.withValues(alpha: 0.4),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: Stack(
                children: [
                  // Current plan badge
                  if (isCurrentPlan)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle, color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Plan actual',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Popular badge (only for non-current plans)
                  if (plan.isPopular && !isCurrentPlan)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppColors.popularGradient,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.popularGold.withValues(alpha: 0.4),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.star, color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Más popular',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Content
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Spacer for badges
                        SizedBox(height: isCurrentPlan || plan.isPopular ? 24 : 0),

                        // Icon
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            plan.icon,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Plan name
                        Text(
                          plan.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Price
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              plan.priceLabel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (plan.period.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6, left: 4),
                                child: Text(
                                  plan.period,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Divider
                        Container(
                          height: 1,
                          color: Colors.white.withValues(alpha: 0.2),
                        ),

                        const SizedBox(height: 16),

                        // Features
                        Expanded(
                          child: ListView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: plan.features.length,
                            itemBuilder: (context, idx) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: isSelected || isCurrentPlan
                                          ? Colors.white
                                          : plan.accentColor,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        plan.features[idx],
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.9),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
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
      ),
    );
  }

  Widget _buildSubscribeButton() {
    final selectedPlan = _plans[_selectedPlan];
    final isCurrentPlan = _subscriptionService.isPlanCurrent(_selectedPlan);
    final canUpgrade = _subscriptionService.canUpgradeTo(_selectedPlan);
    
    String buttonText;
    IconData buttonIcon;
    LinearGradient buttonGradient;
    bool enabled;

    if (isCurrentPlan) {
      buttonText = 'Tu plan actual';
      buttonIcon = Icons.check_circle;
      buttonGradient = LinearGradient(
        colors: [
          AppColors.success.withValues(alpha: 0.6),
          AppColors.success.withValues(alpha: 0.4),
        ],
      );
      enabled = false;
    } else if (canUpgrade) {
      buttonText = 'Mejorar a ${selectedPlan.name}';
      buttonIcon = Icons.rocket_launch;
      buttonGradient = selectedPlan.gradient;
      enabled = true;
    } else {
      buttonText = 'Ya tienes un plan superior';
      buttonIcon = Icons.info_outline;
      buttonGradient = LinearGradient(
        colors: [
          Colors.grey.withValues(alpha: 0.6),
          Colors.grey.withValues(alpha: 0.4),
        ],
      );
      enabled = false;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: buttonGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: enabled ? [
            BoxShadow(
              color: selectedPlan.accentColor.withValues(alpha: 0.4),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ] : null,
        ),
        child: ElevatedButton(
          onPressed: enabled ? _subscribeToPlan : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(buttonIcon, color: Colors.white.withValues(alpha: enabled ? 1.0 : 0.7)),
              const SizedBox(width: 10),
              Text(
                buttonText,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: enabled ? 1.0 : 0.7),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SubscriptionPlan {
  final String name;
  final int price;
  final String priceLabel;
  final String period;
  final IconData icon;
  final List<String> features;
  final LinearGradient gradient;
  final Color accentColor;
  final bool isPopular;

  SubscriptionPlan({
    required this.name,
    required this.price,
    required this.priceLabel,
    required this.period,
    required this.icon,
    required this.features,
    required this.gradient,
    required this.accentColor,
    this.isPopular = false,
  });
}
