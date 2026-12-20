import 'grammar_world.dart';
import 'lesson_help.dart';

/// Dilbilgisinde sesli okunan bütün cümleler: ders örnekleri, basit anlatım
/// örnekleri ve dinleme soruları. Kayıtları tool/speech_make.py üretir.
List<String> grammarSpeechTexts() => <String>{
  for (final w in grammarWorlds)
    for (final i in w.islands) ...[
      for (final p in i.lesson)
        for (final e in p.examples) e.$1,
      for (final s in i.steps)
        if (s.kind == StepKind.listen) s.text,
    ],
  for (final h in lessonHelp.values) h.en,
}.toList();
