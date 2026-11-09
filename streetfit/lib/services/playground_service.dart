import '../models/playground.dart';
import '../supabase_client.dart';

Future<List<Playground>> fetchPlaygrounds() async {
  final rows = await supabase
      .from('playgrounds')
      .select('*, playground_equipment(quantity, equipment_types(name))')
      .order('name');

  return rows.map((row) => Playground.fromMap(row)).toList();
}