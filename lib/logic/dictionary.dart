/// İngilizce sözlük: kelime oyunlarında uydurma tahminleri ayıklar.
/// `assets/dictionary.txt`, kamu malı ENABLE listesinin 4–6 harfli kelimeleri.
class Dictionary {
  static Set<String> words = {};

  /// Sözlük yüklenmemişse hiçbir tahmin engellenmez.
  static bool knows(String w) => words.isEmpty || words.contains(w);
}
