import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme/app_colors.dart';

class EducationLibraryScreen extends StatefulWidget {
  const EducationLibraryScreen({super.key});

  @override
  State<EducationLibraryScreen> createState() => _EducationLibraryScreenState();
}

class _EducationLibraryScreenState extends State<EducationLibraryScreen> {
  int _selectedIndex = 0;

  final List<_Disease> _diseases = [
    _Disease(
      title: 'Herpes zóster',
      subtitle: '"Culebrilla" – reactivación del virus de la varicela',
      icon: Icons.healing,
      color: AppColors.sectionViolet,
      points: [
        'Reactivación del virus varicela-zóster',
        'Ampollas dolorosas en una banda de la piel',
        'Más frecuente en mayores de 50 años',
        'Dolor tipo quemadura o piquetes',
      ],
      warning: 'Lesiones en la cara o cerca de los ojos requieren valoración urgente.',
    ),
    _Disease(
      title: 'Herpes simple',
      subtitle: 'Ampollas recurrentes en labios o zona genital',
      icon: Icons.favorite_border,
      color: AppColors.sectionRose,
      points: [
        'Virus herpes simple tipo 1 (labial) o tipo 2 (genital)',
        'Ampollas pequeñas y dolorosas que reaparecen',
        'Desencadenado por estrés, fiebre o sol',
        'Contagioso cuando hay lesiones activas',
      ],
      warning: 'Evita el contacto directo con las lesiones y mantén buena higiene.',
    ),
    _Disease(
      title: 'Dermatitis de contacto',
      subtitle: 'Inflamación por irritantes o alergias',
      icon: Icons.water_drop_outlined,
      color: AppColors.sectionBlue,
      points: [
        'Contacto con jabones, químicos, metales o perfumes',
        'Enrojecimiento, picor y descamación',
        'Mejora al evitar la sustancia causante',
      ],
      warning: 'Si es intensa o recurrente, acude al médico para identificar la causa.',
    ),
    _Disease(
      title: 'Eccema / Dermatitis atópica',
      subtitle: 'Piel seca, con picor y brotes recurrentes',
      icon: Icons.spa_outlined,
      color: AppColors.sectionEmerald,
      points: [
        'Enfermedad inflamatoria crónica de la piel',
        'Manchas rojas, sequedad y picor intenso',
        'Común en pliegues: codos, rodillas, cuello',
        'Antecedentes de alergias',
      ],
      warning: 'Control incluye hidratación diaria y evitar irritantes.',
    ),
    _Disease(
      title: 'Psoriasis',
      subtitle: 'Placas rojas con escamas blancas',
      icon: Icons.layers_outlined,
      color: AppColors.sectionAmber,
      points: [
        'Acelera la renovación de la piel',
        'Placas rojas con escamas blanquecinas',
        'Común en codos, rodillas y cuero cabelludo',
        'No es contagiosa',
      ],
      warning: 'Requiere seguimiento médico, puede asociarse a otros problemas.',
    ),
  ];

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
                        'Biblioteca médica',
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

              // Chips de navegación
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _diseases.length,
                  itemBuilder: (context, index) {
                    final isSelected = _selectedIndex == index;
                    final disease = _diseases[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedIndex = index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? LinearGradient(
                                    colors: [disease.color, disease.color.withValues(alpha: 0.7)],
                                  )
                                : null,
                            color: isSelected ? null : Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: isSelected
                                  ? disease.color.withValues(alpha: 0.5)
                                  : Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Text(
                            disease.title.split(' ').first,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Contenido
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Card principal
                      _DiseaseCard(disease: _diseases[_selectedIndex]),

                      const SizedBox(height: 20),

                      // Disclaimer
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
                                'Esta información es educativa. No establece diagnósticos ni reemplaza la valoración médica.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12,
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

class _Disease {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<String> points;
  final String warning;

  const _Disease({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.points,
    required this.warning,
  });
}

class _DiseaseCard extends StatelessWidget {
  final _Disease disease;

  const _DiseaseCard({required this.disease});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: disease.color.withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [disease.color, disease.color.withValues(alpha: 0.7)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: disease.color.withValues(alpha: 0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Icon(disease.icon, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          disease.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          disease.subtitle,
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

              const SizedBox(height: 20),

              // Puntos
              ...disease.points.map((point) => _PointItem(text: point, color: disease.color)),

              const SizedBox(height: 16),

              // Warning
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.warning.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.warning,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        disease.warning,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 13,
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
    );
  }
}

class _PointItem extends StatelessWidget {
  final String text;
  final Color color;

  const _PointItem({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withValues(alpha: 0.6)],
              ),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
