import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme/app_colors.dart';

class MedicalGlossaryScreen extends StatefulWidget {
  const MedicalGlossaryScreen({super.key});

  @override
  State<MedicalGlossaryScreen> createState() => _MedicalGlossaryScreenState();
}

class _MedicalGlossaryScreenState extends State<MedicalGlossaryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  int? _expandedIndex;

  final List<_GlossaryItem> _items = [
    _GlossaryItem(
      term: 'Vesícula',
      definition: 'Lesión pequeña llena de líquido claro, similar a una "bolita de agua" sobre la piel.',
      category: 'Lesiones',
      icon: Icons.water_drop_outlined,
      color: AppColors.sectionBlue,
    ),
    _GlossaryItem(
      term: 'Ampolla',
      definition: 'Lesión más grande que una vesícula, llena de líquido, que puede romperse y formar costras.',
      category: 'Lesiones',
      icon: Icons.lens_blur,
      color: AppColors.sectionBlue,
    ),
    _GlossaryItem(
      term: 'Costra',
      definition: 'Capa seca que se forma sobre la piel cuando se seca el líquido de una herida o ampolla.',
      category: 'Lesiones',
      icon: Icons.texture,
      color: AppColors.sectionBlue,
    ),
    _GlossaryItem(
      term: 'Eritema',
      definition: 'Enrojecimiento de la piel debido al aumento de flujo sanguíneo en la zona.',
      category: 'Síntomas',
      icon: Icons.palette_outlined,
      color: AppColors.sectionRose,
    ),
    _GlossaryItem(
      term: 'Prurito',
      definition: 'Picor o sensación de comezón en la piel que puede ser muy molesto.',
      category: 'Síntomas',
      icon: Icons.touch_app_outlined,
      color: AppColors.sectionRose,
    ),
    _GlossaryItem(
      term: 'Neuralgia',
      definition: 'Dolor que se origina en un nervio. En el herpes zóster puede ser intenso y persistente.',
      category: 'Síntomas',
      icon: Icons.bolt_outlined,
      color: AppColors.sectionRose,
    ),
    _GlossaryItem(
      term: 'Dermatoma',
      definition: 'Zona de la piel que recibe sensibilidad de una raíz nerviosa específica. El herpes zóster suele seguir un dermatoma.',
      category: 'Anatomía',
      icon: Icons.grid_view_outlined,
      color: AppColors.sectionEmerald,
    ),
    _GlossaryItem(
      term: 'Inflamación',
      definition: 'Respuesta del cuerpo que puede incluir enrojecimiento, calor, hinchazón y dolor.',
      category: 'Síntomas',
      icon: Icons.local_fire_department_outlined,
      color: AppColors.sectionRose,
    ),
    _GlossaryItem(
      term: 'Infección secundaria',
      definition: 'Infección que aparece sobre una lesión de piel ya existente, generalmente por bacterias.',
      category: 'Complicaciones',
      icon: Icons.bug_report_outlined,
      color: AppColors.sectionAmber,
    ),
    _GlossaryItem(
      term: 'Antiviral',
      definition: 'Medicamento diseñado para combatir virus, como los usados en el tratamiento del herpes.',
      category: 'Tratamiento',
      icon: Icons.medication_outlined,
      color: AppColors.sectionViolet,
    ),
    _GlossaryItem(
      term: 'Corticoide',
      definition: 'Medicamento antiinflamatorio que, en algunas enfermedades de la piel, se usa bajo supervisión médica.',
      category: 'Tratamiento',
      icon: Icons.science_outlined,
      color: AppColors.sectionViolet,
    ),
    _GlossaryItem(
      term: 'Inmunodeprimido',
      definition: 'Persona con defensas bajas, ya sea por enfermedades crónicas, medicamentos o tratamientos como quimioterapia.',
      category: 'General',
      icon: Icons.shield_outlined,
      color: AppColors.sectionIndigo,
    ),
  ];

  List<_GlossaryItem> get _filteredItems {
    if (_query.trim().isEmpty) return _items;
    final q = _query.toLowerCase();
    return _items
        .where((item) =>
            item.term.toLowerCase().contains(q) ||
            item.definition.toLowerCase().contains(q) ||
            item.category.toLowerCase().contains(q))
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
                        'Glosario médico',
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

              // Barra de búsqueda
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) => setState(() => _query = value),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.search,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                          hintText: 'Buscar término...',
                          hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  icon: Icon(
                                    Icons.clear,
                                    color: Colors.white.withValues(alpha: 0.7),
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Contador de resultados
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_filteredItems.length} términos',
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Lista de términos
              Expanded(
                child: _filteredItems.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 48,
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No se encontraron términos',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: _filteredItems.length,
                        itemBuilder: (context, index) {
                          final item = _filteredItems[index];
                          final isExpanded = _expandedIndex == index;
                          return _GlossaryTile(
                            item: item,
                            isExpanded: isExpanded,
                            onTap: () {
                              setState(() {
                                _expandedIndex = isExpanded ? null : index;
                              });
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlossaryItem {
  final String term;
  final String definition;
  final String category;
  final IconData icon;
  final Color color;

  const _GlossaryItem({
    required this.term,
    required this.definition,
    required this.category,
    required this.icon,
    required this.color,
  });
}

class _GlossaryTile extends StatelessWidget {
  final _GlossaryItem item;
  final bool isExpanded;
  final VoidCallback onTap;

  const _GlossaryTile({
    required this.item,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: isExpanded ? 0.12 : 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isExpanded
                  ? item.color.withValues(alpha: 0.5)
                  : Colors.white.withValues(alpha: 0.1),
              width: isExpanded ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [item.color, item.color.withValues(alpha: 0.7)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: isExpanded
                          ? [
                              BoxShadow(
                                color: item.color.withValues(alpha: 0.4),
                                blurRadius: 10,
                              ),
                            ]
                          : null,
                    ),
                    child: Icon(item.icon, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.term,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: item.color.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item.category,
                            style: TextStyle(
                              color: item.color,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    duration: const Duration(milliseconds: 200),
                    turns: isExpanded ? 0.5 : 0,
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
              if (isExpanded) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.definition,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
