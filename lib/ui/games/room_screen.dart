import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_state.dart';
import '../../logic/game_words.dart';
import '../../services/room_client.dart';
import '../ghost.dart';
import 'game_common.dart';
import 'puzzle_game.dart';

/// Oda lobisi: biri oda kurar, öteki numarayı yazıp katılır; ikisi de kendi
/// telefonundan Kelime bulmacayı sırayla oynar.
class RoomScreen extends StatefulWidget {
  /// true: oda hemen kurulur. false: numara yazıp katılma ekranı.
  final bool host;
  const RoomScreen({super.key, required this.host});
  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  final _code = TextEditingController();
  RoomClient? _room; // kurulan oda, rakip bekleniyor
  Timer? _poll;
  bool _busy = false;
  bool _handedOver = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.host) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _create());
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    if (!_handedOver) _room?.leave();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() job) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await job();
    } on RoomException catch (e) {
      if (mounted) _error = e.message;
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _create() => _run(() async {
    final s = AppScope.read(context);
    final words = PuzzleGame.drawWords(s);
    final room = await RoomClient.create(math.Random().nextInt(1 << 30), [
      for (final w in words) w.en,
    ]);
    if (!mounted) {
      room.leave();
      return;
    }
    _room = room;
    _poll = Timer.periodic(const Duration(milliseconds: 1500), (_) => _check());
  });

  Future<void> _check() async {
    final state = await _room?.state();
    if (!mounted || _handedOver || state == null) return;
    if (state.closed) {
      _poll?.cancel();
      setState(() {
        _room = null;
        _error = 'Oda kapandı. Yeniden kur.';
      });
    } else if (state.joined) {
      _start(_room!, state);
    }
  }

  Future<void> _join() => _run(() async {
    final code = _code.text.trim();
    if (code.length != 4) {
      throw const RoomException('4 haneli oda numarasını yaz.');
    }
    final room = await RoomClient.join(code);
    final state = await room.state();
    if (!mounted) return;
    if (state == null || state.closed) {
      throw const RoomException('Odaya bağlanılamadı.');
    }
    _start(room, state);
  });

  void _start(RoomClient room, RoomState state) {
    final s = AppScope.read(context);
    final known = {for (final w in GameWords.puzzlePool(s)) w.en};
    if (!state.words.every(known.contains)) {
      room.leave();
      _poll?.cancel();
      setState(() {
        _room = null;
        _error = 'İki telefonda da uygulama güncel olmalı.';
      });
      return;
    }
    _handedOver = true;
    _poll?.cancel();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => PuzzleGame(room: room, roomState: state),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final room = _room;
    return GameShell(
      title: widget.host ? 'Oda kur' : 'Odaya katıl',
      say: room == null ? 'Karşılıklı oynayalım!' : 'Arkadaşını bekliyorum...',
      mood: GhostMood.happy,
      child: ListView(
        children: [
          const SizedBox(height: 8),
          if (room != null) ...[
            Text(
              'Oda numaran',
              textAlign: TextAlign.center,
              style: t.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              room.code,
              textAlign: TextAlign.center,
              style: t.textTheme.displayLarge?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: 10,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Arkadaşın Oyunlar ekranında "Odaya katıl" deyip bu numarayı yazsın. '
              'Katılınca oyun kendiliğinden başlar.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const LinearProgressIndicator(),
          ] else if (widget.host) ...[
            const SizedBox(height: 40),
            if (_busy)
              const Center(child: CircularProgressIndicator())
            else
              FilledButton.icon(
                onPressed: _create,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Tekrar dene'),
              ),
          ] else ...[
            Text(
              'Arkadaşının ekranındaki 4 haneli numarayı yaz.',
              textAlign: TextAlign.center,
              style: t.textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _code,
              autofocus: true,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              style: t.textTheme.headlineMedium,
              decoration: const InputDecoration(
                hintText: 'Oda numarası',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _join(),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: _busy ? null : _join,
              icon: const Icon(Icons.login_rounded),
              label: const Text('Odaya katıl'),
            ),
          ],
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: t.colorScheme.error),
              ),
            ),
        ],
      ),
    );
  }
}
