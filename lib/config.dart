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
  defaultValue: 'https://msahinweb.store/oyunlar/kelime-kilidi/',
);
