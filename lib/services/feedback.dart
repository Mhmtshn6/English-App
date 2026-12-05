import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Uygulama içi geri bildirim. Mesaj Web3Forms üzerinden geliştiricinin
/// e-postasına gider; gönderenin adı ya da e-postası sorulmaz ve gönderilmez.
///
/// [accessKey]: web3forms.com'da e-posta adresi girilince gelen erişim anahtarı.
/// Anahtar herkese açık olabilecek türdendir (yalnızca o adrese mail atar),
/// e-posta adresinin kendisi uygulamada yer almaz.
class AppFeedback {
  static const accessKey = String.fromEnvironment(
    'FEEDBACK_KEY',
    // Web3Forms "Bi Bak Geri Bildirim" formu (herkese açık anahtar).
    defaultValue: '73bc4804-8c1d-4e5b-9f54-000859eb5502',
  );

  static const _endpoint = 'https://api.web3forms.com/submit';

  static bool get configured => accessKey.isNotEmpty;

  static String get _platform => kIsWeb
      ? 'web'
      : switch (defaultTargetPlatform) {
          TargetPlatform.iOS => 'iPhone',
          TargetPlatform.android => 'Android',
          _ => defaultTargetPlatform.name,
        };

  /// Mesajı gönderir. Hata durumunda kullanıcıya gösterilecek metni döner.
  static Future<String?> send(String message, {String topic = 'Genel'}) async {
    final text = message.trim();
    if (text.isEmpty) return 'Önce bir şeyler yaz.';
    if (!configured) return 'Geri bildirim şu an gönderilemiyor.';
    try {
      final r = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'access_key': accessKey,
              'subject': 'Bi Bak geri bildirim · $topic',
              'from_name': 'Bi Bak',
              'message': text,
              'konu': topic,
              'cihaz': _platform,
            }),
          )
          .timeout(const Duration(seconds: 15));
      final ok =
          r.statusCode == 200 &&
          (jsonDecode(r.body) as Map<String, dynamic>)['success'] == true;
      return ok ? null : 'Gönderilemedi, birazdan tekrar dene.';
    } catch (_) {
      return 'Gönderilemedi: internet bağlantını kontrol et.';
    }
  }
}
