import 'package:flutter/material.dart';

import '../theme/condition.dart';

/// Таблетка със състоянието: "✓ Добро състояние"
class ConditionChip extends StatelessWidget {
  final String condition;
  const ConditionChip({super.key, required this.condition});

  @override
  Widget build(BuildContext context) {
    final s = conditionStyle(condition);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: s.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(s.icon, size: 16, color: s.color),
          const SizedBox(width: 6),
          Text(
            s.label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: Color.lerp(s.color, Colors.black, 0.35),
            ),
          ),
        ],
      ),
    );
  }
}