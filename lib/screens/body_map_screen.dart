import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme/app_colors.dart';

class BodyMapScreen extends StatefulWidget {
  const BodyMapScreen({super.key});

  @override
  State<BodyMapScreen> createState() => _BodyMapScreenState();
}

class _BodyMapScreenState extends State<BodyMapScreen> {
  String? _selectedZone;

  final List<_BodyZone> _zones = [
    _BodyZone(
      icon: Icons.face_retouching_natural_outlined,
      label: 'Cabeza / rostro',
      color: AppColors.zoneHead,
      description: 'Frente, mejillas, mentón, cuero cabelludo',
    ),
    _BodyZone(
      icon: Icons.accessibility_new_rounded,
      label: 'Cuello / hombros',
      color: AppColors.zoneNeck,
      description: 'Zona cervical y área superior del trunco',
    ),
    _BodyZone(
      icon: Icons.monitor_heart_outlined,
      label: 'Tórax / pecho',
      color: AppColors.zoneChest,
      description: 'Pecho, costillas, zona mamaria',
    ),
    _BodyZone(
      icon: Icons.self_improvement_outlined,
      label: 'Espalda',
      color: AppColors.zoneBack,
      description: 'Espalda alta, media y zona vertebral',
    ),
    _BodyZone(
      icon: Icons.back_hand_outlined,
      label: 'Brazos / manos',
      color: AppColors.zoneArms,
      description: 'Brazos, antebrazos, manos y dedos',
    ),
    _BodyZone(
      icon: Icons.directions_walk_outlined,
      label: 'Piernas / pies',
      color: AppColors.zoneLegs,
      description: 'Muslos, pantorrillas, pies y dedos',
    ),
    _BodyZone(
      icon: Icons.airline_seat_legroom_normal_outlined,
      label: 'Zona lumbar / cadera',
      color: AppColors.zoneLumbar,
      description: 'Espalda baja, caderas, glúteos',
    ),
    _BodyZone(
      icon: Icons.privacy_tip_outlined,
      label: 'Zona genital / inguinal',
      color: AppColors.zoneGenital,
      description: 'Área íntima y pliegues inguinales',
    ),
    _BodyZone(
      icon: Icons.more_horiz,
      label: 'Otra zona',
      color: AppColors.zoneOther,
      description: 'Localización no listada',
    ),
  ];

  void _selectZone(String zone) {
    setState(() => _selectedZone = zone);
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        Navigator.pop(context, zone);
      }
    });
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
                        'Mapa corporal',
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
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.accent.withValues(alpha: 0.3),
                                  AppColors.primary.withValues(alpha: 0.2),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.accent.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    gradient: AppColors.accentGradient,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.person_outline,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                const Text(
                                  'Selecciona la zona afectada',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Toca la zona del cuerpo donde se encuentran las lesiones',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Body zones grid
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.15,
                        ),
                        itemCount: _zones.length,
                        itemBuilder: (context, index) {
                          final zone = _zones[index];
                          final isSelected = _selectedZone == zone.label;
                          return _BodyZoneCard(
                            zone: zone,
                            isSelected: isSelected,
                            onTap: () => _selectZone(zone.label),
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // Info note
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.info.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.info.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, color: AppColors.info, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Si hay múltiples áreas, selecciona la principal. Menciona las demás en la consulta médica.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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

class _BodyZone {
  final IconData icon;
  final String label;
  final Color color;
  final String description;

  const _BodyZone({
    required this.icon,
    required this.label,
    required this.color,
    required this.description,
  });
}

class _BodyZoneCard extends StatefulWidget {
  final _BodyZone zone;
  final bool isSelected;
  final VoidCallback onTap;

  const _BodyZoneCard({
    required this.zone,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_BodyZoneCard> createState() => _BodyZoneCardState();
}

class _BodyZoneCardState extends State<_BodyZoneCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: widget.isSelected 
                    ? widget.zone.color.withValues(alpha: 0.2)
                    : Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: widget.isSelected
                      ? widget.zone.color
                      : Colors.white.withValues(alpha: 0.1),
                  width: widget.isSelected ? 2 : 1,
                ),
                boxShadow: widget.isSelected
                    ? [
                        BoxShadow(
                          color: widget.zone.color.withValues(alpha: 0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: widget.isSelected
                          ? LinearGradient(
                              colors: [
                                widget.zone.color,
                                widget.zone.color.withValues(alpha: 0.7),
                              ],
                            )
                          : null,
                      color: widget.isSelected
                          ? null
                          : widget.zone.color.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.zone.icon,
                      color: widget.isSelected ? Colors.white : widget.zone.color,
                      size: 26,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.zone.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: widget.isSelected ? FontWeight.bold : FontWeight.w600,
                    ),
                  ),
                  if (widget.isSelected) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: widget.zone.color,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Seleccionado',
                          style: TextStyle(
                            color: widget.zone.color,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class AnimatedBuilder extends AnimatedWidget {
  final TransitionBuilder builder;
  final Widget? child;

  const AnimatedBuilder({
    super.key,
    required Animation<double> animation,
    required this.builder,
    this.child,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) {
    return builder(context, child);
  }
}
