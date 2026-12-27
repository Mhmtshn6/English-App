import 'config.dart' as config;

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'logic/journey.dart';
import 'logic/badges.dart';
import 'logic/companion.dart';
import 'logic/confusables.dart';
import 'logic/placement.dart';
import 'logic/daily_task.dart';
import 'logic/dictionary.dart';
import 'logic/game_words.dart';
import 'services/usage.dart';
import 'logic/groups.dart';
import 'logic/picker.dart';
import 'logic/special_days.dart';
import 'logic/srs.dart';
import 'logic/stats.dart';
import 'logic/themes.dart';
import 'models/pack.dart';
import 'models/settings.dart';
import 'models/word.dart';
import 'platform/lock_bridge.dart';
import 'services/online.dart';
import 'services/reminders.dart';

/// Uygulamanın tüm durumu. Her şey cihazda saklanır, internet gerekmez.
class AppState extends ChangeNotifier {
  AppState({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  DateTime get now => _clock();

  late SharedPreferences _prefs;
  bool loaded = false;

  /// Varsayılan paket sunucusu. Proje GitHub'a yüklenince buraya
  /// `https://raw.githubusercontent.com/<kullanıcı>/<repo>/main/packs/` yazılır.
  /// Paketlerin internetteki adresi (bkz. config.dart).
  /// Web sürümünde uygulamanın kendi klasöründeki packs/ kullanılır (aynı site).
  static const siteUrl = config.siteUrl;
  static String get defaultPackBaseUrl =>
      kIsWeb ? Uri.base.resolve('packs/').toString() : '${siteUrl}packs/';

  List<Word> builtinWords = [];
  List<Word> customWords = [];
  Map<String, InstalledPack> installedPacks = {};
  List<PackInfo> packIndex = [];
  List<Word> _allWords = [];
  List<Word> get words => _allWords;

  /// Yalnızca kelime bulmacada çıkan ek kelimeler (öğrenme listesine girmez).
  List<Word> puzzleExtra = [];
  Map<String, Word> _byId = {};
  Map<String, CardState> cards = {};
  Stats stats = Stats();
  AppSettings settings = AppSettings();
  Map<String, int> _newByDay = {};

  /// Bubu'nun evi ve günün görevi.
  House house = House();
  DailyTask? _task;

  /// Günlük görevin ayrı kaynağı (normal paketlerde olmayan kelime ve cümleler).
  TaskPool taskPool = TaskPool.empty;

  /// Türkiye yolculuğundaki şehir kelimeleri (görülen şehirler çalışmaya girer).
  List<Word> cityWords = [];
  List<Word> cityWordsOf(int plate) => [
    for (final w in cityWords)
      if (w.id.startsWith('city_${plate}_')) w,
  ];

  /// Görevdeki maddenin türü (havuz dışı eski görevlerde null).
  TaskMeta? taskMeta(String id) => taskPool.meta[id];
  bool isSentence(String id) => taskPool.meta[id]?.sentence ?? false;

  /// Yeni açılan rozetler (arayüz gösterince temizler).
  final List<Achievement> freshBadges = [];

  Word? wordById(String id) => _byId[id];

  // ---------- Yükleme / kaydetme ----------
  Future<void> load({String? assetJson}) async {
    _prefs = await SharedPreferences.getInstance();
    final raw =
        assetJson ?? await rootBundle.loadString('assets/words/core.json');
    builtinWords = (jsonDecode(raw) as List)
        .map((e) => Word.fromJson(e as Map<String, dynamic>))
        .toList();
    customWords = (_decode('custom_words') as List? ?? [])
        .map((e) => Word.fromJson(e as Map<String, dynamic>, custom: true))
        .toList();
    await _loadPacks();
    await _loadPuzzleWords();
    await _loadTaskPool();
    try {
      cityWords = await loadCityWords();
    } catch (_) {}
    _reindex();
    cards = {
      for (final e in (_decode('cards') as List? ?? []))
        (e['w'] as String): CardState.fromJson(e as Map<String, dynamic>),
    };
    final s = _decode('stats');
    if (s is Map<String, dynamic>) stats = Stats.fromJson(s);
    final st = _decode('settings');
    if (st is Map<String, dynamic>) settings = AppSettings.fromJson(st);
    await _prefs.remove('ai_key');
    final nb = _decode('new_by_day');
    if (nb is Map) {
      _newByDay = nb.map((k, v) => MapEntry(k as String, v as int));
    }
    _loadProgress(_decode('progress'));

    await LockBridge.init();
    await syncFromLockScreen(push: false);
    loaded = true;
    notifyListeners();
    unawaited(pushQueue());
    unawaited(rescheduleReminders());
    // İnternet varsa paket listesini arka planda tazele.
    if (settings.online) {
      unawaited(refreshPackIndex());
      unawaited(refreshTaskPool());
    }
  }

  /// Görev havuzu: uygulamayla gelen dosya; internetten daha yenisi
  /// indirildiyse o kullanılır.
  Future<void> _loadTaskPool() async {
    TaskPool? best;
    try {
      best = TaskPool.fromJson(
        jsonDecode(await rootBundle.loadString('assets/tasks/pool.json'))
            as Map<String, dynamic>,
      );
    } catch (_) {}
    final cached = _decode('task_pool_remote');
    if (cached is Map<String, dynamic>) {
      try {
        final r = TaskPool.fromJson(cached);
        if (!r.isEmpty && r.version > (best?.version ?? 0)) best = r;
      } catch (_) {}
    }
    taskPool = best ?? TaskPool.empty;
  }

  /// Sitedeki görev havuzunu (tasks.json) kontrol eder; yeniyse saklar.
  Future<void> refreshTaskPool() async {
    if (!packServerConfigured) return;
    try {
      final j = await Online.fetchJson('${packBaseUrl}tasks.json');
      final p = TaskPool.fromJson(j);
      if (p.isEmpty || p.version <= taskPool.version) return;
      await _prefs.setString('task_pool_remote', jsonEncode(j));
      taskPool = p;
      _reindex();
      notifyListeners();
    } catch (_) {
      // Sunucuda yoksa ya da internet yoksa uygulamadaki havuz kullanılır.
    }
  }

  // ---------- Kelime paketleri ----------
  String get packBaseUrl {
    var u = settings.packBaseUrl.trim();
    if (u.isEmpty) u = defaultPackBaseUrl;
    if (u.isNotEmpty && !u.endsWith('/')) u = '$u/';
    return u;
  }

  bool get packServerConfigured => packBaseUrl.isNotEmpty;

  Future<void> _loadPuzzleWords() async {
    final raw = await rootBundle.loadString('assets/puzzle_words.txt');
    puzzleExtra = [
      for (final line in const LineSplitter().convert(raw))
        if (line.split(':') case [final en, final tr])
          Word(id: 'pz_$en', en: en, tr: tr, lvl: puzzleWordLevel),
    ];
    final dict = await rootBundle.loadString('assets/dictionary.txt');
    Dictionary.words = {
      ...const LineSplitter().convert(dict),
      for (final w in puzzleExtra) w.en,
    };
  }

  Future<void> _loadPacks() async {
    // Uygulamayla gelen paket listesi
    final bundled = jsonDecode(
      await rootBundle.loadString('assets/packs/index.json'),
    ) as Map<String, dynamic>;
    final byId = <String, PackInfo>{
      for (final p in (bundled['packs'] as List))
        (p['id'] as String): PackInfo.fromJson(p as Map<String, dynamic>),
    };
    // Sunucudan daha önce alınmış liste (yeni paketler / sürümler)
    final remote = _decode('pack_index_remote');
    if (remote is Map<String, dynamic>) {
      for (final p in (remote['packs'] as List? ?? [])) {
        final info = PackInfo.fromJson(p as Map<String, dynamic>);
        final old = byId[info.id];
        byId[info.id] = PackInfo(
          id: info.id,
          title: info.title,
          lvl: info.lvl,
          desc: info.desc,
          count: info.count,
          version: info.version,
          offline: old?.offline ?? false,
          bytes: info.bytes,
        );
      }
    }
    packIndex = byId.values.toList();

    installedPacks = {};
    for (final p in packIndex) {
      try {
        final stored = _prefs.getString('pack:${p.id}');
        if (stored != null) {
          installedPacks[p.id] = InstalledPack.fromJson(jsonDecode(stored));
        } else if (p.offline) {
          final raw = await rootBundle.loadString('assets/packs/${p.id}.json');
          installedPacks[p.id] = InstalledPack.fromJson(jsonDecode(raw));
        }
      } catch (e) {
        debugPrint('pack ${p.id}: $e');
      }
    }
  }

  PackInfo? packInfo(String id) =>
      packIndex.where((p) => p.id == id).firstOrNull;

  bool packHasUpdate(PackInfo p) {
    final inst = installedPacks[p.id];
    return inst != null && inst.version < p.version;
  }

  /// Sunucudaki paket listesini indirir. Hata mesajı ya da null döner.
  Future<String?> refreshPackIndex() async {
    if (!packServerConfigured) return 'Paket sunucusu ayarlanmadı.';
    try {
      final j = await Online.fetchJson('${packBaseUrl}index.json');
      if (j['packs'] is! List) return 'Sunucudaki paket listesi bozuk.';
      await _prefs.setString('pack_index_remote', jsonEncode(j));
      await _loadPacks();
      _reindex();
      notifyListeners();
      return null;
    } catch (e) {
      return 'Paket listesi alınamadı: internet bağlantını kontrol et.';
    }
  }

  /// Paketi indirir ve kurar. Hata mesajı ya da null döner.
  Future<String?> downloadPack(
    String id, {
    bool activate = true,
    bool notify = true,
  }) async {
    if (!packServerConfigured) return 'Paket sunucusu ayarlanmadı.';
    try {
      final j = await Online.fetchJson('$packBaseUrl$id.json');
      final pack = InstalledPack.fromJson(j);
      if (pack.id != id) return 'Paket kimliği uyuşmuyor.';
      await _prefs.setString('pack:$id', jsonEncode(j));
      installedPacks[id] = pack;
      // Paketin seviyesini çalışma listesine ekle.
      if (activate) {
        settings.levels.add(packInfo(id)?.lvl ?? pack.words.first.lvl);
      }
      if (notify) {
        _reindex();
        await _save();
        notifyListeners();
        _schedulePush();
      }
      return null;
    } on FormatException {
      return 'Paket dosyası bozuk.';
    } catch (e) {
      return 'İndirilemedi: internet bağlantını kontrol et.';
    }
  }

  /// Birden çok paketi sırayla indirir. [onProgress] (biten, toplam).
  /// Dönüş: indirilemeyen paket sayısı.
  Future<int> downloadPacks(
    List<String> ids, {
    bool activate = false,
    void Function(int done, int total)? onProgress,
  }) async {
    var failed = 0;
    bulkProgress = (0, ids.length);
    notifyListeners();
    for (var i = 0; i < ids.length; i++) {
      final err = await downloadPack(ids[i], activate: activate, notify: false);
      if (err != null) failed++;
      onProgress?.call(i + 1, ids.length);
      bulkProgress = (i + 1, ids.length);
      notifyListeners();
    }
    bulkProgress = null;
    _reindex();
    await _save();
    notifyListeners();
    _schedulePush();
    return failed;
  }

  /// Toplu indirme sürerken (biten, toplam); yoksa null.
  (int, int)? bulkProgress;

  /// Hedefe göre önerilen ama henüz yüklü olmayan paketler.
  List<String> get missingRecommended {
    final lvl = AppSettings.cefrLevels.firstWhere(
      settings.levels.contains,
      orElse: () => 'B1',
    );
    return AppSettings.recommendedPacks(settings.goal, lvl)
        .where((id) => packInfo(id) != null && !installedPacks.containsKey(id))
        .toList();
  }

  /// Henüz yüklü olmayan (veya güncellemesi olan) paketler.
  List<PackInfo> get missingPacks => packIndex
      .where((p) => !installedPacks.containsKey(p.id) || packHasUpdate(p))
      .toList();

  /// Bir paketin uygulamada kullanılan kelimeleri.
  List<Word> packWords(String id) {
    final p = installedPacks[id];
    if (p == null) return const [];
    final ids = {for (final w in p.words) w.id};
    return _allWords.where((w) => ids.contains(w.id)).toList();
  }

  /// Zorlandığın kelimeler: en az iki kez bilinemeyen, henüz öğrenilmemiş.
  List<Word> get hardWords {
    final byId = {for (final w in _allWords) w.id: w};
    final list =
        cards.values
            .where(
              (c) =>
                  !c.isMastered && c.wrong >= 2 && byId.containsKey(c.wordId),
            )
            .toList()
          ..sort((a, b) => b.wrong.compareTo(a.wrong));
    return [for (final c in list) byId[c.wordId]!];
  }

  /// Bir çalışma grubunun kelimeleri (çalışma sırasıyla).
  List<Word> groupWords(WordGroup g) => wordsInGroup(
    g,
    words: words,
    cards: cards,
    active: _active,
    nowMs: now.millisecondsSinceEpoch,
  );

  /// Ana sayfada seçili çalışma grubu.
  WordGroup get studyGroup =>
      WordGroup.byId(settings.studyGroup) ?? WordGroup.fresh;

  /// Şimdiye kadar görülen kelime sayısı.
  int get seenCount =>
      cards.values.where((c) => !c.isNew && _byId.containsKey(c.wordId)).length;

  // ---------- Bubu, günün görevi ve ev ----------
  void _loadProgress(dynamic j) {
    if (j is! Map) {
      house = House();
      _task = null;
      _studyMinutes = [];
      return;
    }
    house = House.fromJson(j['house'] as List?);
    final jr = j['journey'];
    if (jr is Map) {
      journeyPassed = ((jr['n'] ?? 0) as int).clamp(0, journeyTotal);
      _journeyPassedDay = jr['d'] as String?;
      _journeyShownDay = jr['s'] as String?;
    } else {
      journeyPassed = 0;
      _journeyPassedDay = null;
      _journeyShownDay = null;
    }
    _studyMinutes = [...(j['studyMin'] as List? ?? const []).cast<int>()];
    final t = j['task'];
    _task = t is Map<String, dynamic> ? DailyTask.fromJson(t) : null;
  }

  Map<String, dynamic> _progressJson() => {
    'house': house.toJson(),
    if (_task != null) 'task': _task!.toJson(),
    'studyMin': _studyMinutes,
    'journey': {
      'n': journeyPassed,
      'd': _journeyPassedDay,
      's': _journeyShownDay,
    },
  };

  // ---------- Türkiye yolculuğu ----------
  /// Geçilen şehir sayısı (plaka sırasıyla; 3 ise 01, 02, 03 geçildi).
  int journeyPassed = 0;
  String? _journeyPassedDay;
  String? _journeyShownDay;

  bool get journeyComplete => journeyPassed >= journeyTotal;

  /// Bugün bir şehir geçildi mi? Günde en fazla 1 şehir ilerlenir.
  bool get journeyTodayDone => _journeyPassedDay == dayKey(now);

  /// Bugünün şehri (plaka). Bugün geçildiyse o şehir, değilse sıradaki.
  int get journeyPlate => journeyTodayDone || journeyComplete
      ? journeyPassed.clamp(1, journeyTotal)
      : journeyPassed + 1;

  /// Açılış ekranı bugün gösterildi mi?
  bool get journeyShownToday => _journeyShownDay == dayKey(now);

  Future<void> markJourneyShown() async {
    _journeyShownDay = dayKey(now);
    await _save();
  }

  /// Şehir sınavı bitti: bugünün şehri geçilir (günde en fazla 1).
  Future<void> passJourneyCity() async {
    if (journeyTodayDone || journeyComplete) return;
    journeyPassed++;
    _journeyPassedDay = dayKey(now);
    _checkBadges();
    await _save();
    notifyListeners();
    _schedulePush();
    unawaited(rescheduleReminders());
  }

  /// Bugünün şehri "zor şehir" mi? Her 5. şehir zordur.
  bool get journeyHardToday => journeyPlate % 5 == 0;

  /// Şehir sınavındaki soru sayısı (zor şehirde 4, diğerlerinde 3).
  int get journeyQuizCount => journeyHardToday ? 4 : 3;

  /// Şehir sınavının kelimeleri. Şehirler geçildikçe seviye yükselir
  /// (her 20 ilde bir basamak); her 5. şehir zordur. Aynı gün aynı şehir için
  /// hep aynı kelimeler gelir.
  List<Word> journeyQuizWords() {
    const cefr = AppSettings.cefrLevels;
    var top = -1;
    for (var i = 0; i < cefr.length; i++) {
      if (settings.levels.contains(cefr[i])) top = i;
    }
    if (top < 0) top = 2;
    final plate = journeyPlate;
    final stage = ((plate - 1) ~/ 20).clamp(0, 4);
    const ramp = [
      [0, 0, 1],
      [0, 1, 1],
      [1, 1, 1],
      [1, 1, 2],
      [1, 2, 2],
    ];
    final offs = journeyHardToday ? const [1, 1, 2, 2] : ramp[stage];
    final rng = math.Random(dayKey(now).hashCode ^ plate);
    final pools = <String, List<Word>>{};
    List<Word> poolOf(String l) => pools.putIfAbsent(
      l,
      () => [
        for (final w in words)
          if (w.lvl == l && !(cards[w.id]?.isMastered ?? false)) w,
      ]..shuffle(rng),
    );
    final out = <Word>[];
    final ids = <String>{};
    for (final off in offs) {
      final p = poolOf(cefr[math.min(top + off, cefr.length - 1)]);
      while (p.isNotEmpty) {
        final w = p.removeLast();
        if (ids.add(w.id)) {
          out.add(w);
          break;
        }
      }
    }
    // Eksik kalırsa çalışılan kelimelerden tamamla.
    for (final w in optionPool) {
      if (out.length >= offs.length) break;
      if (ids.add(w.id)) out.add(w);
    }
    return out;
  }

  // ---------- Akıllı hatırlatma ----------
  /// Son günlerde günün ilk cevabının verildiği dakika (gece yarısından beri).
  List<int> _studyMinutes = [];

  /// Günün ilk cevabıysa çalışma saatini not eder (son 14 gün).
  void _noteStudyTime() {
    if (stats.answersOn(dayKey(now)) != 1) return;
    _studyMinutes.add(now.hour * 60 + now.minute);
    if (_studyMinutes.length > 14) {
      _studyMinutes = _studyMinutes.sublist(_studyMinutes.length - 14);
    }
  }

  /// Hatırlatma saati: akıllı mod açıksa ve yeterli veri varsa öğrenilen saat.
  ({int hour, int minute, bool learned}) get reminderTime {
    final smart = settings.smartReminder
        ? smartReminderTime(_studyMinutes)
        : null;
    return smart == null
        ? (
            hour: settings.reminderHour,
            minute: settings.reminderMinute,
            learned: false,
          )
        : (hour: smart.hour, minute: smart.minute, learned: true);
  }

  // ---------- Karıştırılan kelimeler ----------
  Confusion? _pendingConfusion;

  /// Son yanlış cevap sık karıştırılan bir çiftteyse ipucunu bir kez verir.
  Confusion? takeConfusion() {
    final c = _pendingConfusion;
    _pendingConfusion = null;
    return c;
  }

  /// Çiftin diğer kelimesini de "Zorlandıklarım"a (tekrara) ekler.
  void _flagConfusion(Word w) {
    final c = confusionFor(w.en);
    if (c == null) return;
    _pendingConfusion = c;
    final partnerEn = c.partnerOf(w.en).toLowerCase();
    final partner = _allWords.where((x) => x.en.toLowerCase() == partnerEn);
    if (partner.isEmpty) return;
    final p = partner.first;
    final before = stateOf(p.id);
    cards[p.id] = before.isNew
        ? Srs.apply(before, Grade.unsure, now.millisecondsSinceEpoch)
        : CardState(
            wordId: before.wordId,
            box: before.box,
            dueAt: before.dueAt,
            seen: before.seen,
            correct: before.correct,
            wrong: before.wrong,
            lastSeen: before.lastSeen,
            lastGrade: Grade.unsure.index,
          );
  }

  // ---------- Puan isteği ----------
  /// Mutlu bir anda App Store / Play puanı istenebilir mi? Yeterince
  /// kullanılmış olmalı, en fazla 3 kez ve aralarında en az 60 gün.
  bool get canAskReview {
    if (stats.totalAnswers < 60 || stats.activeDays.length < 3) return false;
    if (settings.reviewAsks >= 3) return false;
    final last = settings.reviewLastDay;
    return last.isEmpty || daysBetween(last, dayKey(now)) >= 60;
  }

  /// "Bi Bak'ı beğendin mi?" sorusu sorulabilir mi? Yeterince kullanılmış
  /// olmalı; "evet" dendiyse bir daha sorulmaz, "hayır" dendiyse 45 gün sonra.
  bool get canAskLike {
    if (stats.totalAnswers < 60 || stats.activeDays.length < 3) return false;
    if (settings.likeAnswer == 'yes') return false;
    final last = settings.likeLastDay;
    if (last.isEmpty) return true;
    return daysBetween(last, dayKey(now)) >= 45;
  }

  Future<void> markLikeAnswer(String answer) async {
    settings.likeAnswer = answer;
    settings.likeLastDay = dayKey(now);
    await _save();
  }

  Future<void> markReviewAsked() async {
    settings.reviewAsks++;
    settings.reviewLastDay = dayKey(now);
    await _save();
  }

  double get ghostVitality => companionVitality(stats, now);
  int get ghostDaysMissed => daysMissed(stats, now);
  int get ghostStage => companionStage(seenCount);

  /// Geçerli renk teması: seçilen kilitliyse varsayılana düşer.
  AppPalette get palette => effectivePalette(settings.palette, house.roomsDone);

  /// Renk temasını seçer (kilitliyse yok sayar) ve widget'ı da boyar.
  Future<void> setPalette(AppPalette p) async {
    if (!p.unlockedWith(house.roomsDone)) return;
    await updateSettings((x) => x.palette = p.id);
    unawaited(pushQueue());
  }

  Set<Accessory> get accessories => earnedAccessories(
    bestStreak: stats.bestStreak,
    seenWords: seenCount,
    roomsDone: house.roomsDone,
    journeyPassed: journeyPassed,
  );

  /// Bugünün görevi (gün değişince yeni 5 kelime seçilir).
  DailyTask get todayTask {
    final today = dayKey(now);
    if (_task?.day == today && _task!.ids.every(_byId.containsKey)) {
      return _task!;
    }
    List<String> ids(WordGroup g) => [for (final w in groupWords(g)) w.id];
    final fromPool = taskPool.isEmpty
        ? const <String>[]
        : taskPool.pickDay(
            used: house.tiles.toSet(),
            knownEn: {
              for (final w in _allWords)
                if (w.lvl != taskWordLevel) w.en.toLowerCase(),
            },
            rng: math.Random(today.hashCode),
          );
    _task = DailyTask(
      day: today,
      ids: fromPool.isNotEmpty
          ? fromPool
          : pickTaskWords(
              struggling: ids(WordGroup.struggling),
              fresh: ids(WordGroup.fresh),
              review: ids(WordGroup.review),
              inHouse: house.tiles.toSet(),
            ),
    );
    unawaited(_save());
    return _task!;
  }

  List<Word> get taskWords => [
    for (final id in todayTask.ids)
      if (_byId[id] != null) _byId[id]!,
  ];

  /// Görevde verilen cevap. O gün ilk kez soruluyorsa aralıklı tekrara da
  /// işlenir; sonraki turlar yalnızca günlük hedefe ve göreve sayılır.
  ({List<StatEvent> stats, List<TaskEvent> task}) taskAnswer(
    String wordId,
    Grade g,
  ) {
    final task = todayTask;
    if (isSentence(wordId)) {
      // Cümleler aralıklı tekrara girmez; günlük hedefe ve göreve sayılır.
      final ev = stats.record(g, now, dailyGoal: settings.dailyGoal);
      _noteStudyTime();
      _checkBadges();
      return (stats: ev, task: _taskProgress(task, wordId, g));
    }
    final c = cards[wordId];
    final seenToday =
        c != null &&
        !c.isNew &&
        dayKey(DateTime.fromMillisecondsSinceEpoch(c.lastSeen)) == task.day;
    final List<StatEvent> ev;
    if (!seenToday) {
      ev = answer(wordId, g, persist: false);
    } else {
      ev = stats.record(g, now, dailyGoal: settings.dailyGoal);
      _checkBadges();
      // Aralıklı tekrar takvimi aynı gün ikinci kez oynatılmaz, ama son cevap
      // güncellenir: görevde bilinen kelime "Zorlandıklarım"dan çıkar.
      cards[wordId] = CardState(
        wordId: c.wordId,
        box: c.box,
        dueAt: c.dueAt,
        seen: c.seen,
        correct: c.correct,
        wrong: c.wrong,
        lastSeen: now.millisecondsSinceEpoch,
        lastGrade: g.index,
      );
    }
    return (stats: ev, task: _taskProgress(task, wordId, g));
  }

  /// Görevdeki doğru cevabı sayar; madde tamamlanınca eve çini koyar.
  List<TaskEvent> _taskProgress(DailyTask task, String wordId, Grade g) {
    final out = <TaskEvent>[];
    if (g == Grade.know && !task.isDone(wordId)) {
      task.correct[wordId] = task.countOf(wordId) + 1;
      if (task.isDone(wordId)) {
        final wasComplete = house.complete;
        house.tiles.add(wordId);
        if (wasComplete) {
          out.add(TaskEvent.tileStored);
        } else {
          out.add(TaskEvent.tilePlaced);
          if (house.complete) {
            out.add(TaskEvent.houseDone);
          } else if (house.tilesInRoom == 0) {
            out.add(TaskEvent.roomDone);
          }
        }
        if (task.complete) {
          out.add(TaskEvent.taskDone);
        }
      }
    }
    _save();
    notifyListeners();
    _schedulePush();
    if (stats.answersOn(dayKey(now)) == 1) unawaited(rescheduleReminders());
    return out;
  }

  /// Sınava kalan gün (tarih yoksa null).
  int? get daysToExam {
    if (settings.examDay.isEmpty) return null;
    final d = daysBetween(dayKey(now), settings.examDay);
    return d < 0 ? null : d;
  }

  Future<void> removePack(String id) async {
    final info = packInfo(id);
    await _prefs.remove('pack:$id');
    if (info != null && info.offline) {
      // Uygulamayla gelen paket kaldırılamaz, yalnızca güncellemesi silinir.
      await _loadPacks();
    } else {
      installedPacks.remove(id);
    }
    _reindex();
    notifyListeners();
    _schedulePush();
  }

  /// (öğrenildi, görüldü, toplam)
  (int, int, int) packProgress(String id) {
    final p = installedPacks[id];
    if (p == null) return (0, 0, packInfo(id)?.count ?? 0);
    var learned = 0, seen = 0;
    for (final w in p.words) {
      final c = cards[w.id];
      if (c == null || c.isNew) continue;
      seen++;
      if (c.isMastered) learned++;
    }
    return (learned, seen, p.words.length);
  }

  int countForLevel(String lvl) => words.where((w) => w.lvl == lvl).length;

  // ---------- Hatırlatıcı ----------
  Future<void> rescheduleReminders() async {
    await Reminders.reschedule(
      enabled: settings.reminders,
      studiedToday: todayCount > 0,
      streak: streak,
      hour: reminderTime.hour,
      minute: reminderTime.minute,
      missedBeforeToday: ghostDaysMissed,
      cityPending: !journeyComplete && !journeyTodayDone,
      cityFor: (offset) {
        if (journeyComplete) return null;
        // Bugün geçilmediyse şehir değişmez; geçildiyse yarın bir sonraki.
        final n = journeyTodayDone ? journeyPassed + offset : journeyPassed + 1;
        return n >= 1 && n <= journeyTotal ? cityName(n) : null;
      },
    );
    await Reminders.scheduleWeekly(
      enabled: settings.reminders,
      report: weekReport,
    );
  }

  /// Son 7 günün özeti (haftalık Bubu raporu için).
  WeekReport get weekReport {
    var answers = 0, fresh = 0, days = 0;
    for (var i = 0; i < 7; i++) {
      final k = dayKey(now.subtract(Duration(days: i)));
      final a = stats.answersOn(k);
      answers += a;
      if (a > 0) days++;
      fresh += _newByDay[k] ?? 0;
    }
    final hard = groupWords(WordGroup.struggling);
    return WeekReport(
      answers: answers,
      newWords: fresh,
      activeDays: days,
      streak: streak,
      hardest: hard.isEmpty ? '' : hard.first.en,
      roomsDone: house.roomsDone,
    );
  }

  // ---------- Özel günler ----------
  /// Bugün Bubu'nun özel günü mü (bayram, yılbaşı, sınav günü...).
  SpecialDay? get specialDay => specialDayOn(now, examDay: settings.examDay);

  // ---------- Hızlı tur ----------
  /// Hızlı turdaki bir cevap: günlük panoya sayılır, tekrar takvimini
  /// değiştirmez (hızlı tur bir oyun, ölçüm değil).
  void quickAnswer(bool correct) {
    stats.record(
      correct ? Grade.know : Grade.dontKnow,
      now,
      dailyGoal: settings.dailyGoal,
    );
    _noteStudyTime();
  }

  /// Turu bitirir. Yeni rekorsa true döner.
  Future<bool> finishQuickRound(int score) async {
    final record = score > settings.quickBest;
    if (record) settings.quickBest = score;
    _checkBadges();
    await _save();
    notifyListeners();
    _schedulePush();
    unawaited(rescheduleReminders());
    return record;
  }

  dynamic _decode(String key) {
    final v = _prefs.getString(key);
    if (v == null) return null;
    try {
      return jsonDecode(v);
    } catch (_) {
      return null;
    }
  }

  void _reindex() {
    // Aynı İngilizce kelime + tür birden fazla kaynakta varsa ilki kalır.
    final seen = <String>{};
    // Şehir kelimeleri, başka kaynakta aynı yazılışla varsa eklenmez.
    final seenEn = <String>{
      for (final w in [
        ...builtinWords,
        for (final p in packIndex)
          if (installedPacks[p.id] != null) ...installedPacks[p.id]!.words,
        ...taskPool.words,
      ])
        w.en.toLowerCase(),
    };
    _allWords = [
      for (final w in [
        ...customWords,
        ...builtinWords,
        for (final p in packIndex)
          if (installedPacks[p.id] != null) ...installedPacks[p.id]!.words,
        // Görev kelimeleri en sonda: paketlerde olan aynı kelime öncelikli.
        ...taskPool.words,
        ...cityWords,
      ])
        if (w.lvl == cityWordLevel
            ? seenEn.add(w.en.toLowerCase())
            : seen.add(w.custom ? w.id : '${w.en.toLowerCase()}|${w.pos}'))
          w,
    ];
    _byId = {
      for (final w in _allWords) w.id: w,
      // Cümleler kelime listesine girmez ama görev ve evde bulunabilir.
      for (final w in taskPool.sentences) w.id: w,
    };
  }

  Future<void> _save() async {
    await Future.wait([
      _prefs.setString(
        'cards',
        jsonEncode(cards.values.map((c) => c.toJson()).toList()),
      ),
      _prefs.setString('stats', jsonEncode(stats.toJson())),
      _prefs.setString('settings', jsonEncode(settings.toJson())),
      _prefs.setString(
        'custom_words',
        jsonEncode(customWords.map((w) => w.toJson()).toList()),
      ),
      _prefs.setString('new_by_day', jsonEncode(_newByDay)),
      _prefs.setString('progress', jsonEncode(_progressJson())),
    ]);
  }

  // ---------- Sayılar ----------
  bool _active(Word w) =>
      w.custom || settings.levels.contains(w.lvl) || bonusActive(w);

  /// Seviye seçimine bağlı olmayan ama çalışmaya katılan kelimeler: görevde
  /// karşılaşılanlar ve görülen şehirlerin kelimeleri.
  bool bonusActive(Word w) {
    if (w.lvl == taskWordLevel) return cards.containsKey(w.id);
    if (w.lvl == cityWordLevel) {
      final plate = int.tryParse(w.id.split('_')[1]) ?? 999;
      return plate <= (journeyShownToday ? journeyPlate : journeyPassed);
    }
    return false;
  }
  int get learnedCount => cards.values.where((c) => c.isMastered).length;
  int get learningCount => cards.values.where((c) => c.isLearning).length;
  int get dueCount {
    final t = now.millisecondsSinceEpoch;
    return cards.values
        .where((c) => c.isDue(t) && _byId.containsKey(c.wordId))
        .length;
  }

  int get unseenCount =>
      words.where((w) => _active(w) && (cards[w.id]?.isNew ?? true)).length;
  int get newToday => _newByDay[dayKey(now)] ?? 0;
  int get newAllowance => (settings.newPerDay - newToday).clamp(0, 1000);
  int get todayCount => stats.answersOn(dayKey(now));
  int get streak => stats.currentStreak(now);
  CardState stateOf(String id) => cards[id] ?? CardState(wordId: id);

  // ---------- Çalışma ----------
  List<Word> nextCards(
    int n, {
    Set<String> exclude = const {},
    bool extra = false,
    List<Word>? pool,
  }) => pickQueue(
    words: pool ?? words,
    cards: cards,
    levels: pool == null ? settings.levels : {for (final w in pool) w.lvl},
    nowMs: now.millisecondsSinceEpoch,
    newAllowance: extra ? (newAllowance == 0 ? 5 : newAllowance) : newAllowance,
    n: n,
    fillWithUpcoming: extra,
    exclude: exclude,
    alsoActive: bonusActive,
  );

  /// Quiz için şık havuzu: aktif seviyeler + bilinen kelimeler.
  List<Word> get optionPool {
    final pool = words.where(_active).toList();
    return pool.length >= 4 ? pool : words;
  }

  List<StatEvent> answer(
    String wordId,
    Grade g, {
    DateTime? at,
    bool persist = true,
  }) {
    final when = at ?? now;
    final before = stateOf(wordId);
    if (before.isNew) {
      final k = dayKey(when);
      _newByDay[k] = (_newByDay[k] ?? 0) + 1;
      if (_newByDay.length > 60) {
        final keys = _newByDay.keys.toList()..sort();
        for (final k in keys.take(_newByDay.length - 60)) {
          _newByDay.remove(k);
        }
      }
    }
    cards[wordId] = Srs.apply(before, g, when.millisecondsSinceEpoch);
    Usage.event(g == Grade.know ? 'ans.ok' : 'ans.no');
    final seen = _byId[wordId];
    // Yalnızca uygulamanın kendi kelimeleri; kullanıcının eklediği gitmez.
    if (g != Grade.know && seen != null && !seen.custom) {
      Usage.event('w.no:${seen.en}');
    }
    final events = stats.record(g, when, dailyGoal: settings.dailyGoal);
    _noteStudyTime();
    final answered = _byId[wordId];
    if (g != Grade.know && answered != null) _flagConfusion(answered);
    _checkBadges();
    if (persist) {
      _save();
      notifyListeners();
      _schedulePush();
      // Günün ilk cevabı: bugünkü "serin tehlikede" bildirimi iptal olur.
      if (stats.answersOn(dayKey(when)) == 1) unawaited(rescheduleReminders());
    }
    return events;
  }

  void _checkBadges() {
    final ctx = BadgeContext(
      stats,
      learnedCount,
      stats.bestStreak,
      customWords.length,
      journeyPassed: journeyPassed,
      gamesPlayed: settings.gamesPlayed,
    );
    for (final b in allBadges) {
      if (!stats.badges.contains(b.id) && b.test(ctx)) {
        stats.badges.add(b.id);
        freshBadges.add(b);
      }
    }
  }

  /// Kullanım raporundaki cihaz özeti: sayılar ve ayar seçimleri.
  Map<String, dynamic> usageInfo() => {
    'levels': (settings.levels.toList()..sort()).join(','),
    'goal': settings.goal,
    'dailyGoal': settings.dailyGoal,
    'streak': streak,
    'bestStreak': stats.bestStreak,
    'learned': learnedCount,
    'games': settings.gamesPlayed,
    'custom': customWords.length,
    'reminders': settings.reminders ? 1 : 0,
    'lock': settings.lockEnabled ? 1 : 0,
    'palette': settings.palette,
  };

  // ---------- Oyunlar ----------
  int gameBest(String key) => settings.gameBest[key] ?? 0;
  bool hasGameBest(String key) => settings.gameBest.containsKey(key);

  /// Oyun bitti: oynama sayısı artar, rekorsa kaydedilir. Yeni rekorsa true.
  Future<bool> gameFinished(
    String key,
    int score, {
    bool higherBetter = true,
  }) async {
    final old = settings.gameBest[key];
    final isBest = (old == null && (score > 0 || !higherBetter)) ||
        (old != null && (higherBetter ? score > old : score < old));
    if (isBest) settings.gameBest[key] = score;
    Usage.event('done:$key');
    settings.gamesPlayed++;
    _checkBadges();
    await _save();
    notifyListeners();
    return isBest;
  }

  // ---- Joker hakları (günlük; ileride reklamla ek hak verilecek) ----
  static const jokerFree = {'tr': 1, 'letter': 1, 'half': 2, 'slow': 2, 'shield': 1, 'revive': 1};

  Map<String, int> _jokerMap() {
    final p = settings.jokers.split('|');
    if (p.length < 2 || p.first != dayKey(now)) return Map.of(jokerFree);
    final m = Map.of(jokerFree);
    for (final e in p[1].split(',')) {
      final kv = e.split(':');
      if (kv.length == 2) m[kv[0]] = int.tryParse(kv[1]) ?? 0;
    }
    return m;
  }

  int jokerLeft(String k) => _jokerMap()[k] ?? 0;

  /// Hak varsa bir tane harcar.
  Future<bool> useJoker(String k) async {
    final m = _jokerMap();
    if ((m[k] ?? 0) <= 0) return false;
    m[k] = m[k]! - 1;
    await updateSettings(
      (x) => x.jokers =
          '${dayKey(now)}|${m.entries.map((e) => '${e.key}:${e.value}').join(',')}',
    );
    return true;
  }

  /// İleride ödüllü reklam izleyince ek hak verecek (şimdilik kapalı).
  Future<bool> grantJokerByAd(String k) async => false;

  // ---- Dilbilgisi canı: her yanlış bir can götürür ----
  static const maxLives = 5;
  static const livesWait = Duration(minutes: 30);

  (int, int, String) _lives() {
    final p = settings.grammarLives.split('|');
    if (p.length < 3) return (maxLives, 0, '');
    final lost = int.tryParse(p[1]) ?? 0;
    final full = now.millisecondsSinceEpoch - lost >= livesWait.inMilliseconds;
    return (full ? maxLives : int.tryParse(p[0]) ?? maxLives, lost, p[2]);
  }

  int get grammarLives => _lives().$1;

  /// Can bitince canların dolmasına kalan süre.
  Duration get livesRefillIn {
    final left = _lives().$2 +
        livesWait.inMilliseconds -
        now.millisecondsSinceEpoch;
    return Duration(milliseconds: left < 0 ? 0 : left);
  }

  /// Bir can götürür, kalanı döndürür.
  Future<int> loseLife() async {
    final (n, _, ad) = _lives();
    final left = n > 0 ? n - 1 : 0;
    if (n > 0 && left == 0) Usage.event('lives.out');
    await updateSettings(
      (x) => x.grammarLives = '$left|${now.millisecondsSinceEpoch}|$ad',
    );
    return left;
  }

  /// Reklamla doldurma günde bir kez.
  bool get adRefillAvailable => _lives().$3 != dayKey(now);

  /// Ödüllü reklam bittiğinde çağrılır.
  Future<bool> refillLivesByAd() async {
    if (!adRefillAvailable) return false;
    await updateSettings(
      (x) => x.grammarLives = '$maxLives|0|${dayKey(now)}',
    );
    return true;
  }

  /// Yanlış yapılan ada sorusu listeye girer (en çok 30), doğru bilinince çıkar.
  Future<void> markGrammar(String id, bool ok) async {
    if (ok && !settings.grammarWrong.contains(id)) return;
    await updateSettings((x) {
      x.grammarWrong.remove(id);
      if (!ok) x.grammarWrong.add(id);
      if (x.grammarWrong.length > 30) x.grammarWrong.removeAt(0);
    });
  }

  /// Oyunda doğru bilinen kelime: günlük hedefe sayılır.
  void gameCorrect() => quickAnswer(true);

  /// Oyunda bilinemeyen kelime: günlük hedefe sayılır, Zorlandıklarım'a düşer.
  void gameWrong(Word w) {
    if (isSentence(w.id)) return;
    answer(w.id, Grade.dontKnow);
  }

  // ---------- Kilit ekranı senkronu ----------
  Timer? _pushTimer;
  void _schedulePush() {
    _pushTimer?.cancel();
    _pushTimer = Timer(const Duration(seconds: 2), pushQueue);
  }

  Future<void> pushQueue() async {
    if (!LockBridge.widgetSupported) return;
    // Kilit ekranı / widget: ayarlardaki gruptan, yoksa akıllı sıradan.
    final g = WordGroup.byId(settings.widgetGroup);
    var q = g == null ? <Word>[] : groupWords(g).take(40).toList();
    if (q.isEmpty) q = nextCards(40, extra: true);
    if (q.isEmpty) q = words.where(_active).take(40).toList();
    await LockBridge.pushQueue(
      q,
      streak: streak,
      todayCount: todayCount,
      goal: settings.dailyGoal,
      intervalMinutes: settings.widgetMinutes,
      ghostVitality: (ghostVitality * 100).round(),
      lastActiveDay: stats.lastActiveDay,
      widgetField: palette.widgetField,
      widgetAccent: palette.widgetAccent,
      specialDays: {
        for (var i = 0; i < 45; i++)
          if (specialDayOn(
                now.add(Duration(days: i)),
                examDay: settings.examDay,
              )
              case final d?)
            dayKey(now.add(Duration(days: i))): d.outfit.name,
      },
    );
  }

  /// Kilit ekranında verilen cevapları uygulamaya işler.
  Future<int> syncFromLockScreen({bool push = true}) async {
    final answers = await LockBridge.takeAnswers();
    if (answers.isEmpty) return 0;
    answers.sort((a, b) => a.at.compareTo(b.at));
    for (final a in answers) {
      if (!_byId.containsKey(a.id)) continue;
      answer(
        a.id,
        gradeFromInt(a.grade),
        at: DateTime.fromMillisecondsSinceEpoch(a.at),
        persist: false,
      );
    }
    await _save();
    notifyListeners();
    if (push) {
      await pushQueue();
      await rescheduleReminders();
    }
    return answers.length;
  }

  // ---------- Ayarlar ----------
  Future<void> updateSettings(void Function(AppSettings s) f) async {
    final wasLock = settings.lockEnabled;
    f(settings);
    await _save();
    notifyListeners();
    if (wasLock != settings.lockEnabled) {
      await LockBridge.configureLock(enabled: settings.lockEnabled);
    }
    await pushQueue();
    await rescheduleReminders();
  }

  // ---------- Kendi kelimelerim ----------
  Future<int> addCustomWords(
    List<({String en, String tr, String ex})> items,
  ) async {
    final existing = {for (final w in words) w.en.toLowerCase()};
    var added = 0;
    for (final it in items) {
      final en = it.en.trim(), tr = it.tr.trim();
      if (en.isEmpty || tr.isEmpty || existing.contains(en.toLowerCase())) {
        continue;
      }
      existing.add(en.toLowerCase());
      customWords.insert(
        0,
        Word(
          id: 'my_${now.microsecondsSinceEpoch}_$added',
          en: en,
          tr: tr,
          ex: it.ex.trim(),
          custom: true,
        ),
      );
      added++;
    }
    _reindex();
    _checkBadges();
    await _save();
    notifyListeners();
    _schedulePush();
    return added;
  }

  Future<void> deleteCustom(String id) async {
    customWords.removeWhere((w) => w.id == id);
    cards.remove(id);
    _reindex();
    await _save();
    notifyListeners();
    _schedulePush();
  }

  Future<void> resetWord(String id) async {
    cards.remove(id);
    await _save();
    notifyListeners();
  }

  Future<void> markKnown(String id) async {
    final s = stateOf(id);
    cards[id] = CardState(
      wordId: id,
      box: Srs.masteredBox,
      dueAt: now.add(Srs.interval(Srs.masteredBox)).millisecondsSinceEpoch,
      seen: s.seen + 1,
      correct: s.correct + 1,
      wrong: s.wrong,
      lastSeen: now.millisecondsSinceEpoch,
    );
    await _save();
    notifyListeners();
    _schedulePush();
  }

  Future<void> resetAll() async {
    cards = {};
    stats = Stats();
    _newByDay = {};
    house = House();
    _task = null;
    journeyPassed = 0;
    _journeyPassedDay = null;
    _journeyShownDay = null;
    await _save();
    notifyListeners();
    await pushQueue();
  }

  /// Yedekleme: tüm ilerlemeyi tek bir metin olarak dışa aktar.
  String exportBackup() => jsonEncode({
    'v': 1,
    'cards': cards.values.map((c) => c.toJson()).toList(),
    'stats': stats.toJson(),
    'settings': settings.toJson(),
    'custom_words': customWords.map((w) => w.toJson()).toList(),
    'new_by_day': _newByDay,
    'progress': _progressJson(),
  });

  Future<bool> importBackup(String text) async {
    try {
      final j = jsonDecode(text) as Map<String, dynamic>;
      if (j['v'] != 1) return false;
      customWords = (j['custom_words'] as List)
          .map((e) => Word.fromJson(e as Map<String, dynamic>, custom: true))
          .toList();
      cards = {
        for (final e in (j['cards'] as List))
          (e['w'] as String): CardState.fromJson(e as Map<String, dynamic>),
      };
      stats = Stats.fromJson(j['stats'] as Map<String, dynamic>);
      settings = AppSettings.fromJson(j['settings'] as Map<String, dynamic>);
      _newByDay = (j['new_by_day'] as Map? ?? {}).map(
        (k, v) => MapEntry(k as String, v as int),
      );
      _loadProgress(j['progress']);
      _reindex();
      await _save();
      notifyListeners();
      await pushQueue();
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Widget ağacında AppState'e erişim.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
