/// Renk temaları: çini renklerinden. Bazıları baştan açık, bazıları Bubu'nun
/// evinde oda bittikçe açılır.
enum AppPalette {
  lacivert('lacivert', 'Lacivert', 'İznik kobaltı', 0, 0x17337C, 0x7FD6D6),
  turkuaz('turkuaz', 'Turkuaz', 'Kütahya çinisi', 0, 0x0B5257, 0xF2D08A),
  zumrut('zumrut', 'Zümrüt', 'Yeşil, sakin', 0, 0x1D5A3A, 0xE6C26E),
  nar('nar', 'Nar', 'Mercan ve nar', 1, 0x7A1A33, 0xFFC2CF),
  lale('lale', 'Lale', 'Mor ve pembe', 3, 0x4A2A6E, 0xF4B4CF),
  gece('gece', 'Gece', 'Siyah ve altın', 6, 0x1A1A20, 0xE3C06A);

  final String id;
  final String label;
  final String note;

  /// Açılması için evde biten oda sayısı (0 = baştan açık).
  final int roomsNeeded;

  /// Ana ekran widget'ının zemin ve anlam rengi (0xRRGGBB).
  final int widgetField;
  final int widgetAccent;

  const AppPalette(
    this.id,
    this.label,
    this.note,
    this.roomsNeeded,
    this.widgetField,
    this.widgetAccent,
  );

  static AppPalette byId(String id) => AppPalette.values.firstWhere(
    (p) => p.id == id,
    orElse: () => AppPalette.lacivert,
  );

  bool unlockedWith(int roomsDone) => roomsDone >= roomsNeeded;
}

/// Bu oda sayısıyla yeni açılan temalar (tam bu sayıda açılanlar).
List<AppPalette> palettesUnlockedAt(int roomsDone) => [
  for (final p in AppPalette.values)
    if (p.roomsNeeded > 0 && p.roomsNeeded == roomsDone) p,
];

/// Seçili tema kilitliyse (ör. yedekten dönüldüyse) açık olan varsayılana düşer.
AppPalette effectivePalette(String id, int roomsDone) {
  final p = AppPalette.byId(id);
  return p.unlockedWith(roomsDone) ? p : AppPalette.lacivert;
}
