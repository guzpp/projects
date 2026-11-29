import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

Future<int?> showRatingSheet(BuildContext context, {int? initial}) {
  return showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    builder: (context) => _RatingSheet(initial: initial ?? 0),
  );
}

class _RatingSheet extends StatefulWidget {
  final int initial;
  const _RatingSheet({required this.initial});

  @override
  State<_RatingSheet> createState() => _RatingSheetState();
}

class _RatingSheetState extends State<_RatingSheet> {
  late int _value = widget.initial; // 0 = още няма избрана

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Оцени площадката',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final n = i + 1;
              return IconButton(
                iconSize: 40,
                icon: Icon(
                  n <= _value ? Icons.star : Icons.star_border,
                  color: AppColors.acceptable,
                ),
                onPressed: () => setState(() => _value = n),
              );
            }),
          ),
          const SizedBox(height: 12),
          FilledButton(
            // докато не е избрана оценка, бутонът е изключен
            onPressed: _value == 0
                ? null
                : () => Navigator.of(context).pop(_value),
            child: const Text('Запази'),
          ),
        ],
      ),
    );
  }
}