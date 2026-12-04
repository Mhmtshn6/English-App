import 'word.dart';

/// Kelime paketi bilgisi (index.json içindeki bir satır).
class PackInfo {
  final String id;
  final String title;
  final String lvl;
  final String desc;
  final int count;
  final int version;
  final bool offline; // uygulamayla birlikte gelir
  final int bytes;

  const PackInfo({
    required this.id,
    required this.title,
    required this.lvl,
    required this.desc,
    required this.count,
    required this.version,
    required this.offline,
    this.bytes = 0,
  });

  factory PackInfo.fromJson(Map<String, dynamic> j) => PackInfo(
    id: j['id'] as String,
    title: j['title'] as String,
    lvl: j['lvl'] as String,
    desc: (j['desc'] ?? '') as String,
    count: (j['count'] ?? 0) as int,
    version: (j['version'] ?? 1) as int,
    offline: (j['offline'] ?? false) as bool,
    bytes: (j['bytes'] ?? 0) as int,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'lvl': lvl,
    'desc': desc,
    'count': count,
    'version': version,
    'offline': offline,
    'bytes': bytes,
  };
}

/// İndirilmiş / yüklü paket.
class InstalledPack {
  final String id;
  final int version;
  final List<Word> words;
  const InstalledPack(this.id, this.version, this.words);

  /// Paket JSON'unu doğrular; bozuksa hata fırlatır.
  factory InstalledPack.fromJson(Map<String, dynamic> j) {
    final id = j['id'] as String;
    final words = (j['words'] as List)
        .map((e) => Word.fromJson(e as Map<String, dynamic>))
        .where((w) => w.id.isNotEmpty && w.en.isNotEmpty && w.tr.isNotEmpty)
        .toList();
    if (words.isEmpty) throw const FormatException('Paket boş');
    return InstalledPack(id, (j['version'] ?? 1) as int, words);
  }
}
