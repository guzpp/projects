import 'package:flutter/material.dart';

import '../models/playground.dart';
import '../services/favorites_store.dart';
import '../theme/app_theme.dart';
import '../theme/condition.dart';
import '../widgets/favorite_button.dart';
import 'playground_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  String _countLabel(int n) =>
      n == 1 ? '1 запазена площадка' : '$n запазени площадки';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: favoritesStore,
        builder: (context, _) {
          final items = favoritesStore.items;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Любими',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      _countLabel(items.length),
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              // Expanded е нужен, за да има списъкът ограничена височина
              Expanded(child: _buildBody(items)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(List<Playground> items) {
    if (favoritesStore.loading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (favoritesStore.error != null && items.isEmpty) {
      return Center(child: Text(favoritesStore.error!));
    }
    if (items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Още нямаш любими площадки.\nДокосни сърцето на карта, за да добавиш.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) =>
          _FavoriteTile(playground: items[index]),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  final Playground playground;
  const _FavoriteTile({required this.playground});

  @override
  Widget build(BuildContext context) {
    final style = conditionStyle(playground.condition);

    return Card(
      clipBehavior: Clip.antiAlias, // за да се реже ефектът по заоблените ъгли
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PlaygroundDetailScreen(playground: playground),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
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
                                        Text(
                      playground.avgRating == null
                          ? style.label
                          : '★ ${playground.avgRating!.toStringAsFixed(1).replaceAll('.', ',')} · ${style.label}',
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              FavoriteButton(playground: playground),
            ],
          ),
        ),
      ),
    );
  }
}