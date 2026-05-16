import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../services/user_profile_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final UserProfileService _profileService = UserProfileService();
  String _query = '';
  late AnimationController _staggerController;

  final List<_HomeItem> _items = const [
    _HomeItem(
      icon: Icons.document_scanner_outlined,
      title: "Análisis visual",
      subtitle: "Analiza lesiones con inteligencia artificial",
      routeName: '/pre-analysis',
      gradient: AppColors.categoryAnalysis,
    ),
    _HomeItem(
      icon: Icons.medication_outlined,
      title: "Medicamentos",
      subtitle: "Información y recomendaciones",
      routeName: '/medications',
      gradient: AppColors.categoryMedications,
    ),
    _HomeItem(
      icon: Icons.healing_outlined,
      title: "Tratamientos",
      subtitle: "Guías e indicaciones médicas",
      routeName: '/treatments',
      gradient: AppColors.categoryTreatments,
    ),
    _HomeItem(
      icon: Icons.history_outlined,
      title: "Historial",
      subtitle: "Consulta análisis anteriores",
      routeName: '/history',
      gradient: AppColors.categoryHistory,
    ),
    _HomeItem(
      icon: Icons.insights_outlined,
      title: "Seguimiento",
      subtitle: "Evolución de tus análisis",
      routeName: '/progress',
      gradient: AppColors.categoryProgress,
    ),
    _HomeItem(
      icon: Icons.auto_stories_outlined,
      title: "Biblioteca",
      subtitle: "Aprende sobre herpes zóster",
      routeName: '/education',
      gradient: AppColors.categoryEducation,
    ),
    _HomeItem(
      icon: Icons.menu_book_outlined,
      title: "Glosario médico",
      subtitle: "Términos y definiciones",
      routeName: '/glossary',
      gradient: AppColors.categoryGlossary,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _staggerController.dispose();
    super.dispose();
  }

  List<_HomeItem> get _filteredItems {
    if (_query.trim().isEmpty) return _items;
    final q = _query.toLowerCase();
    return _items.where((item) {
      return item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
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
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hola, ${_profileService.nombre} 👋',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'HerpesDetect',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/profile'),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryDark.withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.person_outline,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Barra de búsqueda
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.glassBorder,
                            ),
                          ),
                          child: TextField(
                            controller: _searchController,
                            style: const TextStyle(color: AppColors.textPrimary),
                            onChanged: (value) => setState(() => _query = value),
                            decoration: InputDecoration(
                              hintText: 'Buscar funciones...',
                              hintStyle: TextStyle(
                                color: AppColors.textMuted,
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                color: AppColors.textMuted,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Lista de opciones
                  Expanded(
                    child: _filteredItems.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.search_off,
                                  size: 48,
                                  color: AppColors.textMuted,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No se encontraron resultados',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: _filteredItems.length,
                            itemBuilder: (context, index) {
                              final item = _filteredItems[index];
                              return AnimatedBuilder(
                                animation: _staggerController,
                                builder: (context, child) {
                                  final delay = index * 0.1;
                                  final start = delay.clamp(0.0, 1.0);
                                  final end = (delay + 0.4).clamp(0.0, 1.0);
                                  
                                  final animation = Tween<double>(
                                    begin: 0.0,
                                    end: 1.0,
                                  ).animate(
                                    CurvedAnimation(
                                      parent: _staggerController,
                                      curve: Interval(start, end, curve: Curves.easeOut),
                                    ),
                                  );

                                  return FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0, 0.3),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: _HomeCard(
                                        item: item,
                                        onTap: () {
                                          Navigator.pushNamed(context, item.routeName);
                                        },
                                      ),
                                    ),
                                  );
                                },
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
    );
  }
}

class _HomeItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final String routeName;
  final LinearGradient gradient;

  const _HomeItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.routeName,
    required this.gradient,
  });
}

class _HomeCard extends StatelessWidget {
  final _HomeItem item;
  final VoidCallback onTap;

  const _HomeCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.glassBorder,
                ),
              ),
              child: Row(
                children: [
                  // Icono con gradiente
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: item.gradient,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: item.gradient.colors.first.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      item.icon,
                      size: 28,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Texto
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.subtitle,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Flecha
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: AppColors.textMuted,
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
}
