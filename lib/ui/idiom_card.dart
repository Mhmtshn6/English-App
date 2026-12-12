import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../logic/stats.dart';
import '../services/speech.dart';
import 'common.dart';

/// Günün deyimi: her gün bir İngilizce deyim, anlamı ve örnek cümlesi.
/// Sıra tarihe göre döner, uygulamayı açmak için küçük bir neden olur.
class IdiomCard extends StatefulWidget {
  const IdiomCard({super.key});
  @override
  State<IdiomCard> createState() => _IdiomCardState();
}

class _IdiomCardState extends State<IdiomCard> {
  static List<Map<String, dynamic>>? _cache;
  List<Map<String, dynamic>> _list = const [];
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _cache ??= (jsonDecode(await rootBundle.loadString('assets/idioms.json'))
            as List)
        .cast<Map<String, dynamic>>();
    if (mounted) setState(() => _list = _cache!);
  }

  @override
  Widget build(BuildContext context) {
    if (_list.isEmpty) return const SizedBox.shrink();
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final day = DateTime.parse(dayKey(s.now)).difference(DateTime(2026)).inDays;
    final e = _list[day.abs() % _list.length];
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _open = !_open),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Günün deyimi',
                      style: t.textTheme.labelMedium?.copyWith(
                        color: t.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      e['en'] as String,
                      style: headword(context, size: 24),
                    ),
                    if (_open) ...[
                      const SizedBox(height: 6),
                      Text(
                        e['tr'] as String,
                        style: t.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        e['ex'] as String,
                        style: t.textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ] else
                      Text(
                        'Anlamı için dokun',
                        style: t.textTheme.bodySmall?.copyWith(
                          color: t.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Dinle',
                onPressed: () => Speech.sayTts(e['en'] as String),
                icon: const Icon(Icons.volume_up_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
