import '../models/comment.dart';
import '../supabase_client.dart';

/// Най-новите 50 коментара на площадка, най-новите първо
Future<List<Comment>> fetchComments(String playgroundId) async {
  final rows = await supabase
      .from('comments')
      .select('id, user_id, body, created_at, profiles(username)')
      .eq('playground_id', playgroundId)
      .order('created_at', ascending: false)
      .limit(50);

  return rows.map((row) => Comment.fromMap(row)).toList();
}

/// user_id не се праща: базата го взима от сесията (default auth.uid())
Future<void> addComment(String playgroundId, String body) async {
  await supabase.from('comments').insert({
    'playground_id': playgroundId,
    'body': body,
  });
}

/// RLS позволява триене само на собствени коментари
Future<void> deleteComment(String id) async {
  await supabase.from('comments').delete().eq('id', id);
}