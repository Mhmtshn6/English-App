import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/logic/grammar_speech.dart';
import 'package:kelime_kilidi/logic/recorded_speech.dart';

void main() {
  test('her dilbilgisi cumlesinin iki aksanda kaydi var', () {
    for (final t in grammarSpeechTexts()) {
      final name = recordedSpeech[t];
      expect(name, isNotNull, reason: 'kayit yok (tool/speech_make.py): $t');
      for (final a in ['us', 'uk']) {
        expect(
          File('assets/speech/$a/$name.mp3').existsSync(),
          isTrue,
          reason: t,
        );
      }
    }
  });
}
