import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('yanlis soru listeye girer, dogru bilinince cikar', () async {
    SharedPreferences.setMockInitialValues({});
    final s = AppState();
    await s.load(assetJson: '[]');
    await s.markGrammar('a', false);
    await s.markGrammar('b', false);
    await s.markGrammar('a', false);
    expect(s.settings.grammarWrong, ['b', 'a']);
    await s.markGrammar('b', true);
    expect(s.settings.grammarWrong, ['a']);
  });

  test('can: azalir, sure dolunca yenilenir, reklam gunde bir', () async {
    SharedPreferences.setMockInitialValues({});
    var now = DateTime(2026, 12, 20, 10);
    final s = AppState(clock: () => now);
    await s.load(assetJson: '[]');

    expect(s.grammarLives, AppState.maxLives);
    for (var i = 0; i < AppState.maxLives; i++) {
      await s.loseLife();
    }
    expect(s.grammarLives, 0);
    expect(s.livesRefillIn, AppState.livesWait);

    expect(await s.refillLivesByAd(), isTrue);
    expect(s.grammarLives, AppState.maxLives);
    expect(await s.refillLivesByAd(), isFalse);

    for (var i = 0; i < AppState.maxLives; i++) {
      await s.loseLife();
    }
    now = now.add(AppState.livesWait);
    expect(s.grammarLives, AppState.maxLives);
  });
}
