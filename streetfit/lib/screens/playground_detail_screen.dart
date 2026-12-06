import 'package:flutter/material.dart';

import '../models/playground.dart';
import '../services/favorites_store.dart';
import '../services/playground_service.dart';
import '../services/playgrounds_store.dart';
import '../theme/app_theme.dart';
import '../widgets/comments_section.dart';
import '../widgets/condition_chip.dart';
import '../widgets/equipment_chip.dart';
import '../widgets/favorite_button.dart';
import '../widgets/rating_badge.dart';
import '../widgets/rating_sheet.dart';

class PlaygroundDetailScreen extends StatefulWidget {
  final Playground playground;

  const PlaygroundDetailScreen({super.key, required this.playground});

  @override
  State<PlaygroundDetailScreen> createState() =>
      _PlaygroundDetailScreenState();
}

class _PlaygroundDetailScreenState extends State<PlaygroundDetailScreen> {
  // собствено копие, което опресняваме след оценка
  late Playground _p = widget.playground;

  Future<void> _rate() async {
    final messenger = ScaffoldMessenger.of(context);

    // моята предишна оценка (ако има), за да са запълнени звездите
    int? mine;
    try {
      mine = await fetchMyRating(_p.id);
    } catch (_) {
      // ако не успее, просто показваме празни звезди
    }
    if (!mounted) return;

    final value = await showRatingSheet(context, initial: mine);
    if (value == null) return; // затворила е прозореца

    try {
      await ratePlayground(_p.id, value);
      final updated = await fetchPlayground(_p.id);

      // обновяваме общите списъци, за да се види и на картата, и в любимите
      playgroundsStore.replace(updated);
      favoritesStore.replace(updated);

      if (mounted) setState(() => _p = updated);
      messenger.showSnackBar(
        const SnackBar(content: Text('Оценката е запазена.')),
      );
    } catch (e) {
      debugPrint('Грешка при оценка: $e');
      messenger.showSnackBar(
        SnackBar(content: Text('Грешка: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final screenHeight = MediaQuery.sizeOf(context).height;

    // хедърът е ~28% от екрана, но между 150 и 240 px
    final headerHeight = (screenHeight * 0.28).clamp(150.0, 240.0);

    return Scaffold(
      // мента зад заоблените ъгли на "листа"
      backgroundColor: AppColors.mint,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // зеленият хедър (скролира заедно със страницата)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: headerHeight,
                  child: const Center(
                    child: Icon(
                      Icons.fitness_center,
                      size: 72,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),

              // "листът" със съдържанието: заема останалото място,
              // а при дълго съдържание страницата скролира
              SliverFillRemaining(
                hasScrollBody: false,
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _p.name,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      if (_p.address != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          _p.address!,
                          style: const TextStyle(color: AppColors.textMuted),
                        ),
                      ],
                      const SizedBox(height: 16),

                      // състояние + оценка (вляво), бутон "Оцени" (вдясно)
                      Row(
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                ConditionChip(condition: _p.condition),
                                RatingBadge(
                                  avgRating: _p.avgRating,
                                  count: _p.ratingsCount,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: _rate,
                            child: const Text('Оцени'),
                          ),
                        ],
                      ),

                      if (_p.description != null) ...[
                        const SizedBox(height: 16),
                        Text(_p.description!),
                      ],
                      const SizedBox(height: 20),

                      // уреди
                      SizedBox(
                        width: double.infinity,
                        child: Card(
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
                                if (_p.equipment.isEmpty)
                                  const Text(
                                    'Още няма добавени уреди.',
                                    style:
                                        TextStyle(color: AppColors.textMuted),
                                  )
                                else
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: _p.equipment
                                        .map((e) => EquipmentChip(e.label))
                                        .toList(),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // коментари
                      const SizedBox(height: 16),
                      CommentsSection(playgroundId: _p.id),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // бутон "назад" (стои на място, докато скролираш)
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

          // сърце "любима"
          Positioned(
            top: topInset + 8,
            right: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: FavoriteButton(playground: _p),
            ),
          ),
        ],
      ),
    );
  }
}