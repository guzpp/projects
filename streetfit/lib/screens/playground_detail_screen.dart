import 'package:flutter/material.dart';

import '../models/playground.dart';
import '../theme/app_theme.dart';
import '../widgets/condition_chip.dart';
import '../widgets/equipment_chip.dart';
import '../widgets/favorite_button.dart';

class PlaygroundDetailScreen extends StatelessWidget {
  final Playground playground;

  const PlaygroundDetailScreen({super.key, required this.playground});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: Stack(
        children: [
          // зеленият хедър
          Container(
            height: 280,
            width: double.infinity,
            color: AppColors.mint,
            alignment: Alignment.center,
            child: const Icon(
              Icons.fitness_center,
              size: 96,
              color: AppColors.primary,
            ),
          ),

          // "листът" със съдържанието
          Positioned.fill(
            top: 240,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    playground.name,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  if (playground.address != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      playground.address!,
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ConditionChip(condition: playground.condition),
                  ),
                  if (playground.description != null) ...[
                    const SizedBox(height: 16),
                    Text(playground.description!),
                  ],
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Уреди',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 12),
                          if (playground.equipment.isEmpty)
                            const Text(
                              'Още няма добавени уреди.',
                              style: TextStyle(color: AppColors.textMuted),
                            )
                          else
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: playground.equipment
                                  .map((e) => EquipmentChip(e.label))
                                  .toList(),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // бутон "назад" (горе вляво)
          Positioned(
            top: topInset + 8,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),

          // сърце "любима" (горе вдясно)
          Positioned(
            top: topInset + 8,
            right: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: FavoriteButton(playground: playground),
            ),
          ),
        ],
      ),
    );
  }
}