/// Uygulamanın internetteki evi: tek yerden değişir.
///
/// Kelime paketleri, görev havuzu ve Android güncellemeleri buradan gelir.
/// Uygulamayı ileride başka bir siteye taşımak için yalnızca bu satırı
/// değiştirmek (ya da derlerken `--dart-define=SITE_URL=https://...` vermek)
/// yeterli. Eski sürümler eski adrese bakmaya devam eder; taşınırken eski
/// sitedeki `packs/app.json` bir süre daha bırakılmalı ki onlar da
/// yeni sürüme güncellenebilsin.
const siteUrl = String.fromEnvironment(
  'SITE_URL',
  defaultValue: 'https://bibak.msahinweb.store/',
);

/// Canlı oda sunucusu (server/BiBakOda). Yerelde denerken
/// `--dart-define=ROOM_URL=http://localhost:5120`.
const roomUrl = String.fromEnvironment(
  'ROOM_URL',
  defaultValue: 'https://bibak.msahinweb.store',
);

/// pubspec.yaml sürümüyle aynı tutulur (kullanım raporunda görünür).
const appVersion = '1.0.8';
