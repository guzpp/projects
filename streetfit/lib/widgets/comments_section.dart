import 'package:flutter/material.dart';

import '../models/comment.dart';
import '../services/comments_service.dart';
import '../supabase_client.dart';
import '../theme/app_theme.dart';

class CommentsSection extends StatefulWidget {
  final String playgroundId;

  const CommentsSection({super.key, required this.playgroundId});

  @override
  State<CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends State<CommentsSection> {
  final _controller = TextEditingController();

  List<Comment> _comments = [];
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _load() async {
    try {
      final list = await fetchComments(widget.playgroundId);
      if (!mounted) return;
      setState(() {
        _comments = list;
        _loading = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Неуспешно зареждане на коментарите.';
      });
    }
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return; // празен коментар не се изпраща

    setState(() => _sending = true);
    try {
      await addComment(widget.playgroundId, text);
      _controller.clear();
      await _load();
    } catch (_) {
      _showMessage('Неуспешно изпращане. Опитай пак.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _delete(Comment c) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Изтриване на коментар'),
        content: const Text('Да изтрия ли коментара?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отказ'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Изтрий'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await deleteComment(c.id);
      await _load();
    } catch (_) {
      _showMessage('Неуспешно изтриване. Опитай пак.');
    }
  }

  String _formatDate(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day.$month.${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _loading ? 'Коментари' : 'Коментари (${_comments.length})',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              _buildInput(),
              const SizedBox(height: 12),
              _buildList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInput() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            enabled: !_sending,
            maxLength: 500, // същото като в базата
            minLines: 1,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Напиши коментар'),
          ),
        ),
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: IconButton.filled(
            tooltip: 'Изпрати',
            onPressed: _sending ? null : _send,
            icon: _sending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.send),
          ),
        ),
      ],
    );
  }

  Widget _buildList() {
    if (_loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_error!, style: const TextStyle(color: AppColors.poor)),
          TextButton(onPressed: _load, child: const Text('Опитай пак')),
        ],
      );
    }

    if (_comments.isEmpty) {
      return const Text(
        'Още няма коментари. Бъди първата.',
        style: TextStyle(color: AppColors.textMuted),
      );
    }

    final myId = supabase.auth.currentUser?.id;

    return Column(
      children: _comments.map((c) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            c.username,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatDate(c.createdAt),
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(c.body),
                  ],
                ),
              ),
              // кошче само на собствените коментари
              if (c.userId == myId)
                IconButton(
                  tooltip: 'Изтрий',
                  icon: const Icon(Icons.delete_outline),
                  color: AppColors.textMuted,
                  onPressed: () => _delete(c),
                ),
            ],
          ),
        );
      }).toList(),
    );
  }
}