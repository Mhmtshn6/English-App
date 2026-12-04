import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/services/pronunciation.dart';
import 'package:kelime_kilidi/services/speech.dart';

void main() {
  group('MP3 transcode URL', () {
    test('strips query string and builds transcoded path', () {
      expect(
        Pronunciation.mp3FromImageInfoUrl(
          'https://upload.wikimedia.org/wikipedia/commons/4/4c/En-us-resilient.ogg?utm=1&x=2',
        ),
        'https://upload.wikimedia.org/wikipedia/commons/transcoded/4/4c/'
        'En-us-resilient.ogg/En-us-resilient.ogg.mp3',
      );
    });

    test('works without query and rejects unknown urls', () {
      expect(
        Pronunciation.mp3FromImageInfoUrl(
          'https://upload.wikimedia.org/wikipedia/commons/a/ab/En-uk-apple.ogg',
        ),
        'https://upload.wikimedia.org/wikipedia/commons/transcoded/a/ab/'
        'En-uk-apple.ogg/En-uk-apple.ogg.mp3',
      );
      expect(
        Pronunciation.mp3FromImageInfoUrl('https://example.com/x.ogg'),
        isNull,
      );
    });

    test('parses API response into accent map', () {
      const body = '''
{"batchcomplete":"","query":{"pages":{
 "-1":{"ns":6,"title":"File:En-au-resilient.ogg","missing":""},
 "123":{"ns":6,"title":"File:En-us-resilient.ogg","imageinfo":[{"url":"https://upload.wikimedia.org/wikipedia/commons/4/4c/En-us-resilient.ogg"}]},
 "456":{"ns":6,"title":"File:En-uk-resilient.ogg","imageinfo":[{"url":"https://upload.wikimedia.org/wikipedia/commons/1/12/En-uk-resilient.ogg?1"}]}
}}}''';
      final m = Pronunciation.parseResponse(body);
      expect(m.keys.toSet(), {'us', 'uk'});
      expect(
        m['uk'],
        endsWith(
          '/transcoded/1/12/En-uk-resilient.ogg/En-uk-resilient.ogg.mp3',
        ),
      );
    });
  });

  group('accent preference', () {
    test('order', () {
      expect(Pronunciation.accentOrder('us'), ['us', 'uk', 'au']);
      expect(Pronunciation.accentOrder('uk'), ['uk', 'us', 'au']);
      expect(Pronunciation.accentOrder('xx'), ['us', 'uk', 'au']);
    });

    test('pick preferred, fall back to any', () {
      const all = {'us': 'U', 'uk': 'K', 'au': 'A'};
      expect(Pronunciation.pickUrl(all, 'us'), 'U');
      expect(Pronunciation.pickUrl(all, 'uk'), 'K');
      expect(Pronunciation.pickUrl({'us': 'U'}, 'uk'), 'U');
      expect(Pronunciation.pickUrl({'au': 'A'}, 'uk'), 'A');
      expect(Pronunciation.pickUrl({}, 'us'), isNull);
    });

    test('single word detection', () {
      expect(Pronunciation.isSingleWord('resilient'), isTrue);
      expect(Pronunciation.isSingleWord("don't"), isTrue);
      expect(Pronunciation.isSingleWord('give up'), isFalse);
      expect(Pronunciation.isSingleWord('Hello.'), isFalse);
      expect(Pronunciation.isSingleWord(''), isFalse);
    });
  });

  group('voice ranking', () {
    final voices = <Map<String, String>>[
      {'name': 'tr-tr-x-cfs-local', 'locale': 'tr-TR'},
      {
        'name': 'en-us-x-iol-local',
        'locale': 'en-US',
        'quality': 'normal',
        'network_required': '0',
      },
      {
        'name': 'en-us-x-sfg-network',
        'locale': 'en-US',
        'quality': 'very high',
        'network_required': '1',
      },
      {
        'name': 'en-us-x-tpf-local',
        'locale': 'en-US',
        'quality': 'very high',
        'network_required': '0',
      },
      {
        'name': 'en-gb-x-gba-local',
        'locale': 'en-GB',
        'quality': 'high',
        'network_required': '0',
      },
      {'name': 'Samsung English Turkish-accent', 'locale': 'en_US'},
    ];

    test('filters to accent locale and drops Turkish', () {
      final r = Speech.rankVoices(voices, accent: 'us', online: true);
      expect(
        r.every((v) => v['locale']!.replaceAll('_', '-') == 'en-US'),
        isTrue,
      );
      expect(r.any((v) => v['locale'] == 'tr-TR'), isFalse);
      // Türkçe kokan isim en sona düşer.
      expect(r.last['name'], 'Samsung English Turkish-accent');
    });

    test('online prefers network/high quality voices', () {
      final r = Speech.rankVoices(voices, accent: 'us', online: true);
      expect(r.first['name'], 'en-us-x-sfg-network');
      expect(r[1]['name'], 'en-us-x-tpf-local');
    });

    test('offline puts local voices before network voices', () {
      final r = Speech.rankVoices(voices, accent: 'us', online: false);
      expect(r.first['name'], 'en-us-x-tpf-local');
      final iNet = r.indexWhere((v) => v['name'] == 'en-us-x-sfg-network');
      final iLocal = r.indexWhere((v) => v['name'] == 'en-us-x-iol-local');
      expect(iLocal, lessThan(iNet));
    });

    test('uk accent picks en-GB, falls back to any English', () {
      expect(
        Speech.rankVoices(voices, accent: 'uk', online: true).single['name'],
        'en-gb-x-gba-local',
      );
      final onlyUs = voices.where((v) => v['locale'] != 'en-GB').toList();
      final r = Speech.rankVoices(onlyUs, accent: 'uk', online: true);
      expect(r, isNotEmpty);
      expect(r.first['name'], 'en-us-x-sfg-network');
    });

    test('web/iOS style maps without quality fields', () {
      final r = Speech.rankVoices(
        [
          {
            'name': 'Microsoft David - English (United States)',
            'locale': 'en-US',
          },
          {'name': 'Google US English', 'locale': 'en-US'},
          {
            'name': 'Microsoft Aria Online (Natural) - English (United States)',
            'locale': 'en-US',
          },
        ],
        accent: 'us',
        online: true,
      );
      expect(r.last['name'], startsWith('Microsoft David'));
    });

    test('speech rates', () {
      expect(Speech.rateFor(slow: false, web: false), 0.45);
      expect(Speech.rateFor(slow: true, web: false), 0.32);
      expect(Speech.rateFor(slow: false, web: true), 0.9);
      expect(Speech.rateFor(slow: true, web: true), 0.7);
    });
  });
}
