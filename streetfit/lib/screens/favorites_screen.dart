import 'package:flutter/material.dart';
import 'package:streetfit/models/playground.dart';
import 'package:streetfit/theme/app_theme.dart';
import 'package:streetfit/theme/condition.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(child: FavoritesList());
  }
}

/// Списъкът с любими площадки (за сега с фалшиви данни)
class FavoritesList extends StatelessWidget {
  const FavoritesList({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      Playground(
        id: '1',
        name: 'Тестова площадка',
        latitude: 42.15,
        longitude: 24.75,
        condition: 'good',
      ),
      Playground(
        id: '2',
        name: 'Тестова площадка 2',
        latitude: 42.15,
        longitude: 24.75,
        condition: 'poor',
      ),
      Playground(
        id: '3',
        name: 'Тестова площадка 3',
        latitude: 42.15,
        longitude: 24.75,
        condition: 'acceptable',
      ),
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _FavoriteTile(playground: items[index]),
        );
      },
    );
  }
}

/// Една карта от списъка
class _FavoriteTile extends StatelessWidget {
  final Playground playground;
  const _FavoriteTile({required this.playground});

  @override
  Widget build(BuildContext context) {
    final style = conditionStyle(playground.condition);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: style.color,
              child: Icon(style.icon, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    playground.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    style.label,
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),

          ],
        ),
      ),
    );
  }
}