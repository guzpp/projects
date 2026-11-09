import 'package:flutter/material.dart';
import 'app_theme.dart';

/// Как се показва състоянието на площадка: цвят, иконка и етикет.
class ConditionStyle {
  final Color color;
  final IconData icon;
  final String label;
  const ConditionStyle(this.color, this.icon, this.label);
}

ConditionStyle conditionStyle(String condition) {
  switch (condition) {
    case 'good':
      return const ConditionStyle(AppColors.good, Icons.check, 'Добро състояние');
    case 'acceptable':
      return const ConditionStyle(AppColors.acceptable, Icons.remove, 'Приемливо');
    default:
      return const ConditionStyle(AppColors.poor, Icons.close, 'Лошо състояние');
  }
}