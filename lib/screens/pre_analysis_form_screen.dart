import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme/app_colors.dart';
import 'body_map_screen.dart';

class PreAnalysisFormScreen extends StatefulWidget {
  const PreAnalysisFormScreen({super.key});

  @override
  State<PreAnalysisFormScreen> createState() => _PreAnalysisFormScreenState();
}

class _PreAnalysisFormScreenState extends State<PreAnalysisFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _ageController = TextEditingController();
  final _daysController = TextEditingController();
  final _zoneController = TextEditingController();

  String? _sex;
  String? _hadVaricella;
  String? _fever;
  String _painLevel = 'Leve';

  String? _riskLevel;
  String? _riskMessage;

  @override
  void dispose() {
    _ageController.dispose();
    _daysController.dispose();
    _zoneController.dispose();
    super.dispose();
  }

  void _goToVisualAnalysis() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.pushNamed(context, '/visual-analysis');
    }
  }

  void _calculateRisk() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    int score = 0;

    final age = int.tryParse(_ageController.text.trim());
    if (age != null) {
      if (age >= 60) {
        score += 2;
      } else if (age >= 50) {
        score += 1;
      }
    }

    if (_hadVaricella == 'Sí') {
      score += 2;
    } else if (_hadVaricella == 'No lo sé') {
      score += 1;
    }

    final days = int.tryParse(_daysController.text.trim());
    if (days != null) {
      if (days >= 3 && days <= 10) {
        score += 2;
      } else if (days >= 0 && days <= 2) {
        score += 1;
      }
    }

    if (_painLevel == 'Intenso') {
      score += 2;
    } else if (_painLevel == 'Moderado') {
      score += 1;
    }

    if (_fever == 'Sí') {
      score += 1;
    }

    String level;
    String message;

    if (score <= 2) {
      level = 'Bajo';
      message = 'Riesgo estimado bajo. Aun así, cualquier duda debe valorarse con un profesional.';
    } else if (score <= 5) {
      level = 'Moderado';
      message = 'Riesgo moderado. Vigila la evolución y considera valoración médica pronto.';
    } else {
      level = 'Alto';
      message = 'Riesgo alto. Es importante acudir con un profesional de la salud.';
    }

    setState(() {
      _riskLevel = level;
      _riskMessage = message;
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
                        'Pre-análisis',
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Indicador de paso
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                gradient: AppColors.accentGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                '1',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Cuestionario previo',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    'Datos para interpretar mejor la imagen',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.7),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Formulario
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _SectionTitle(title: 'Datos generales'),
                                  const SizedBox(height: 14),

                                  _FormField(
                                    label: 'Edad',
                                    child: _GlassTextField(
                                      controller: _ageController,
                                      hint: 'Ej: 45',
                                      suffix: 'años',
                                      keyboardType: TextInputType.number,
                                      validator: (v) {
                                        if (v == null || v.isEmpty) return 'Obligatorio';
                                        final age = int.tryParse(v);
                                        if (age == null || age <= 0) return 'Edad inválida';
                                        return null;
                                      },
                                    ),
                                  ),

                                  _FormField(
                                    label: 'Sexo biológico',
                                    child: _GlassDropdown<String>(
                                      value: _sex,
                                      hint: 'Seleccionar',
                                      items: const ['Femenino', 'Masculino', 'Otro'],
                                      onChanged: (v) => setState(() => _sex = v),
                                      validator: (v) => v == null ? 'Obligatorio' : null,
                                    ),
                                  ),

                                  const SizedBox(height: 8),
                                  _SectionTitle(title: 'Antecedentes'),
                                  const SizedBox(height: 14),

                                  _FormField(
                                    label: '¿Has tenido varicela?',
                                    child: _GlassDropdown<String>(
                                      value: _hadVaricella,
                                      hint: 'Seleccionar',
                                      items: const ['Sí', 'No', 'No lo sé'],
                                      onChanged: (v) => setState(() => _hadVaricella = v),
                                      validator: (v) => v == null ? 'Obligatorio' : null,
                                    ),
                                  ),

                                  _FormField(
                                    label: 'Días con las lesiones',
                                    child: _GlassTextField(
                                      controller: _daysController,
                                      hint: 'Ej: 3',
                                      suffix: 'días',
                                      keyboardType: TextInputType.number,
                                      validator: (v) {
                                        if (v == null || v.isEmpty) return 'Obligatorio';
                                        return null;
                                      },
                                    ),
                                  ),

                                  const SizedBox(height: 8),
                                  _SectionTitle(title: 'Sobre las lesiones'),
                                  const SizedBox(height: 14),

                                  _FormField(
                                    label: 'Zona del cuerpo',
                                    child: _GlassTextField(
                                      controller: _zoneController,
                                      hint: 'Toca para seleccionar',
                                      readOnly: true,
                                      suffixIcon: Icons.map_outlined,
                                      onTap: () async {
                                        final zone = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => const BodyMapScreen(),
                                          ),
                                        );
                                        if (zone != null && zone is String) {
                                          setState(() => _zoneController.text = zone);
                                        }
                                      },
                                      validator: (v) {
                                        if (v == null || v.isEmpty) return 'Selecciona una zona';
                                        return null;
                                      },
                                    ),
                                  ),

                                  _FormField(
                                    label: 'Nivel de dolor',
                                    child: _GlassDropdown<String>(
                                      value: _painLevel,
                                      items: const ['Leve', 'Moderado', 'Intenso'],
                                      onChanged: (v) => setState(() => _painLevel = v ?? 'Leve'),
                                    ),
                                  ),

                                  _FormField(
                                    label: '¿Fiebre o escalofríos?',
                                    child: _GlassDropdown<String>(
                                      value: _fever,
                                      hint: 'Seleccionar',
                                      items: const ['Sí', 'No', 'No estoy seguro'],
                                      onChanged: (v) => setState(() => _fever = v),
                                      validator: (v) => v == null ? 'Obligatorio' : null,
                                    ),
                                  ),

                                  // Resultado de riesgo
                                  if (_riskLevel != null) ...[
                                    const SizedBox(height: 16),
                                    Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: (_riskLevel == 'Bajo'
                                                ? AppColors.success
                                                : _riskLevel == 'Moderado'
                                                    ? AppColors.warning
                                                    : AppColors.error)
                                            .withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: (_riskLevel == 'Bajo'
                                                  ? AppColors.success
                                                  : _riskLevel == 'Moderado'
                                                      ? AppColors.warning
                                                      : AppColors.error)
                                              .withValues(alpha: 0.5),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Riesgo: $_riskLevel (simulado)',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            _riskMessage!,
                                            style: TextStyle(
                                              color: Colors.white.withValues(alpha: 0.8),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Botones
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _calculateRisk,
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.5),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Calcular riesgo',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Container(
                              height: 52,
                              decoration: BoxDecoration(
                                gradient: AppColors.buttonGradient,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: _goToVisualAnalysis,
                                child: const Text(
                                  'Continuar',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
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

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.accent,
        fontWeight: FontWeight.bold,
        fontSize: 15,
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  final String label;
  final Widget child;
  const _FormField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

class _GlassTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final String? suffix;
  final bool readOnly;
  final TextInputType? keyboardType;
  final IconData? suffixIcon;
  final VoidCallback? onTap;
  final String? Function(String?)? validator;

  const _GlassTextField({
    required this.controller,
    required this.hint,
    this.suffix,
    this.readOnly = false,
    this.keyboardType,
    this.suffixIcon,
    this.onTap,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: keyboardType,
      validator: validator,
      onTap: onTap,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
        suffixText: suffix,
        suffixStyle: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
        suffixIcon: suffixIcon != null
            ? Icon(suffixIcon, color: Colors.white.withValues(alpha: 0.7))
            : null,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}

class _GlassDropdown<T> extends StatelessWidget {
  final T? value;
  final String? hint;
  final List<String> items;
  final ValueChanged<T?>? onChanged;
  final String? Function(T?)? validator;

  const _GlassDropdown({
    this.value,
    this.hint,
    required this.items,
    this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value: value,
      validator: validator,
      dropdownColor: AppColors.cardDark,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      items: items.map((item) {
        return DropdownMenuItem<T>(
          value: item as T,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}
