// Seslendirilecek dilbilgisi cümlelerini JSON olarak yazar.
// Kullanım: dart run tool/speech_texts.dart > texts.json
import 'dart:convert';
import 'dart:io';

import 'package:kelime_kilidi/logic/grammar_speech.dart';

void main() => stdout.add(utf8.encode(jsonEncode(grammarSpeechTexts())));
