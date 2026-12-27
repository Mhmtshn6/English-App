import 'package:flutter/material.dart';

class AppSettings {
  Set<String> levels;
  int dailyGoal;
  int newPerDay;
  bool lockEnabled;
  int lockEveryN;
  bool onboarded;
  // Bubu'nun tanıtım turu görüldü mü
  bool introSeen;
  // Ana sayfa bölüm tanıtımı izlendi mi
  bool tourSeen;

  /// Bubu'nun tanıttığı bölümler.
  Set<String> seenIntros;
  // Hızlı tur (30 saniye) rekoru
  int quickBest;
  // Hatırlatma saati kullanıcının çalıştığı saate göre kendiliğinden ayarlansın
  bool smartReminder;
  // App Store / Play puan isteği: kaç kez soruldu, en son hangi gün
  int reviewAsks;
  String reviewLastDay;
  String likeAnswer; // '', 'yes', 'no' (Bi Bak'ı beğendin mi?)
  int tileColor; // 0 karışık, 1..6 tek renk (evdeki çini rengi)
  Map<String, int> gameBest; // oyun rekorları
  int gamesPlayed; // oynanan oyun sayısı
  String dailyWord; // 'gün|kelimeId|durum|deneme' (Günün kelimesi)
  String likeLastDay;
  String jokers; // 'gün|tr:1,letter:1' (kalan joker hakları)
  String grammarLives; // 'can|sonKayıpMs|reklamGünü' (dilbilgisi canı)
  List<String> grammarWrong; // yanlış yapılan ada soruları (tekrar sorulacak)
  bool tts;
  ThemeMode themeMode;
  // Renk teması (AppPalette.id)
  String palette;
  // İnternet
  bool online;
  // İsimsiz kullanım verisi paylaşılsın mı
  bool shareStats;
  String packBaseUrl; // boşsa varsayılan sunucu
  // Hatırlatıcı
  bool reminders;
  int reminderHour;
  int reminderMinute;
  // Hedef: 'yds', 'ielts', 'genel', 'is' (boş = seçilmedi)
  String goal;
  // Sınav tarihi (gün anahtarı, yyyy-MM-dd); boşsa yok
  String examDay;
  // Ana sayfada seçili çalışma grubu: 'new' | 'hard' | 'review'
  String studyGroup;
  // Kilit ekranı / widget hangi gruptan gösterilsin: 'auto' | 'new' | 'hard' | 'review'
  String widgetGroup;
  // iPhone widget'ında kelime kaç dakikada bir değişsin; 0 = yalnızca cevap verince
  int widgetMinutes;

  static const cefrLevels = ['A1', 'A2', 'B1', 'B2', 'C1'];
  static const topicLevels = ['YDS', 'IELTS', 'PHR', 'DAY'];
  static const allLevels = [...cefrLevels, ...topicLevels];

  /// Hedefler: kimlik, başlık, açıklama.
  static const goals = [
    ('yds', 'YDS / YÖKDİL', 'Akademik kelimeler, boşluk doldurma'),
    ('ielts', 'IELTS / TOEFL', 'Akademik konular ve dinleme'),
    ('genel', 'Genel İngilizce', 'Günlük hayat ve konuşma'),
    ('is', 'İş İngilizcesi', 'Toplantı, e-posta, iş hayatı'),
  ];

  static String goalName(String g) =>
      goals.firstWhere((x) => x.$1 == g, orElse: () => ('', '', '')).$2;

  /// Hedef ve seviyeye göre önerilen paketler (sırayla indirilir).
  static List<String> recommendedPacks(String goal, String level) {
    const byLevel = {
      'A1': ['a2_2'],
      'A2': ['a2_2', 'b1_plus'],
      'B1': ['b1_plus', 'b1_2', 'b2_plus'],
      'B2': ['b2_plus', 'b2_2', 'c1_plus'],
      'C1': ['c1_plus', 'c1_2'],
    };
    final base = byLevel[level] ?? const <String>[];
    return switch (goal) {
      'yds' => ['yds', 'yds_2', 'yds_3', ...base],
      'ielts' => ['ielts', 'ielts_2', ...base],
      'is' => ['business', 'daily', 'daily_2', ...base],
      _ => [...base, 'daily', 'phrasal'],
    };
  }

  /// Hedefe göre çalışılacak seviye/konu kodları.
  static Set<String> levelsFor(String goal, String level) {
    const order = cefrLevels;
    final i = order.indexOf(level);
    final cefr = {level, if (i >= 0 && i < order.length - 1) order[i + 1]};
    return switch (goal) {
      'yds' => {'YDS', ...cefr},
      'ielts' => {'IELTS', ...cefr},
      'is' => {'DAY', ...cefr},
      _ => {...cefr, 'DAY'},
    };
  }

  static String levelName(String l) => switch (l) {
    'YDS' => 'YDS',
    'IELTS' => 'IELTS',
    'PHR' => 'Phrasal',
    'DAY' => 'Günlük',
    'MY' => 'Benim',
    'GOREV' => 'Görev',
    'SEHIR' => 'Şehir',
    'CUMLE' => 'Cümle',
    _ => l,
  };

  AppSettings({
    Set<String>? levels,
    this.dailyGoal = 20,
    this.newPerDay = 10,
    this.lockEnabled = false,
    this.lockEveryN = 1,
    this.onboarded = false,
    this.introSeen = false,
    this.tourSeen = false,
    Set<String>? seenIntros,
    this.quickBest = 0,
    this.smartReminder = true,
    this.reviewAsks = 0,
    this.reviewLastDay = '',
    this.likeAnswer = '',
    this.tileColor = 0,
    Map<String, int>? gameBest,
    this.gamesPlayed = 0,
    this.dailyWord = '',
    this.likeLastDay = '',
    this.jokers = '',
    this.grammarLives = '',
    List<String>? grammarWrong,
    this.tts = true,
    this.themeMode = ThemeMode.system,
    this.palette = 'lacivert',
    this.online = true,
    this.shareStats = true,
    this.packBaseUrl = '',
    this.reminders = true,
    this.reminderHour = 20,
    this.reminderMinute = 0,
    this.goal = '',
    this.examDay = '',
    this.studyGroup = 'new',
    this.widgetGroup = 'auto',
    this.widgetMinutes = 0,
  }) : levels = levels ?? {'A1', 'A2'},
       gameBest = gameBest ?? {},
       seenIntros = seenIntros ?? {},
       grammarWrong = grammarWrong ?? [];

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
    levels: {
      ...(j['levels'] as List? ?? ['A1', 'A2']).cast<String>(),
    },
    dailyGoal: (j['dailyGoal'] ?? 20) as int,
    newPerDay: (j['newPerDay'] ?? 10) as int,
    lockEnabled: (j['lockEnabled'] ?? false) as bool,
    lockEveryN: (j['lockEveryN'] ?? 1) as int,
    onboarded: (j['onboarded'] ?? false) as bool,
    introSeen: (j['introSeen'] ?? false) as bool,
    tourSeen: (j['tourSeen'] ?? false) as bool,
    seenIntros: {...(j['seenIntros'] as List? ?? const []).cast<String>()},
    quickBest: (j['quickBest'] ?? 0) as int,
    smartReminder: (j['smartReminder'] ?? true) as bool,
    reviewAsks: (j['reviewAsks'] ?? 0) as int,
    reviewLastDay: (j['reviewLastDay'] ?? '') as String,
    likeAnswer: (j['likeAnswer'] ?? '') as String,
    tileColor: (j['tileColor'] ?? 0) as int,
    gameBest: {
      for (final e in ((j['gameBest'] as Map?) ?? const {}).entries)
        e.key as String: (e.value as num).toInt(),
    },
    gamesPlayed: (j['gamesPlayed'] ?? 0) as int,
    dailyWord: (j['dailyWord'] ?? '') as String,
    likeLastDay: (j['likeLastDay'] ?? '') as String,
    jokers: (j['jokers'] ?? '') as String,
    grammarLives: (j['grammarLives'] ?? '') as String,
    grammarWrong: [...(j['grammarWrong'] as List? ?? const []).cast<String>()],
    tts: (j['tts'] ?? true) as bool,
    themeMode: ThemeMode.values[(j['theme'] ?? 0) as int],
    palette: (j['palette'] ?? 'lacivert') as String,
    online: (j['online'] ?? true) as bool,
    shareStats: (j['shareStats'] ?? true) as bool,
    packBaseUrl: (j['packBaseUrl'] ?? '') as String,
    reminders: (j['reminders'] ?? true) as bool,
    reminderHour: (j['reminderHour'] ?? 20) as int,
    reminderMinute: (j['reminderMinute'] ?? 0) as int,
    goal: (j['goal'] ?? '') as String,
    examDay: (j['examDay'] ?? '') as String,
    studyGroup: (j['studyGroup'] ?? 'new') as String,
    widgetGroup: (j['widgetGroup'] ?? 'auto') as String,
    widgetMinutes: (j['widgetMinutes'] ?? 0) as int,
  );

  Map<String, dynamic> toJson() => {
    'levels': levels.toList(),
    'dailyGoal': dailyGoal,
    'newPerDay': newPerDay,
    'lockEnabled': lockEnabled,
    'lockEveryN': lockEveryN,
    'onboarded': onboarded,
    'introSeen': introSeen,
    'tourSeen': tourSeen,
    'seenIntros': seenIntros.toList(),
    'quickBest': quickBest,
    'smartReminder': smartReminder,
    'reviewAsks': reviewAsks,
    'reviewLastDay': reviewLastDay,
    'likeAnswer': likeAnswer,
    'tileColor': tileColor,
    'gameBest': gameBest,
    'gamesPlayed': gamesPlayed,
    'dailyWord': dailyWord,
    'likeLastDay': likeLastDay,
    'jokers': jokers,
    'grammarLives': grammarLives,
    'grammarWrong': grammarWrong,
    'tts': tts,
    'theme': themeMode.index,
    'palette': palette,
    'online': online,
    'shareStats': shareStats,
    'packBaseUrl': packBaseUrl,
    'reminders': reminders,
    'reminderHour': reminderHour,
    'reminderMinute': reminderMinute,
    'goal': goal,
    'examDay': examDay,
    'studyGroup': studyGroup,
    'widgetGroup': widgetGroup,
    'widgetMinutes': widgetMinutes,
  };
}
