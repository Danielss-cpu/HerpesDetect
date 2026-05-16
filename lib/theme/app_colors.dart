import 'package:flutter/material.dart';

/// ═══════════════════════════════════════════════════════════════════════════
/// PALETA OFICIAL DE COLORES — HerpesDetect
/// Alineada con el panel administrativo para consistencia total.
/// ═══════════════════════════════════════════════════════════════════════════
class AppColors {
  AppColors._();

  // ══════════════════════════════════════════════════════════════════════════
  // 1. COLORES BASE (FONDO Y TEXTO) — Modo claro & oscuro
  // ══════════════════════════════════════════════════════════════════════════

  /// Fondo principal — Modo claro
  static const Color backgroundLight = Color(0xFFF8FAFC);

  /// Fondo principal — Modo oscuro (Navy profundo del panel admin)
  static const Color backgroundDark = Color(0xFF0B1437);

  /// Texto principal — Modo claro (foreground)
  static const Color foregroundLight = Color(0xFF0B1437);

  /// Texto principal — Modo oscuro (foreground)
  static const Color foregroundDark = Color(0xFFF8FAFC);

  // ══════════════════════════════════════════════════════════════════════════
  // 2. COLORES PRIMARIOS — Azul Médico / Blue
  // ══════════════════════════════════════════════════════════════════════════

  /// Primario — Modo claro (Teal)
  static const Color primary = Color(0xFF0987A0);    // Teal 600

  /// Primario — Modo oscuro (Teal/Cyan vibrante)
  static const Color primaryDark = Color(0xFF00B5D8); // Teal/Cyan 500

  /// Primario más claro (hover/active)
  static const Color primaryLight = Color(0xFF4FD1C5); // Teal 300

  /// Primario más profundo
  static const Color primaryDeep = Color(0xFF086F83); // Teal 800

  /// Texto sobre fondo primario
  static const Color primaryForeground = Color(0xFFFFFFFF);

  // ══════════════════════════════════════════════════════════════════════════
  // 3. COLORES SECUNDARIOS — Cyan
  // ══════════════════════════════════════════════════════════════════════════

  /// Secundario — Modo claro
  static const Color secondary = Color(0xFF38B2AC);

  /// Secundario — Modo oscuro (Cyan claro brillante)
  static const Color secondaryDark = Color(0xFF4FD1C5);

  /// Secundario más claro
  static const Color secondaryLight = Color(0xFF76E4F7);

  /// Texto sobre secundario — Modo claro
  static const Color secondaryForegroundLight = Color(0xFFFFFFFF);

  /// Texto sobre secundario — Modo oscuro
  static const Color secondaryForegroundDark = Color(0xFF0B1437);

  // ══════════════════════════════════════════════════════════════════════════
  // 3b. ACENTO — Alias semántico del secundario (Cyan)
  // ══════════════════════════════════════════════════════════════════════════

  /// Acento (alias del secundario teal) — uso general en la app
  static const Color accent = Color(0xFF00B5D8);

  /// Acento modo oscuro
  static const Color accentDarkMode = Color(0xFF4FD1C5);

  // ══════════════════════════════════════════════════════════════════════════
  // 4. COLORES DESTRUCTIVOS / ALERTAS — Rose / Red
  // ══════════════════════════════════════════════════════════════════════════

  /// Destructivo — Modo claro
  static const Color destructive = Color(0xFFBE123C);

  /// Destructivo — Modo oscuro
  static const Color destructiveDark = Color(0xFFF43F5E);

  /// Destructivo foreground
  static const Color destructiveForeground = Color(0xFFFFFFFF);

  // ══════════════════════════════════════════════════════════════════════════
  // 5. COLORES SEMÁNTICOS — Superficies, bordes, estados
  // ══════════════════════════════════════════════════════════════════════════

  /// Card — Modo oscuro (Navy card del panel admin)
  static const Color cardDark = Color(0xFF111C44);

  /// Card — Modo claro
  static const Color cardLight = Color(0xFFFFFFFF);

  /// Muted — Modo oscuro
  static const Color mutedDark = Color(0xFF1B254B);

  /// Muted — Modo claro
  static const Color mutedLight = Color(0xFFF1F5F9);

  /// Muted Foreground — Oscuro
  static const Color mutedForegroundDark = Color(0xFF94A3B8);

  /// Muted Foreground — Claro
  static const Color mutedForegroundLight = Color(0xFF64748B);

  /// Borde — Modo oscuro
  static const Color borderDark = Color(0xFF1B3A5F);

  /// Borde — Modo claro
  static const Color borderLight = Color(0xFFE2E8F0);

  /// Input — Modo oscuro
  static const Color inputDark = Color(0xFF1B254B);

  /// Input — Modo claro
  static const Color inputLight = Color(0xFFE2E8F0);

  /// Ring / focus — usa primario
  static const Color ring = Color(0xFF00B5D8);  // Teal/Cyan 500

  /// Accent — Modo oscuro
  static const Color accentDark = Color(0xFF111C44);

  /// Accent — Modo claro
  static const Color accentLight = Color(0xFFF1F5F9);

  /// Surface — Modo oscuro
  static const Color surfaceDark = Color(0xFF111C44);

  /// Surface — Modo claro
  static const Color surfaceLight = Color(0xFFF8FAFC);

  // ══════════════════════════════════════════════════════════════════════════
  // 6. COLORES DE ESTADO
  // ══════════════════════════════════════════════════════════════════════════

  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFF34D399);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFBBF24);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFF87171);
  static const Color info = Color(0xFF00B5D8);
  static const Color infoLight = Color(0xFF4FD1C5);

  // ══════════════════════════════════════════════════════════════════════════
  // 7. TEXTOS (alias semánticos para dark mode — el modo principal de la app)
  // ══════════════════════════════════════════════════════════════════════════

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFFCBD5E1);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textDark = Color(0xFF0B1437);

  // ══════════════════════════════════════════════════════════════════════════
  // 8. GRADIENTES — Alineados a la identidad del panel admin
  // ══════════════════════════════════════════════════════════════════════════

  /// Gradiente primario (teal/cyan)
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF086F83),  // Teal 800
      Color(0xFF00B5D8),  // Teal/Cyan 500
    ],
  );

  /// Gradiente oscuro (fondo principal dark — navy profundo)
  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0B1437),
      Color(0xFF111C44),
    ],
  );

  /// Gradiente teal/secundario
  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF38B2AC),
      Color(0xFF4FD1C5),
    ],
  );

  /// Gradiente principal para botones (teal/cyan)
  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0987A0),  // Teal 600
      Color(0xFF00B5D8),  // Teal/Cyan 500
    ],
  );

  /// Gradiente splash/onboarding (navy a teal)
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0B1437), // Navy profundo
      Color(0xFF111C44), // Navy card
      Color(0xFF0C2D48), // Navy medio
    ],
    stops: [0.0, 0.5, 1.0],
  );

  /// Gradiente acento (teal/cyan)
  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF00B5D8),
      Color(0xFF0987A0),
    ],
  );

  /// Gradiente destructivo
  static const LinearGradient destructiveGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFBE123C),
      Color(0xFFF43F5E),
    ],
  );

  // ══════════════════════════════════════════════════════════════════════════
  // 9. COLORES DE ICONOS PARA CATEGORÍAS (del Home, consistentes)
  // ══════════════════════════════════════════════════════════════════════════

  /// Gradientes para categorías de funciones
  static const LinearGradient categoryAnalysis = LinearGradient(
    colors: [Color(0xFF00B5D8), Color(0xFF0987A0)],
  );
  static const LinearGradient categoryMedications = LinearGradient(
    colors: [Color(0xFF00B5D8), Color(0xFF086F83)],
  );
  static const LinearGradient categoryTreatments = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
  );
  static const LinearGradient categoryHistory = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
  );
  static const LinearGradient categoryProgress = LinearGradient(
    colors: [Color(0xFF086F83), Color(0xFF0987A0)],
  );
  static const LinearGradient categoryEducation = LinearGradient(
    colors: [Color(0xFF00B5D8), Color(0xFF0987A0)],
  );
  static const LinearGradient categoryGlossary = LinearGradient(
    colors: [Color(0xFFF43F5E), Color(0xFFE11D48)],
  );

  /// Colores individuales para iconos de sección
  static const Color iconIndigo = Color(0xFF0987A0);  // Teal 600
  static const Color iconCyan = Color(0xFF00B5D8);
  static const Color iconEmerald = Color(0xFF10B981);
  static const Color iconAmber = Color(0xFFF59E0B);
  static const Color iconViolet = Color(0xFF086F83);  // Teal 800
  static const Color iconBlue = Color(0xFF00B5D8);
  static const Color iconRose = Color(0xFFF43F5E);

  // ══════════════════════════════════════════════════════════════════════════
  // 10. GLASSMORPHISM
  // ══════════════════════════════════════════════════════════════════════════

  /// Light mode glassmorphism
  static Color glassBackgroundLight = const Color(0xFFFFFFFF).withValues(alpha: 0.7);
  static Color glassBorderLight = const Color(0xFFFFFFFF).withValues(alpha: 0.5);

  /// Dark mode glassmorphism
  static Color glassBackgroundDark = const Color(0xFF0B1437).withValues(alpha: 0.6);
  static Color glassBorderDark = const Color(0xFF1B3A5F).withValues(alpha: 0.5);

  /// General (dark mode default — la app es primariamente oscura)
  static Color glassBackground = const Color(0xFF0B1437).withValues(alpha: 0.6);
  static Color glassBorder = const Color(0xFF1B3A5F).withValues(alpha: 0.5);

  /// Glow sombras
  static Color glowShadow = const Color(0xFF00B5D8).withValues(alpha: 0.3);
  static Color glowSecondaryShadow = const Color(0xFF4FD1C5).withValues(alpha: 0.3);

  // ══════════════════════════════════════════════════════════════════════════
  // 11. SCROLLBAR
  // ══════════════════════════════════════════════════════════════════════════

  static Color scrollbarTrack = Colors.transparent;
  static Color scrollbarThumb = const Color(0xFF1B3A5F).withValues(alpha: 0.5);

  // ══════════════════════════════════════════════════════════════════════════
  // 12. ALIAS EXTRA — Botón azul
  // ══════════════════════════════════════════════════════════════════════════

  /// Alias para glow de botones (usa primario)
  static const Color buttonBlue = Color(0xFF0987A0);  // Teal 600

  // ══════════════════════════════════════════════════════════════════════════
  // 13. BODY MAP — Zonas corporales (colores alineados a la paleta)
  // ══════════════════════════════════════════════════════════════════════════

  static const Color zoneHead       = Color(0xFFF43F5E);  // Rose 500
  static const Color zoneNeck       = Color(0xFF086F83);  // Teal 800
  static const Color zoneChest      = Color(0xFF00B5D8);  // Teal/Cyan 500
  static const Color zoneBack       = Color(0xFF10B981);  // Emerald 500
  static const Color zoneArms       = Color(0xFF00B5D8);  // Teal/Cyan 500
  static const Color zoneLegs       = Color(0xFF4FD1C5);  // Teal 300
  static const Color zoneLumbar     = Color(0xFFF59E0B);  // Amber 500
  static const Color zoneGenital    = Color(0xFFEF4444);  // Red 500
  static const Color zoneOther      = Color(0xFF64748B);  // Slate 500

  // ══════════════════════════════════════════════════════════════════════════
  // 14. RECOMMENDATION CARD GRADIENTS — Resultados de análisis
  // ══════════════════════════════════════════════════════════════════════════

  static const LinearGradient recommendWatch = LinearGradient(
    colors: [Color(0xFF00B5D8), Color(0xFF0987A0)],
  );
  static const LinearGradient recommendNoTouch = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
  );
  static const LinearGradient recommendDoctor = LinearGradient(
    colors: [Color(0xFF086F83), Color(0xFF0987A0)],
  );
  static const LinearGradient recommendDefenses = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
  );

  // ══════════════════════════════════════════════════════════════════════════
  // 15. COLORES DE SECCIÓN — Para education, glossary, help, etc.
  // ══════════════════════════════════════════════════════════════════════════

  static const Color sectionViolet   = Color(0xFF086F83);  // Teal 800
  static const Color sectionRose     = Color(0xFFF43F5E);
  static const Color sectionBlue     = Color(0xFF00B5D8);  // Teal/Cyan 500
  static const Color sectionEmerald  = Color(0xFF10B981);
  static const Color sectionAmber    = Color(0xFFF59E0B);
  static const Color sectionIndigo   = Color(0xFF0987A0);  // Teal 600
  static const Color sectionCyan     = Color(0xFF00B5D8);
  static const Color sectionSlate    = Color(0xFF64748B);

  // ══════════════════════════════════════════════════════════════════════════
  // 16. SUBSCRIPTION PLANS
  // ══════════════════════════════════════════════════════════════════════════

  /// Plan Básico (Slate / Gris)
  static const Color planFreeAccent = Color(0xFF718096);
  static const LinearGradient planFreeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4A5568), Color(0xFF2D3748)],
  );

  /// Plan Plus (Cyan)
  static const LinearGradient planPlusGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF06B6D4), Color(0xFF0891B2)],
  );

  /// Plan Pro (Amber)
  static const Color planProAccent = Color(0xFFF59E0B);
  static const LinearGradient planProGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
  );

  /// Popular badge (Gold)
  static const Color popularGold = Color(0xFFFBBF24);
  static const LinearGradient popularGradient = LinearGradient(
    colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
  );
}
