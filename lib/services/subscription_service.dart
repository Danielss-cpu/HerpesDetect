import 'package:flutter/material.dart';

/// Tipos de planes de suscripción
enum SubscriptionType {
  basico,
  plus,
  pro,
}

/// Servicio singleton para gestionar la suscripción del usuario
class SubscriptionService extends ChangeNotifier {
  static final SubscriptionService _instance = SubscriptionService._internal();
  
  factory SubscriptionService() => _instance;
  
  SubscriptionService._internal();

  // Plan por defecto: Básico (gratis)
  SubscriptionType _currentPlan = SubscriptionType.basico;

  SubscriptionType get currentPlan => _currentPlan;

  /// Nombre legible del plan actual
  String get currentPlanName {
    switch (_currentPlan) {
      case SubscriptionType.basico:
        return 'Básico';
      case SubscriptionType.plus:
        return 'Plus';
      case SubscriptionType.pro:
        return 'Pro';
    }
  }

  /// Ícono del plan actual
  IconData get currentPlanIcon {
    switch (_currentPlan) {
      case SubscriptionType.basico:
        return Icons.star_outline;
      case SubscriptionType.plus:
        return Icons.workspace_premium;
      case SubscriptionType.pro:
        return Icons.diamond_outlined;
    }
  }

  /// Gradiente del plan actual
  LinearGradient get currentPlanGradient {
    switch (_currentPlan) {
      case SubscriptionType.basico:
        return const LinearGradient(
          colors: [Color(0xFF4A5568), Color(0xFF2D3748)],
        );
      case SubscriptionType.plus:
        return const LinearGradient(
          colors: [Color(0xFF00BCD4), Color(0xFF00838F)],
        );
      case SubscriptionType.pro:
        return const LinearGradient(
          colors: [Color(0xFFFFB74D), Color(0xFFFF8F00)],
        );
    }
  }

  /// Color de acento del plan actual
  Color get currentPlanAccentColor {
    switch (_currentPlan) {
      case SubscriptionType.basico:
        return const Color(0xFF718096);
      case SubscriptionType.plus:
        return const Color(0xFF00E5FF);
      case SubscriptionType.pro:
        return const Color(0xFFFFB74D);
    }
  }

  /// Índice del plan actual (para comparaciones)
  int get currentPlanIndex {
    switch (_currentPlan) {
      case SubscriptionType.basico:
        return 0;
      case SubscriptionType.plus:
        return 1;
      case SubscriptionType.pro:
        return 2;
    }
  }

  /// Verifica si un plan dado es el plan actual
  bool isPlanCurrent(int planIndex) {
    return currentPlanIndex == planIndex;
  }

  /// Verifica si un plan puede ser comprado (upgrade)
  bool canUpgradeTo(int planIndex) {
    return planIndex > currentPlanIndex;
  }

  /// Actualiza al nuevo plan (simula la compra)
  void upgradeToPlan(SubscriptionType newPlan) {
    if (newPlan.index > _currentPlan.index) {
      _currentPlan = newPlan;
      notifyListeners();
    }
  }

  /// Actualiza al plan por índice
  void upgradeToPlanByIndex(int planIndex) {
    if (planIndex > currentPlanIndex && planIndex <= 2) {
      _currentPlan = SubscriptionType.values[planIndex];
      notifyListeners();
    }
  }

  /// Resetea al plan básico (para testing/logout)
  void resetToBasic() {
    _currentPlan = SubscriptionType.basico;
    notifyListeners();
  }
}
