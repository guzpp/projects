import 'package:flutter/material.dart';

import '../models/playground.dart';
import '../theme/app_theme.dart';
import 'condition_chip.dart';
import 'equipment_chip.dart';
import 'favorite_button.dart';
import 'rating_badge.dart';
  
class PlaygroundPanel extends StatelessWidget {
  final Playground playground;
  final VoidCallback onDetails;

  const PlaygroundPanel({
    super.key,
    required this.playground,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    final equipment = playground.equipment;
    final shown = equipment.take(3).toList();
    final extra = equipment.length - shown.length;

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(blurRadius: 16, color: Colors.black26),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // малката "дръжка" най-горе
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
  children: [
    Expanded(
      child: Text(
        playground.name,
        style: Theme.of(context)
            .textTheme
            .titleLarge
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
    ),
    FavoriteButton(playground: playground),
  ],
),
          if (playground.address != null) ...[
            const SizedBox(height: 2),
            Text(
              playground.address!,
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
          const SizedBox(height: 12),
           Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ConditionChip(condition: playground.condition),
              RatingBadge(
                avgRating: playground.avgRating,
                count: playground.ratingsCount,
              ),
            ],
          ),
          if (equipment.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...shown.map((e) => EquipmentChip(e.label)),
                if (extra > 0) EquipmentChip('+$extra'),
              ],
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onDetails,
            child: const Text('Виж детайли'),
          ),
        ],
      ),
    );
  }
}