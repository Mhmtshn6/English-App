# Bi Bak oda sunucusu

Canlı odada iki telefonun hamlelerini taşır. .NET 9, veritabanı yok; odalar bellektedir.

## Yerelde
    dotnet run --project server/BiBakOda --urls http://localhost:5120
    flutter build web --dart-define=ROOM_URL=http://localhost:5120

## Sunucuya
    dotnet publish server/BiBakOda -c Release -o build/oda
`build/oda` içeriğini `bibak.msahinweb.store` sitesinin kök klasörüne kopyala (ayrı site,
HTTPS sertifikalı; uygulama havuzu "No Managed Code"). Mevcut siteye dokunma.
Kontrol: https://bibak.msahinweb.store/durum → "Bi Bak oda sunucusu".
Uygulamanın adresi: `lib/config.dart` → `roomUrl`.

## Web sürümüyle birlikte
`flutter build web` çıktısı yayın klasöründe `wwwroot/` içine konur; kök adres uygulamayı,
`/durum` sunucunun çalıştığını gösterir.

## Rapor paneli
`https://bibak.msahinweb.store/panel`. Şifre: sunucuda `data/panel-sifre.txt` dosyasına
kendin yaz (en az 10 harf). Uygulama havuzu kullanıcısının `data/` klasörüne yazma izni olmalı.
Güncellerken `data/` klasörünü silme: bütün ölçümler orada.
