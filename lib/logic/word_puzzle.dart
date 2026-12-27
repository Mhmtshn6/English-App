import 'dart:math' as math;

import 'dictionary.dart';

/// Kelime bulmaca kuralları (ekrandan bağımsız).
///
/// İlk harf açık gelir, kelime için 5 satır vardır. Her tahmin ve her süre
/// dolması bir satır harcar. İki kişide süresi dolan sırayı kaybeder ve
/// rakibe bir harf açılır; 5 satır biterse rakip bir harf daha görüp tek
/// atışlık "kapma" hakkı alır. Son iki kelime çift puandır.
enum LetterState { absent, present, correct }

/// [guess] ile [target] aynı uzunlukta olmalı.
List<LetterState> evalGuess(String guess, String target) {
  final res = List.filled(target.length, LetterState.absent);
  final left = target.split('');
  for (var i = 0; i < target.length; i++) {
    if (guess[i] == target[i]) {
      res[i] = LetterState.correct;
      left[i] = '';
    }
  }
  for (var i = 0; i < target.length; i++) {
    if (res[i] == LetterState.absent) {
      final k = left.indexOf(guess[i]);
      if (k >= 0) {
        res[i] = LetterState.present;
        left[k] = '';
      }
    }
  }
  return res;
}

/// Turların harf sayıları.
const puzzleLengths = [4, 4, 5, 5, 6, 6];
const puzzleRows = 5;

class PuzzleRound {
  final String target;
  final int index; // kaçıncı kelime (0'dan)
  final bool duel;

  /// Kullanılan satırlar; süre dolan satır boş metindir.
  final List<String> rows = [];

  /// Açık harflerin yerleri (ilki hep açık).
  final Set<int> open = {0};

  /// Sırası gelen oyuncu (0 ya da 1).
  int turn;
  bool stealing = false;
  bool over = false;

  /// Bilen oyuncu ve aldığı puan.
  int? winner;
  int points = 0;

  final math.Random _rng;

  PuzzleRound(
    this.target, {
    this.index = 0,
    this.duel = false,
    math.Random? rng,
  }) : turn = duel ? index % 2 : 0,
       _rng = rng ?? math.Random();

  bool get doublePoints => index >= puzzleLengths.length - 2;
  int get maxRows => puzzleRows + (stealing ? 1 : 0);

  int get nextPoints =>
      (stealing ? 100 : (puzzleRows - rows.length) * 100) *
      (doublePoints ? 2 : 1);

  /// İpucu: doğru yeri henüz bilinmeyen bir harfi açar. En az bir harf
  /// kapalı kalır.
  void openLetter() {
    final known = {...open};
    for (final g in rows) {
      for (var i = 0; i < g.length; i++) {
        if (g[i] == target[i]) known.add(i);
      }
    }
    final free = [
      for (var i = 0; i < target.length; i++)
        if (!known.contains(i)) i,
    ];
    if (free.length > 1) open.add(free[_rng.nextInt(free.length)]);
  }

  /// Tahmin kabul edilir mi: doğru uzunluk, doğru ilk harf, en az bir sesli
  /// (rastgele harf dizisiyle yoklamayı azaltır).
  String? reject(String guess) {
    if (guess.length < target.length) return '${target.length} harf gerekli';
    if (guess[0] != target[0]) return 'Kelime açık harfle başlamalı';
    if (guess != target && !Dictionary.knows(guess)) {
      return 'Sözlükte böyle bir kelime yok';
    }
    return null;
  }

  void guess(String g) {
    if (over || reject(g) != null) return;
    final pts = nextPoints;
    rows.add(g);
    if (g == target) {
      over = true;
      winner = turn;
      points = pts;
    } else {
      _checkEnd();
    }
  }

  void timeOut() {
    if (over) return;
    rows.add('');
    final passed = duel && !stealing && rows.length < puzzleRows;
    if (passed) {
      turn = 1 - turn;
      openLetter();
    }
    _checkEnd();
  }

  void _checkEnd() {
    if (rows.length < maxRows) return;
    if (duel && !stealing) {
      stealing = true;
      turn = 1 - turn;
      openLetter();
    } else {
      over = true;
    }
  }
}
