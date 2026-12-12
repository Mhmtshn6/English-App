import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';

import '../app_state.dart';

/// App Store / Google Play puan isteği. Yalnızca mutlu anlarda (rekor, oda
/// bitti, uzun seri) ve seyrek sorulur. Karşılığında ödül verilmez: iki mağaza
/// da puan karşılığı ödülü yasaklıyor.
class Review {
  /// Kullanıcı "puan ver" dediğinde: mağaza puan penceresini açar.
  static Future<void> rate() async {
    if (kIsWeb) return;
    try {
      final r = InAppReview.instance;
      if (await r.isAvailable()) {
        await r.requestReview();
      } else {
        await r.openStoreListing();
      }
    } catch (e) {
      debugPrint('review: $e');
    }
  }

  static Future<void> maybeAsk(AppState s) async {
    if (kIsWeb || !s.canAskReview) return;
    try {
      final r = InAppReview.instance;
      if (!await r.isAvailable()) return;
      await s.markReviewAsked();
      await r.requestReview();
    } catch (e) {
      debugPrint('review: $e');
    }
  }
}
