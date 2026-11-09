import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Сива таблетка с уред: "Лост ×3"
class EquipmentChip extends StatelessWidget {
  final String label;
  const EquipmentChip(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.chip,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(label),
    );
  }
}