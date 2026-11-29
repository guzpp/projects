import '../models/playground.dart';
import '../supabase_client.dart';

// какво искаме от базата за всяка площадка: уреди + статистика на оценките
const _playgroundSelect =
    '*, playground_equipment(quantity, equipment_types(name)), '
    'playground_stats(avg_rating, ratings_count)';

Future<List<Playground>> fetchPlaygrounds() async {
  final rows = await supabase
      .from('playgrounds')
      .select(_playgroundSelect)
      .order('name');

  return rows.map((row) => Playground.fromMap(row)).toList();
}

/// Една площадка (за да я опресним след оценка)
Future<Playground> fetchPlayground(String id) async {
  final row = await supabase
      .from('playgrounds')
      .select(_playgroundSelect)
      .eq('id', id)
      .single();

  return Playground.fromMap(row);
}

/// Моята оценка за площадка, или null ако още не съм оценявала
Future<int?> fetchMyRating(String playgroundId) async {
  final userId = supabase.auth.currentUser!.id;

  final row = await supabase
      .from('ratings')
      .select('value')
      .eq('playground_id', playgroundId)
      .eq('user_id', userId)
      .maybeSingle();

  return row == null ? null : (row['value'] as num).toInt();
}

/// Записва оценка. Ако вече има моя, я заменя (upsert).
Future<void> ratePlayground(String playgroundId, int value) async {
  await supabase.from('ratings').upsert(
    {
      'user_id': supabase.auth.currentUser!.id,
      'playground_id': playgroundId,
      'value': value,
    },
    onConflict: 'user_id,playground_id',
  );
}