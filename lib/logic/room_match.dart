import 'dart:math' as math;

import 'word_puzzle.dart';

/// Odadaki maçın durumu. Sunucu yalnızca hamleleri sırayla saklar; iki telefon
/// da aynı hamleleri aynı tohumla uygulayıp aynı tahtaya varır.
///
/// Hamleler: `g:kelime` tahmin, `t` süre doldu, `n` sonraki kelime.
class RoomMatch {
  final List<String> words;
  final int seed;
  final score = [0, 0];
  late PuzzleRound round;

  RoomMatch(this.words, this.seed) {
    round = _make(0);
  }

  PuzzleRound _make(int i) => PuzzleRound(
    words[i],
    index: i,
    duel: true,
    rng: math.Random(seed + i),
  );

  bool get lastRound => round.index + 1 >= words.length;
  bool get finished => lastRound && round.over;

  /// [player] oyuncusunun hamlesini uygular. Geçersiz ya da sırasız hamle yok
  /// sayılır (false).
  bool apply(int player, String move) {
    if (move == 'n') {
      if (!round.over || lastRound) return false;
      round = _make(round.index + 1);
      return true;
    }
    if (round.over) return false;
    if (move == 't') {
      // Sırası gelen gönderir; bağlantısı koptuysa rakip de gönderebilir.
      round.timeOut();
    } else {
      if (!move.startsWith('g:') || player != round.turn) return false;
      final guess = move.substring(2);
      if (round.reject(guess) != null) return false;
      round.guess(guess);
    }
    final w = round.winner;
    if (round.over && w != null) score[w] += round.points;
    return true;
  }
}
