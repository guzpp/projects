import 'package:flutter/material.dart';

import '../models/playground.dart';
import '../services/favorites_store.dart';
import '../theme/app_theme.dart';

class FavoriteButton extends StatelessWidget {
  final Playground playground;
  const FavoriteButton({super.key, required this.playground});

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder прерисува само сърцето, когато store се промени
    return ListenableBuilder(
      listenable: favoritesStore,
      builder: (context, _) {
        final isFav = favoritesStore.isFavorite(playground.id);

        return IconButton(
          tooltip: isFav ? 'Махни от любими' : 'Добави в любими',
          icon: Icon(
            isFav ? Icons.favorite : Icons.favorite_border,
            color: isFav ? AppColors.poor : AppColors.textMuted,
          ),
          onPressed: () async {
            // взимаме го ПРЕДИ await, защото екранът може да е изчезнал
            final messenger = ScaffoldMessenger.of(context);
            final error = await favoritesStore.toggle(playground);
            if (error != null) {
              messenger.showSnackBar(SnackBar(content: Text(error)));
            }
          },
        );
      },
    );
  }
}