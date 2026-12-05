import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/services/updater.dart';

void main() {
  test('güncelleme bilgisi: APK adresi app.json yanına göre çözülür', () {
    final base = Uri.parse(Updater.infoUrl);
    final u = UpdateInfo.parse({
      'build': 3,
      'version': '1.0.2',
      'notes': 'x',
    }, base)!;
    expect(u.build, 3);
    expect(
      u.apk.toString(),
      'https://msahinweb.store/oyunlar/kelime-kilidi/kelime-kilidi-apk.bin',
    );
    expect(UpdateInfo.parse({'version': '1'}, base), isNull);
  });
}
