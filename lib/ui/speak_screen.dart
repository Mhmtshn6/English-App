import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../app_state.dart';
import '../logic/companion.dart';
import '../logic/groups.dart';
import '../logic/speaking.dart';
import '../logic/srs.dart';
import '../models/word.dart';
import '../services/speech.dart';
import 'common.dart';
import 'ghost.dart';

/// Sesli pratik (Beta): kelimeyi söyle, telefonun ses tanıması dinlesin.
class SpeakScreen extends StatefulWidget {
  const SpeakScreen({super.key});
  @override
  State<SpeakScreen> createState() => _SpeakScreenState();
}

enum _Phase { loading, unavailable, ready, listening, right, wrong }

class _SpeakScreenState extends State<SpeakScreen> {
  final _stt = SpeechToText();
  _Phase _phase = _Phase.loading;
  List<Word> _queue = [];
  int _total = 0;
  int _good = 0;
  int _tries = 0;
  String _heard = '';
  Timer? _next;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    final s = AppScope.read(context);
    var words = s.groupWords(s.studyGroup);
    if (words.isEmpty) words = s.groupWords(WordGroup.review);
    if (words.isEmpty) words = s.groupWords(WordGroup.fresh);
    _queue = words.take(10).toList();
    _total = _queue.length;
    var ok = false;
    try {
      ok = await _stt.initialize(
        onError: (_) {
          if (mounted && _phase == _Phase.listening) _finishListening();
        },
        onStatus: (st) {
          if (mounted && st == 'done' && _phase == _Phase.listening) {
            _finishListening();
          }
        },
      );
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() => _phase = ok ? _Phase.ready : _Phase.unavailable);
  }

  @override
  void dispose() {
    _next?.cancel();
    _stt.cancel();
    super.dispose();
  }

  Word? get _current => _queue.isEmpty ? null : _queue.first;

  Future<void> _listen() async {
    if (_current == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      _phase = _Phase.listening;
      _heard = '';
    });
    await _stt.listen(
      onResult: _onResult,
      listenOptions: SpeechListenOptions(
        localeId: Speech.accent == 'uk' ? 'en_GB' : 'en_US',
        partialResults: true,
        cancelOnError: true,
        listenFor: const Duration(seconds: 6),
        pauseFor: const Duration(seconds: 2),
      ),
    );
  }

  void _onResult(SpeechRecognitionResult r) {
    if (!mounted || _phase != _Phase.listening) return;
    final alts = [for (final a in r.alternates) a.recognizedWords];
    setState(() => _heard = r.recognizedWords);
    if (spokenMatches(_current!.en, alts)) {
      _stt.stop();
      _judge(true);
    } else if (r.finalResult) {
      _judge(false);
    }
  }

  void _finishListening() =>
      _judge(spokenMatches(_current?.en ?? '', [_heard]));

  void _judge(bool ok) {
    if (_phase != _Phase.listening) return;
    final w = _current!;
    _tries++;
    final s = AppScope.read(context);
    if (ok) {
      HapticFeedback.mediumImpact();
      // İlk denemede doğru = biliyorum, ikinci denemede = emin değilim.
      showEvents(
        context,
        s.answer(w.id, _tries == 1 ? Grade.know : Grade.unsure),
      );
      _good++;
      setState(() => _phase = _Phase.right);
      _next = Timer(const Duration(milliseconds: 1100), _advance);
    } else {
      setState(() => _phase = _Phase.wrong);
    }
  }

  void _advance() {
    if (!mounted) return;
    setState(() {
      if (_queue.isNotEmpty) _queue.removeAt(0);
      _tries = 0;
      _heard = '';
      _phase = _Phase.ready;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Sesli pratik'),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: c.turquoise.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'BETA',
                style: t.textTheme.labelSmall?.copyWith(
                  color: c.turquoise,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Readable(
          max: 560,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              GhostSays(
                _say(),
                size: 56,
                mood: switch (_phase) {
                  _Phase.right => GhostMood.happy,
                  _Phase.wrong || _Phase.unavailable => GhostMood.sad,
                  _ => GhostMood.idle,
                },
              ),
              const SizedBox(height: 12),
              _BetaNote(),
              const SizedBox(height: 16),
              ..._content(context),
            ],
          ),
        ),
      ),
    );
  }

  String _say() => switch (_phase) {
    _Phase.loading => 'Mikrofonu hazırlıyorum...',
    _Phase.unavailable => 'Bu cihazda ses tanımayı açamadım. Mikrofon ve konuşma tanıma iznini verdiğinden emin ol.',
    _Phase.ready when _current == null =>
      'Bitti! $_total kelimeden $_good tanesini doğru söyledin.',
    _Phase.ready => 'Önce dinle, sonra mikrofona bas ve kelimeyi söyle.',
    _Phase.listening => 'Dinliyorum...',
    _Phase.right => 'Harika telaffuz!',
    _Phase.wrong =>
      _heard.isEmpty
          ? 'Bir şey duyamadım. Biraz daha yüksek sesle tekrar dener misin?'
          : 'Tam anlayamadım. Bir daha dinleyip tekrar dene.',
  };

  List<Widget> _content(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    final w = _current;
    if (_phase == _Phase.loading) {
      return const [Center(child: CircularProgressIndicator())];
    }
    if (_phase == _Phase.unavailable) {
      return [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Geri dön'),
        ),
      ];
    }
    if (w == null) {
      return [
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const SpeakScreen()),
          ),
          child: const Text('Yeni tur'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Ana sayfaya dön'),
        ),
      ];
    }
    final listening = _phase == _Phase.listening;
    return [
      Text(
        '${_total - _queue.length + 1} / $_total',
        textAlign: TextAlign.center,
        style: t.textTheme.labelLarge?.copyWith(
          color: t.colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 8),
      TileFrame(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      w.en,
                      textAlign: TextAlign.center,
                      style: headword(context, size: 38),
                    ),
                  ),
                  SpeakButton(w.en),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                w.tr,
                style: t.textTheme.titleMedium?.copyWith(color: c.turquoise),
              ),
              if (_heard.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  'Duyduğum: "$_heard"',
                  textAlign: TextAlign.center,
                  style: t.textTheme.bodyMedium?.copyWith(
                    color: _phase == _Phase.right
                        ? c.green
                        : t.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      const SizedBox(height: 24),
      Center(
        child: Semantics(
          button: true,
          label: listening ? 'Dinliyor' : 'Mikrofona bas ve söyle',
          child: GestureDetector(
            onTap: listening || _phase == _Phase.right ? null : _listen,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: listening ? 104 : 92,
              height: listening ? 104 : 92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _phase == _Phase.right
                    ? c.green
                    : listening
                    ? c.bole
                    : c.cobalt,
                boxShadow: listening
                    ? [
                        BoxShadow(
                          color: c.bole.withValues(alpha: 0.35),
                          blurRadius: 24,
                          spreadRadius: 6,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                _phase == _Phase.right
                    ? Icons.check_rounded
                    : listening
                    ? Icons.graphic_eq_rounded
                    : Icons.mic_rounded,
                color: Colors.white,
                size: 44,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Text(
        listening ? 'Şimdi söyle...' : 'Bas ve söyle',
        textAlign: TextAlign.center,
        style: t.textTheme.bodyMedium?.copyWith(
          color: t.colorScheme.onSurfaceVariant,
        ),
      ),
      if (_phase == _Phase.wrong) ...[
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _advance,
                child: const Text('Geç'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: _listen,
                child: const Text('Tekrar dene'),
              ),
            ),
          ],
        ),
      ],
    ];
  }
}

class _BetaNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: c.turquoise.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.science_outlined, size: 20, color: c.turquoise),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Beta: Bu özellik yeni, bazen kelimeni yanlış anlayabilir. '
              'Gördüğün hataları bize yazarsan $ghostName ile birlikte düzeltiriz. '
              'Geri bildirimlerini bekliyoruz!',
              style: t.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
