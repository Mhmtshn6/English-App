import 'package:flutter/material.dart';

import '../logic/companion.dart';
import '../services/feedback.dart';
import 'ghost.dart';

/// "Bize yaz": isimsiz geri bildirim kutusu. Kimin yazdığı gönderilmez.
Future<void> showFeedbackSheet(BuildContext context, {bool sad = false}) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _FeedbackSheet(sad: sad),
    );

class _FeedbackSheet extends StatefulWidget {
  /// Beğenmeyen kullanıcı için: üzgün Bubu "neyi beğenmedin?" diye sorar.
  final bool sad;
  const _FeedbackSheet({this.sad = false});
  @override
  State<_FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends State<_FeedbackSheet> {
  static const _topics = ['Öneri', 'Hata', 'Kelime yanlış', 'Diğer'];
  final _text = TextEditingController();
  late String _topic = widget.sad ? 'Öneri' : _topics.first;
  bool _sending = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_text.text.trim().isEmpty) {
      setState(() => _error = 'Önce bir şeyler yaz.');
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    final err = await AppFeedback.send(_text.text, topic: _topic);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _error = err;
      _sent = err == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + inset),
      child: SafeArea(
        child: _sent
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const GhostSays(
                    'Teşekkürler! Mesajını ilettim. Birlikte daha iyi olacağız.',
                    size: 64,
                    mood: GhostMood.party,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Tamam'),
                  ),
                ],
              )
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GhostSays(
                      widget.sad
                          ? 'Üzüldüm... Neyi beğenmedin? Yaz bana, düzeltmeye '
                                'çalışırım. Kim olduğunu sormuyorum.'
                          : 'Ne eksik, ne bozuk, ne hoşuna gitti? Yaz bana. '
                                'Kim olduğunu sormuyorum.',
                      size: 56,
                      mood: widget.sad ? GhostMood.sad : GhostMood.idle,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final x in _topics)
                          ChoiceChip(
                            label: Text(x),
                            selected: _topic == x,
                            onSelected: (_) => setState(() => _topic = x),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _text,
                      autofocus: true,
                      minLines: 4,
                      maxLines: 8,
                      maxLength: 1500,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) {
                        if (_error != null) setState(() => _error = null);
                      },
                      decoration: InputDecoration(
                        hintText: _topic == 'Hata'
                            ? 'Ne yaparken oldu? Ne bekliyordun?'
                            : 'Mesajın',
                        errorText: _error,
                      ),
                    ),
                    Text(
                      'Adın ya da e-postan gönderilmez. Mesajınla birlikte yalnızca '
                      'telefon türü (iPhone / Android) gider.',
                      style: t.textTheme.bodySmall?.copyWith(
                        color: t.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      onPressed: _sending ? null : _send,
                      icon: _sending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send_rounded),
                      label: Text(_sending ? 'Gönderiliyor' : 'Gönder'),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$ghostName ve ekibi her mesajı okur.',
                      textAlign: TextAlign.center,
                      style: t.textTheme.labelSmall?.copyWith(
                        color: t.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
